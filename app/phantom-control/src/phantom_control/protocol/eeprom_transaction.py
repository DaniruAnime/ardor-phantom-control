"""Generic guarded EEPROM transactions for confirmed Phantom PRO regions.

The plan layer is pure/offline.  The service is the only layer in this
package that sequences HID I/O: it takes a fresh baseline, sends each
allowlisted chunk once, and always performs an independent canonical read-back.
There is deliberately no retry path for a Feature SET or an ACK.
"""

from __future__ import annotations

from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from enum import Enum
from math import isfinite
from typing import Callable, Protocol

from phantom_control.device import PHANTOM_PRODUCT_IDS, PHANTOM_VENDOR_ID
from phantom_control.protocol.eeprom import (
    EepromReadRequest,
    EepromReadResponse,
    EepromWriteRequest,
    EepromWriteResponse,
    collect_eeprom_readback_range,
    is_confirmed_eeprom_write_range,
    parse_eeprom_write_response,
)
from phantom_control.protocol.eeprom_reader import EepromReader
from phantom_control.protocol.events import DeviceNotification
from phantom_control.protocol.input_reports import (
    read_correlated_input_report,
    serialized_transport_method,
)
from phantom_control.protocol.read_plan import (
    build_eeprom_range_readback_plan,
    build_eeprom_read_plan,
)


class EepromTransactionState(str, Enum):
    PREFLIGHT = "preflight"
    WRITING = "writing"
    READBACK = "readback"
    VERIFIED = "verified"
    FAILED = "failed"
    INDETERMINATE = "indeterminate"


@dataclass(frozen=True, slots=True)
class EepromSnapshotRegion:
    address: int
    data: bytes

    def __post_init__(self) -> None:
        if isinstance(self.address, bool) or not isinstance(self.address, int):
            raise TypeError("snapshot address must be an integer")
        if not 0 <= self.address <= 0xFFFF:
            raise ValueError("snapshot address is outside EEPROM")
        if not isinstance(self.data, (bytes, bytearray, memoryview)):
            raise TypeError("snapshot data must be bytes-like")
        value = bytes(self.data)
        if not value or self.address + len(value) > 0x10000:
            raise ValueError("snapshot region is invalid")
        object.__setattr__(self, "data", value)


def _normalize_regions(
    regions: Mapping[str, bytes] | Mapping[int, bytes] | Sequence[EepromSnapshotRegion],
) -> tuple[EepromSnapshotRegion, ...]:
    if isinstance(regions, Mapping):
        output: list[EepromSnapshotRegion] = []
        for key, value in regions.items():
            if isinstance(key, str):
                raise TypeError(
                    "named snapshots must be converted to EepromSnapshotRegion "
                    "before constructing a generic plan"
                )
            output.append(EepromSnapshotRegion(key, value))
        regions = output
    else:
        regions = tuple(regions)
    if not regions or any(not isinstance(item, EepromSnapshotRegion) for item in regions):
        raise TypeError("regions must contain EepromSnapshotRegion values")
    ordered = tuple(sorted(regions, key=lambda item: item.address))
    for previous, current in zip(ordered, ordered[1:]):
        if previous.address + len(previous.data) > current.address:
            raise ValueError("snapshot regions must not overlap")
    return ordered


@dataclass(frozen=True, slots=True)
class EepromReadModifyWritePlan:
    """A complete RMW proposal over one or more confirmed EEPROM regions."""

    current_regions: tuple[EepromSnapshotRegion, ...]
    expected_regions: tuple[EepromSnapshotRegion, ...]
    write_requests: tuple[EepromWriteRequest, ...]
    readback_requests: tuple[EepromReadRequest, ...]
    label: str = "EEPROM"

    def __post_init__(self) -> None:
        current = _normalize_regions(self.current_regions)
        expected = _normalize_regions(self.expected_regions)
        writes = tuple(self.write_requests)
        reads = tuple(self.readback_requests)
        if any(not isinstance(item, EepromWriteRequest) for item in writes):
            raise TypeError("write_requests must contain EepromWriteRequest values")
        if any(not isinstance(item, EepromReadRequest) for item in reads):
            raise TypeError("readback_requests must contain EepromReadRequest values")
        if not reads:
            raise ValueError("at least one canonical read-back request is required")
        if not isinstance(self.label, str) or not self.label.strip():
            raise ValueError("label must be a non-empty string")

        def find_cover(address: int, length: int, source):
            end = address + length
            for item in source:
                if item.address <= address and end <= item.address + len(item.data):
                    return item.data[address - item.address: end - item.address]
            return None

        for request in writes:
            before = find_cover(request.address, request.length, current)
            after = find_cover(request.address, request.length, expected)
            if before is None or after != request.data:
                raise ValueError("write request is not represented by the RMW snapshots")
        object.__setattr__(self, "current_regions", current)
        object.__setattr__(self, "expected_regions", expected)
        object.__setattr__(self, "write_requests", writes)
        object.__setattr__(self, "readback_requests", reads)

    @property
    def changed(self) -> bool:
        return bool(self.write_requests)

    def _collect(
        self,
        responses: Sequence[EepromReadResponse] | EepromReadResponse,
    ) -> tuple[bytes, ...]:
        if isinstance(responses, EepromReadResponse):
            responses = (responses,)
        return tuple(
            collect_eeprom_readback_range(
                region.address,
                len(region.data),
                responses,
            )
            for region in self.expected_regions
        )

    def assess_readback(
        self,
        responses: Sequence[EepromReadResponse] | EepromReadResponse,
    ) -> bool:
        actual = self._collect(responses)
        return all(
            expected.data == value
            for expected, value in zip(self.expected_regions, actual, strict=True)
        )


def build_rmw_plan(
    *,
    current_regions: Sequence[EepromSnapshotRegion],
    expected_regions: Sequence[EepromSnapshotRegion],
    write_requests: Sequence[EepromWriteRequest],
    region_keys: Sequence[str],
    label: str,
) -> EepromReadModifyWritePlan:
    """Construct a plan using only canonical reads from ``region_keys``."""
    canonical_plan = build_eeprom_read_plan()
    selected: dict[tuple[int, int], EepromReadRequest] = {}
    from phantom_control.protocol.profiles import EEPROM_REGIONS

    for key in region_keys:
        try:
            region = EEPROM_REGIONS[key]
        except KeyError as exc:
            raise ValueError(f"Unknown EEPROM region key: {key!r}") from exc
        for request in build_eeprom_range_readback_plan(
            region.address,
            region.length,
            plan=canonical_plan,
        ):
            selected[(request.address, request.length)] = request
    read_requests = tuple(
        selected[key] for key in sorted(selected)
    )
    return EepromReadModifyWritePlan(
        current_regions=tuple(current_regions),
        expected_regions=tuple(expected_regions),
        write_requests=tuple(write_requests),
        readback_requests=read_requests,
        label=label,
    )


class EepromTransactionIO(Protocol):
    device: object
    info: object | None

    def send_eeprom_read_request(self, request: EepromReadRequest) -> int: ...
    def _send_eeprom_write_request(self, request: EepromWriteRequest) -> int: ...
    def read_input_report_for(self, report_id: int, command_id: int, timeout: float = 1.0,
                              max_length: int = 64, *, max_unrelated_reports: int = 256,
                              consume_unmatched: Callable[[bytes], bool] | None = None) -> bytes | None: ...


@dataclass(frozen=True, slots=True)
class EepromTransactionResult:
    state: EepromTransactionState
    plan: EepromReadModifyWritePlan
    feature_set_results: tuple[int, ...]
    feature_set_errors: tuple[str, ...]
    ack_reports: tuple[bytes | None, ...]
    ack_errors: tuple[str | None, ...]
    readback_responses: tuple[EepromReadResponse, ...]
    notifications: tuple[DeviceNotification, ...]
    error: str | None = None

    @property
    def verified(self) -> bool:
        return self.state is EepromTransactionState.VERIFIED

    @property
    def feature_set_attempts(self) -> int:
        return len(self.feature_set_results) + len(self.feature_set_errors)


class EepromTransactionPreflightError(RuntimeError):
    """The transport identity or generic plan is unsafe for live I/O."""


class EepromTransactionService:
    """Execute one guarded multi-chunk EEPROM transaction without retries."""

    def __init__(
        self,
        transport: EepromTransactionIO,
        *,
        ack_timeout: float = 1.0,
        readback_timeout: float = 1.0,
        max_unrelated_reports: int = 256,
    ) -> None:
        for value, name in ((ack_timeout, "ack_timeout"), (readback_timeout, "readback_timeout")):
            if isinstance(value, bool) or not isinstance(value, (int, float)) or not isfinite(value) or value <= 0:
                raise ValueError(f"{name} must be a finite positive number")
        if isinstance(max_unrelated_reports, bool) or not isinstance(max_unrelated_reports, int) or max_unrelated_reports < 1:
            raise ValueError("max_unrelated_reports must be a positive integer")
        self.transport = transport
        self.ack_timeout = float(ack_timeout)
        self.readback_timeout = float(readback_timeout)
        self.max_unrelated_reports = max_unrelated_reports

    def _validate_transport(self) -> None:
        device = getattr(self.transport, "device", None)
        if device is None or getattr(device, "vendor_id", None) != PHANTOM_VENDOR_ID:
            raise EepromTransactionPreflightError("Transport is not associated with Phantom PRO VID 0x25A7")
        product = getattr(device, "product_id", None)
        if product not in PHANTOM_PRODUCT_IDS or getattr(device, "interface_number", None) != 1:
            raise EepromTransactionPreflightError("EEPROM writes are permitted only on Phantom PRO HID IF01")
        info = getattr(self.transport, "info", None)
        if info is None or getattr(info, "vendor_id", None) != PHANTOM_VENDOR_ID or getattr(info, "product_id", None) != product:
            raise EepromTransactionPreflightError("Opened HID interface identity has not been verified")
        if not callable(getattr(self.transport, "send_eeprom_read_request", None)) or not callable(getattr(self.transport, "_send_eeprom_write_request", None)):
            raise EepromTransactionPreflightError("Transport does not provide typed EEPROM read/write support")
        if not callable(getattr(self.transport, "read_input_report_for", None)):
            raise EepromTransactionPreflightError(
                "Transaction service requires the buffered correlated Input Report dispatcher"
            )

    def _validate_plan(self, plan: EepromReadModifyWritePlan) -> None:
        canonical = {
            (request.address, request.length)
            for request in build_eeprom_read_plan().requests
        }
        if any(
            (request.address, request.length) not in canonical
            for request in plan.readback_requests
        ):
            raise EepromTransactionPreflightError(
                "EEPROM read-back plan must use canonical EEPROM chunks"
            )
        if any(
            not is_confirmed_eeprom_write_range(request.address, request.length)
            for request in plan.write_requests
        ):
            raise EepromTransactionPreflightError(
                "EEPROM write plan contains a range outside the confirmed allowlist"
            )

    def _read(self, requests: Sequence[EepromReadRequest]) -> tuple[tuple[EepromReadResponse, ...], tuple[DeviceNotification, ...]]:
        reader = EepromReader(
            self.transport,
            response_timeout=self.readback_timeout,
            max_unrelated_reports=self.max_unrelated_reports,
        )
        responses = tuple(reader.read_chunk(request) for request in requests)
        return responses, tuple(reader.notifications)

    def _result(self, plan, state, *, results=(), errors=(), acks=(), ack_errors=(),
                responses=(), notifications=(), error=None):
        return EepromTransactionResult(
            state=state,
            plan=plan,
            feature_set_results=tuple(results),
            feature_set_errors=tuple(errors),
            ack_reports=tuple(acks),
            ack_errors=tuple(ack_errors),
            readback_responses=tuple(responses),
            notifications=tuple(notifications),
            error=error,
        )

    @serialized_transport_method
    def execute(self, plan: EepromReadModifyWritePlan) -> EepromTransactionResult:
        if not isinstance(plan, EepromReadModifyWritePlan):
            raise TypeError("plan must be an EepromReadModifyWritePlan")
        self._validate_plan(plan)
        self._validate_transport()

        # A queued response is never allowed to become this transaction's ACK
        # or read-back.  The protocol has no transaction identifier.
        for command, timeout, description in (
            (0x07, min(.05, self.ack_timeout), "Write ACK"),
            (0x08, min(.05, self.readback_timeout), "EEPROM Read"),
        ):
            stale = read_correlated_input_report(
                self.transport, 0x09, command, timeout=timeout,
                max_unrelated_reports=self.max_unrelated_reports,
            )
            if stale is not None:
                return self._result(
                    plan, EepromTransactionState.FAILED,
                    error=f"stale {description} response found during preflight",
                )

        try:
            baseline, notifications = self._read(plan.readback_requests)
            actual = plan._collect(baseline)
        except Exception as exc:
            return self._result(
                plan, EepromTransactionState.FAILED,
                error=f"fresh EEPROM preflight unavailable: {type(exc).__name__}: {exc}",
            )
        expected_current = tuple(region.data for region in plan.current_regions)
        if actual != expected_current:
            return self._result(plan, EepromTransactionState.FAILED, notifications=notifications,
                                responses=baseline, error="EEPROM baseline changed since plan creation")

        # Recheck the queue after the fresh snapshot, then send each chunk once.
        for command, timeout, description in (
            (0x07, min(.05, self.ack_timeout), "Write ACK"),
            (0x08, min(.05, self.readback_timeout), "EEPROM Read"),
        ):
            stale = read_correlated_input_report(
                self.transport, 0x09, command, timeout=timeout,
                max_unrelated_reports=self.max_unrelated_reports,
            )
            if stale is not None:
                return self._result(plan, EepromTransactionState.FAILED, notifications=notifications,
                                    responses=baseline,
                                    error=f"delayed {description} response appeared during preflight")

        results: list[int] = []
        errors: list[str] = []
        acks: list[bytes | None] = []
        ack_errors: list[str | None] = []
        for request in plan.write_requests:
            try:
                result = self.transport._send_eeprom_write_request(request)
                if isinstance(result, bool) or not isinstance(result, int) or result < 0:
                    raise RuntimeError("Feature SET returned an invalid result")
                results.append(result)
            except Exception as exc:
                errors.append(f"{type(exc).__name__}: {exc}")
                # Do not send later chunks after an uncertain SET.  Read-back
                # still runs and classifies any partial update.
                break
            try:
                report = read_correlated_input_report(
                    self.transport, 0x09, 0x07, timeout=self.ack_timeout,
                    max_unrelated_reports=self.max_unrelated_reports,
                )
                acks.append(report)
                if report is None:
                    ack_errors.append("EEPROM Write ACK timeout")
                else:
                    response: EepromWriteResponse = parse_eeprom_write_response(report)
                    ack_errors.append(None if response.succeeded else f"EEPROM Write rejected with status 0x{response.status:02X}")
                    if not response.succeeded:
                        break
            except Exception as exc:
                ack_errors.append(f"{type(exc).__name__}: {exc}")
                break

        try:
            readback, read_notifications = self._read(plan.readback_requests)
        except Exception as exc:
            return self._result(plan, EepromTransactionState.INDETERMINATE,
                                results=results, errors=errors, acks=acks, ack_errors=ack_errors,
                                notifications=notifications,
                                error=f"independent EEPROM read-back unavailable: {type(exc).__name__}: {exc}")
        all_notifications = notifications + read_notifications
        try:
            verified = plan.assess_readback(readback)
        except Exception as exc:
            return self._result(plan, EepromTransactionState.INDETERMINATE,
                                results=results, errors=errors, acks=acks, ack_errors=ack_errors,
                                responses=readback, notifications=all_notifications,
                                error=f"EEPROM read-back could not be verified: {type(exc).__name__}: {exc}")
        if verified:
            return self._result(plan, EepromTransactionState.VERIFIED,
                                results=results, errors=errors, acks=acks, ack_errors=ack_errors,
                                responses=readback, notifications=all_notifications)
        return self._result(plan, EepromTransactionState.FAILED,
                            results=results, errors=errors, acks=acks, ack_errors=ack_errors,
                            responses=readback, notifications=all_notifications,
                            error="EEPROM read-back differs from the planned RMW result")


__all__ = [
    "EepromReadModifyWritePlan",
    "EepromSnapshotRegion",
    "EepromTransactionIO",
    "EepromTransactionPreflightError",
    "EepromTransactionResult",
    "EepromTransactionService",
    "EepromTransactionState",
    "build_rmw_plan",
]
