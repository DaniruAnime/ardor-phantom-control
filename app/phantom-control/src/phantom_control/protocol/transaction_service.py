"""Execution service for one Main RGB transaction.

The service coordinates the transport's narrowly scoped Main RGB Feature SET
with ACK handling and independent read-back. An optional injected callback
is retained for deterministic fault-injection tests; production use can omit
it and use the typed ``_send_main_rgb_write_request`` transport method.
"""

from __future__ import annotations

from dataclasses import dataclass
from math import isfinite
from typing import Callable, Protocol

from phantom_control.device import PHANTOM_PRODUCT_IDS, PHANTOM_VENDOR_ID
from phantom_control.protocol.check_psd import INPUT_REPORT_ID
from phantom_control.protocol.eeprom import (
    EepromReadResponse,
    EepromWriteRequest,
    EepromWriteResponse,
    parse_eeprom_write_response,
)
from phantom_control.protocol.eeprom_reader import EepromReader
from phantom_control.protocol.events import DeviceNotification
from phantom_control.protocol.input_reports import (
    InputReportDispatchError,
    read_correlated_input_report,
)
from phantom_control.protocol.input_reports import serialized_transport_method
from phantom_control.protocol.lighting_draft import MainRgbReadModifyWritePlan
from phantom_control.protocol.profiles import MainRgbProfile
from phantom_control.protocol.read_plan import build_eeprom_range_readback_plan
from phantom_control.protocol.transaction import (
    MainRgbTransactionCoordinator,
    MainRgbTransactionState,
)


class MainRgbTransactionPreflightError(RuntimeError):
    """The transport identity or required read-only capabilities are invalid."""


class MainRgbTransactionIO(Protocol):
    """Typed transport surface required by the transaction service."""

    device: object
    info: object | None

    def send_eeprom_read_request(self, request) -> int: ...

    def _send_main_rgb_write_request(
        self,
        request: EepromWriteRequest,
        *,
        current_profile: MainRgbProfile | None = None,
    ) -> int: ...

    def read_input_report(self, timeout: float = 1.0, max_length: int = 64) -> bytes | None: ...

    def read_input_report_for(
        self,
        report_id: int,
        command_id: int,
        timeout: float = 1.0,
        max_length: int = 64,
        *,
        max_unrelated_reports: int = 256,
        consume_unmatched: Callable[[bytes], bool] | None = None,
    ) -> bytes | None: ...


FeatureSetSender = Callable[[EepromWriteRequest], int]


@dataclass(frozen=True, slots=True)
class MainRgbTransactionResult:
    """Complete diagnostic record for one coordinated transaction."""

    coordinator: MainRgbTransactionCoordinator
    feature_set_result: int | None
    feature_set_error: str | None
    ack_report: bytes | None
    ack_error: str | None
    readback_responses: tuple[EepromReadResponse, ...]
    notifications: tuple[DeviceNotification, ...]
    preflight_report: bytes | None = None
    preflight_error: str | None = None
    preflight_profile: MainRgbProfile | None = None
    preflight_responses: tuple[EepromReadResponse, ...] = ()

    @property
    def state(self) -> MainRgbTransactionState:
        return self.coordinator.state

    @property
    def verified(self) -> bool:
        return self.state is MainRgbTransactionState.VERIFIED

    @property
    def terminal(self) -> bool:
        return self.coordinator.terminal


class MainRgbTransactionService:
    """Run one typed write/ACK/read-back lifecycle.

    When ``feature_set_sender`` is omitted, the service invokes the transport's
    ``_send_main_rgb_write_request`` method and supplies the validated current
    profile (needed by OFF mode). An injected callback can override that path
    for deterministic fault-injection tests. No automatic write retries occur.

    The service holds an exclusive re-entrant protocol session from preflight
    through final read-back. The device protocol has no transaction identifier;
    stale replies are drained before and after the fresh snapshot, but a reply
    delayed beyond those windows cannot be reliably distinguished
    from a current reply. The implementation therefore also serializes all
    in-process readers and documents this residual firmware/protocol limit.
    """

    def __init__(
        self,
        transport: MainRgbTransactionIO,
        *,
        feature_set_sender: FeatureSetSender | None = None,
        ack_timeout: float = 1.0,
        readback_timeout: float = 1.0,
        max_unrelated_reports: int = 256,
    ) -> None:
        for value, name in (
            (ack_timeout, "ack_timeout"),
            (readback_timeout, "readback_timeout"),
        ):
            if (
                isinstance(value, bool)
                or not isinstance(value, (int, float))
                or not isfinite(value)
                or value <= 0
            ):
                raise ValueError(f"{name} must be a finite positive number")
        if (
            isinstance(max_unrelated_reports, bool)
            or not isinstance(max_unrelated_reports, int)
            or max_unrelated_reports < 1
        ):
            raise ValueError("max_unrelated_reports must be a positive integer")
        if feature_set_sender is not None and not callable(feature_set_sender):
            raise TypeError("feature_set_sender must be callable or None")

        self.transport = transport
        self.feature_set_sender = feature_set_sender
        self.ack_timeout = float(ack_timeout)
        self.readback_timeout = float(readback_timeout)
        self.max_unrelated_reports = max_unrelated_reports

    def _validate_plan(self, plan: MainRgbReadModifyWritePlan) -> None:
        canonical = build_eeprom_range_readback_plan(0x00A0, 8)
        if plan.readback_requests != canonical:
            raise MainRgbTransactionPreflightError(
                "Main RGB read-back plan must use the exact canonical EEPROM chunks"
            )

    def _validate_read_transport(self) -> None:
        device = getattr(self.transport, "device", None)
        if device is None or getattr(device, "vendor_id", None) != PHANTOM_VENDOR_ID:
            raise MainRgbTransactionPreflightError(
                "Transport is not associated with Phantom PRO VID 0x25A7"
            )
        product_id = getattr(device, "product_id", None)
        if product_id not in PHANTOM_PRODUCT_IDS:
            raise MainRgbTransactionPreflightError(
                "Transport has an unsupported Phantom PRO product ID"
            )
        if getattr(device, "interface_number", None) != 1:
            raise MainRgbTransactionPreflightError(
                "Refusing Main RGB transaction outside HID interface IF01"
            )

        info = getattr(self.transport, "info", None)
        if info is None:
            raise MainRgbTransactionPreflightError(
                "HID raw identity has not been verified by opening the transport"
            )
        if (
            getattr(info, "vendor_id", None) != PHANTOM_VENDOR_ID
            or getattr(info, "product_id", None) != product_id
        ):
            raise MainRgbTransactionPreflightError(
                "Opened HID interface reports an unexpected VID/PID"
            )
        if not callable(getattr(self.transport, "send_eeprom_read_request", None)):
            raise MainRgbTransactionPreflightError(
                "Transport does not provide typed EEPROM read support"
            )
        if not callable(getattr(self.transport, "read_input_report_for", None)):
            raise MainRgbTransactionPreflightError(
                "Transaction service requires the buffered correlated Input Report dispatcher"
            )
        if self.feature_set_sender is None and not callable(
            getattr(self.transport, "_send_main_rgb_write_request", None)
        ):
            raise MainRgbTransactionPreflightError(
                "Transport does not provide typed Main RGB EEPROM write support"
            )

    @serialized_transport_method
    def execute(self, plan: MainRgbReadModifyWritePlan) -> MainRgbTransactionResult:
        """Execute one Feature SET and independently verify EEPROM.

        Queued old Write ACK and EEPROM Read responses are detected before
        invoking the writer. After any uncertain Feature SET outcome, the
        service proceeds to read-back and never retries the write. A complete
        matching read-back is the only path to VERIFIED.
        """
        if not isinstance(plan, MainRgbReadModifyWritePlan):
            raise TypeError("plan must be a MainRgbReadModifyWritePlan")
        self._validate_plan(plan)
        self._validate_read_transport()

        coordinator = MainRgbTransactionCoordinator(plan)
        feature_set_result: int | None = None
        feature_set_error: str | None = None
        ack_report: bytes | None = None
        ack_error: str | None = None
        readback_responses: tuple[EepromReadResponse, ...] = ()
        notifications: tuple[DeviceNotification, ...] = ()
        preflight_report: bytes | None = None
        preflight_error: str | None = None
        preflight_profile: MainRgbProfile | None = None
        preflight_responses: tuple[EepromReadResponse, ...] = ()

        # A previous delayed 0x07 reply must not be mistaken for this write's
        # ACK. Probe briefly before the write; the dispatcher buffers unrelated
        # reports and returns an already available 0x07 reply immediately.
        try:
            stale_ack = read_correlated_input_report(
                self.transport,
                INPUT_REPORT_ID,
                0x07,
                timeout=min(0.05, self.ack_timeout),
                max_unrelated_reports=self.max_unrelated_reports,
            )
        except Exception as exc:
            preflight_error = f"Could not inspect pending Write ACK reports: {exc}"
            coordinator.reject_preflight(preflight_error)
            return self._result(
                coordinator, feature_set_result, feature_set_error, ack_report,
                ack_error, readback_responses, notifications,
                preflight_report=preflight_report, preflight_error=preflight_error,
            )
        if stale_ack is not None:
            preflight_error = "stale Write ACK found during preflight"
            preflight_report = stale_ack
            coordinator.reject_preflight(
                "A queued EEPROM Write ACK (0x07) predates this transaction; "
                "refusing to correlate it with the new write"
            )
            return self._result(
                coordinator, feature_set_result, feature_set_error, None,
                None, readback_responses, notifications,
                preflight_report=preflight_report, preflight_error=preflight_error,
            )

        # EEPROM Read responses have no transaction identifier either. A delayed
        # 0x08 reply from an earlier operation must not satisfy this write's
        # post-write verification, even when its address and length happen to match.
        try:
            stale_readback = read_correlated_input_report(
                self.transport,
                INPUT_REPORT_ID,
                0x08,
                timeout=min(0.05, self.readback_timeout),
                max_unrelated_reports=self.max_unrelated_reports,
            )
        except Exception as exc:
            preflight_error = f"Could not inspect pending EEPROM Read reports: {exc}"
            coordinator.reject_preflight(preflight_error)
            return self._result(
                coordinator, feature_set_result, feature_set_error, ack_report,
                ack_error, readback_responses, notifications,
                preflight_report=preflight_report, preflight_error=preflight_error,
            )
        if stale_readback is not None:
            preflight_report = stale_readback
            preflight_error = (
                "stale EEPROM Read response (0x08) found during preflight; "
                "refusing to use it as post-write verification"
            )
            coordinator.reject_preflight(preflight_error)
            return self._result(
                coordinator, feature_set_result, feature_set_error, ack_report,
                ack_error, readback_responses, notifications,
                preflight_report=preflight_report, preflight_error=preflight_error,
            )

        # Re-read the complete current block immediately before writing. The
        # plan is only valid for the exact snapshot from which it was built;
        # an intervening settings change must cancel the write.
        preflight_reader = EepromReader(
            self.transport,
            response_timeout=self.readback_timeout,
            max_unrelated_reports=self.max_unrelated_reports,
        )
        fresh_responses: list[EepromReadResponse] = []
        try:
            for request in plan.readback_requests:
                fresh_responses.append(preflight_reader.read_chunk(request))
            preflight_responses = tuple(fresh_responses)
            preflight_profile = MainRgbProfile.from_eeprom_responses(
                preflight_responses
            )
        except Exception as exc:
            preflight_responses = tuple(fresh_responses)
            preflight_error = (
                "Fresh pre-write Main RGB snapshot unavailable: "
                f"{type(exc).__name__}: {exc}"
            )
            coordinator.reject_preflight(preflight_error)
            return self._result(
                coordinator, feature_set_result, feature_set_error, ack_report,
                ack_error, readback_responses,
                tuple(preflight_reader.notifications),
                preflight_report=preflight_report,
                preflight_error=preflight_error,
                preflight_profile=preflight_profile,
                preflight_responses=preflight_responses,
            )

        if preflight_profile.raw != plan.current_profile.raw:
            preflight_error = (
                "Current Main RGB EEPROM profile changed since plan creation; "
                "refusing to write"
            )
            coordinator.reject_preflight(preflight_error)
            return self._result(
                coordinator, feature_set_result, feature_set_error, ack_report,
                ack_error, readback_responses,
                tuple(preflight_reader.notifications),
                preflight_report=preflight_report,
                preflight_error=preflight_error,
                preflight_profile=preflight_profile,
                preflight_responses=preflight_responses,
            )

        # A duplicate/delayed response produced during the fresh snapshot must
        # not be reused as the post-write ACK or read-back. Probe both command
        # classes again before the one-shot Feature SET.
        try:
            stale_ack = read_correlated_input_report(
                self.transport,
                INPUT_REPORT_ID,
                0x07,
                timeout=min(0.05, self.ack_timeout),
                max_unrelated_reports=self.max_unrelated_reports,
            )
            stale_readback = read_correlated_input_report(
                self.transport,
                INPUT_REPORT_ID,
                0x08,
                timeout=min(0.05, self.readback_timeout),
                max_unrelated_reports=self.max_unrelated_reports,
            )
        except Exception as exc:
            preflight_error = (
                "Could not confirm a clean Input Report queue after the fresh "
                f"snapshot: {type(exc).__name__}: {exc}"
            )
            coordinator.reject_preflight(preflight_error)
            return self._result(
                coordinator, feature_set_result, feature_set_error, ack_report,
                ack_error, readback_responses,
                tuple(preflight_reader.notifications),
                preflight_report=preflight_report,
                preflight_error=preflight_error,
                preflight_profile=preflight_profile,
                preflight_responses=preflight_responses,
            )
        if stale_ack is not None or stale_readback is not None:
            preflight_report = stale_ack if stale_ack is not None else stale_readback
            report_kind = "Write ACK (0x07)" if stale_ack is not None else "EEPROM Read (0x08)"
            preflight_error = (
                f"A delayed {report_kind} appeared during preflight; refusing to write"
            )
            coordinator.reject_preflight(preflight_error)
            return self._result(
                coordinator, feature_set_result, feature_set_error, ack_report,
                ack_error, readback_responses,
                tuple(preflight_reader.notifications),
                preflight_report=preflight_report,
                preflight_error=preflight_error,
                preflight_profile=preflight_profile,
                preflight_responses=preflight_responses,
            )

        coordinator.complete_preflight()
        coordinator.start_feature_set()
        try:
            if self.feature_set_sender is None:
                # Production path: use the transport's narrowly scoped Main RGB
                # writer and pass the validated pre-write profile (required for OFF).
                result = self.transport._send_main_rgb_write_request(
                    plan.write_request,
                    current_profile=plan.current_profile,
                )
            else:
                # Injected callbacks remain available for deterministic fault tests.
                result = self.feature_set_sender(plan.write_request)
            if isinstance(result, bool) or not isinstance(result, int) or result < 0:
                raise RuntimeError(
                    "Feature SET operation must return a non-negative integer result"
                )
            feature_set_result = result
            coordinator.record_feature_set(True)
        except Exception as exc:
            feature_set_error = f"{type(exc).__name__}: {exc}"
            coordinator.record_feature_set(False)

        if coordinator.state is MainRgbTransactionState.ACK_WAIT:
            try:
                ack_report = read_correlated_input_report(
                    self.transport,
                    INPUT_REPORT_ID,
                    0x07,
                    timeout=self.ack_timeout,
                    max_unrelated_reports=self.max_unrelated_reports,
                )
            except InputReportDispatchError as exc:
                ack_error = str(exc)
                coordinator.record_ack_unavailable(ack_error)
            except Exception as exc:
                ack_error = f"{type(exc).__name__}: {exc}"
                coordinator.record_ack_unavailable(ack_error)
            else:
                if ack_report is None:
                    coordinator.record_ack(None)
                else:
                    try:
                        ack_response: EepromWriteResponse = parse_eeprom_write_response(
                            ack_report
                        )
                    except (TypeError, ValueError) as exc:
                        ack_error = f"Invalid EEPROM Write ACK: {exc}"
                        coordinator.record_ack_invalid(ack_error)
                    else:
                        coordinator.record_ack(ack_response)

        coordinator.start_readback()
        reader = EepromReader(
            self.transport,
            response_timeout=self.readback_timeout,
            max_unrelated_reports=self.max_unrelated_reports,
        )
        responses: list[EepromReadResponse] = []
        try:
            for request in plan.readback_requests:
                responses.append(reader.read_chunk(request))
        except Exception as exc:
            readback_responses = tuple(responses)
            coordinator.mark_readback_unavailable(
                f"Independent EEPROM read-back unavailable: {type(exc).__name__}: {exc}"
            )
        else:
            readback_responses = tuple(responses)
            coordinator.complete_readback(readback_responses)
        notifications = tuple(preflight_reader.notifications) + tuple(reader.notifications)

        return self._result(
            coordinator,
            feature_set_result,
            feature_set_error,
            ack_report,
            ack_error,
            readback_responses,
            notifications,
            preflight_profile=preflight_profile,
            preflight_responses=preflight_responses,
        )

    @staticmethod
    def _result(
        coordinator: MainRgbTransactionCoordinator,
        feature_set_result: int | None,
        feature_set_error: str | None,
        ack_report: bytes | None,
        ack_error: str | None,
        readback_responses: tuple[EepromReadResponse, ...],
        notifications: tuple[DeviceNotification, ...],
        *,
        preflight_report: bytes | None = None,
        preflight_error: str | None = None,
        preflight_profile: MainRgbProfile | None = None,
        preflight_responses: tuple[EepromReadResponse, ...] = (),
    ) -> MainRgbTransactionResult:
        return MainRgbTransactionResult(
            coordinator=coordinator,
            feature_set_result=feature_set_result,
            feature_set_error=feature_set_error,
            ack_report=ack_report,
            ack_error=ack_error,
            readback_responses=readback_responses,
            notifications=notifications,
            preflight_report=preflight_report,
            preflight_error=preflight_error,
            preflight_profile=preflight_profile,
            preflight_responses=preflight_responses,
        )


__all__ = [
    "MainRgbTransactionIO",
    "MainRgbTransactionPreflightError",
    "MainRgbTransactionResult",
    "MainRgbTransactionService",
]
