"""Bounded read-only EEPROM capture for ARDOR GAMING Phantom PRO.

This module issues only typed command-0x08 EEPROM reads. It never writes
EEPROM or sends command 0x09. CheckPsd identity queries are implemented as a
separate opt-in operation in protocol.check_psd and are not part of a capture.
Device identity is checked from kernel HID raw info (VID/PID) and IF01.
"""

from __future__ import annotations

from dataclasses import dataclass
from math import isfinite
from time import monotonic
from typing import Callable, Protocol

from phantom_control.device import PHANTOM_PRODUCT_IDS, PHANTOM_VENDOR_ID
from phantom_control.protocol.device_profile import DeviceProfile, ProfileIdentity
from phantom_control.protocol.eeprom import (
    EepromReadRequest,
    EepromReadResponse,
    parse_eeprom_read_response,
)
from phantom_control.protocol.events import DeviceNotification, parse_device_notification
from phantom_control.protocol.input_reports import serialized_transport_method
from phantom_control.protocol.input_reports import read_correlated_input_report
from phantom_control.protocol.read_plan import (
    DEFAULT_PROFILE_REGION_KEYS,
    EepromReadPlan,
    build_eeprom_read_plan,
)


DEFAULT_RESPONSE_TIMEOUT = 1.0
MAX_UNRELATED_REPORTS_PER_REQUEST = 256
EXPECTED_SENSOR_ID_FROM_DRIVER_CONFIG = 0x3395


class EepromCaptureError(RuntimeError):
    """Base class for safe EEPROM capture errors."""


class EepromReadTimeout(EepromCaptureError):
    """No correlated EEPROM response arrived before the timeout."""


class EepromReadStatusError(EepromCaptureError):
    """The device returned a non-zero status for an EEPROM read."""


class EepromReadTransport(Protocol):
    """Minimal interface required by the read-only capture service."""

    device: object
    info: object | None

    def send_eeprom_read_request(self, request: EepromReadRequest) -> int: ...

    def read_input_report(
        self, timeout: float = 1.0, max_length: int = 64
    ) -> bytes | None: ...


ProgressCallback = Callable[[int, int, EepromReadRequest], None]
NotificationCallback = Callable[[DeviceNotification], None]


@dataclass(frozen=True, slots=True)
class EepromCaptureResult:
    profile: DeviceProfile
    responses: tuple[EepromReadResponse, ...]
    plan: EepromReadPlan
    elapsed_seconds: float
    notifications: tuple[DeviceNotification, ...]

    @property
    def bytes_read(self) -> int:
        return sum(len(response.data) for response in self.responses)


class EepromReader:
    """Reads one response for each typed EEPROM request, with correlation."""

    def __init__(
        self,
        transport: EepromReadTransport,
        *,
        response_timeout: float = DEFAULT_RESPONSE_TIMEOUT,
        max_unrelated_reports: int = MAX_UNRELATED_REPORTS_PER_REQUEST,
        notification_callback: NotificationCallback | None = None,
    ) -> None:
        if not isinstance(response_timeout, (int, float)) or not isfinite(response_timeout) or response_timeout <= 0:
            raise ValueError("response_timeout must be a finite positive number")
        if isinstance(max_unrelated_reports, bool) or not isinstance(max_unrelated_reports, int) or max_unrelated_reports < 1:
            raise ValueError("max_unrelated_reports must be a positive integer")
        self.transport = transport
        self.response_timeout = response_timeout
        self.max_unrelated_reports = max_unrelated_reports
        self.notification_callback = notification_callback
        self.notifications: list[DeviceNotification] = []

    @serialized_transport_method
    def read_chunk(self, request: EepromReadRequest) -> EepromReadResponse:
        if not isinstance(request, EepromReadRequest):
            raise TypeError("request must be EepromReadRequest")

        self.transport.send_eeprom_read_request(request)

        def consume_notification(report: bytes) -> bool:
            # The dedicated asynchronous notification shares Input Report ID
            # 0x09 but carries internal type 0x0A and has no response checksum.
            if len(report) >= 2 and report[0] == 0x09 and report[1] == 0x0A:
                notification = parse_device_notification(report)
                self.notifications.append(notification)
                if self.notification_callback is not None:
                    self.notification_callback(notification)
                return True
            return False

        deadline = monotonic() + self.response_timeout
        while True:
            remaining = deadline - monotonic()
            if remaining <= 0:
                raise EepromReadTimeout(
                    f"Timeout waiting for EEPROM 0x{request.address:04X} "
                    f"(+{request.length}) response"
                )
            report = read_correlated_input_report(
                self.transport,
                0x09,
                0x08,
                timeout=remaining,
                max_length=64,
                max_unrelated_reports=self.max_unrelated_reports,
                consume_unmatched=consume_notification,
            )
            if report is not None:
                break

        response = parse_eeprom_read_response(report, request=request)
        if not response.succeeded:
            raise EepromReadStatusError(
                f"EEPROM read at 0x{request.address:04X} failed: "
                f"device status 0x{response.status:02X}"
            )
        return response


def capture_device_profile(
    transport: EepromReadTransport,
    *,
    response_timeout: float = DEFAULT_RESPONSE_TIMEOUT,
    plan: EepromReadPlan | None = None,
    progress_callback: ProgressCallback | None = None,
    notification_callback: NotificationCallback | None = None,
) -> EepromCaptureResult:
    """Capture all documented profile regions using read-only command 0x08.

    The device must already be opened by the caller. Kernel VID/PID and IF01
    are checked before any Feature Report is transmitted. This function only
    sends EEPROM Read (0x08); CID/MID remain unknown until a separate, explicit
    CheckPsd identity query is requested.
    The PAW3395 sensor ID is carried as a static expectation from the bundled
    original driver's Cfg.ini, not as a value queried from the mouse.
    """
    device = getattr(transport, "device", None)
    if device is None or getattr(device, "vendor_id", None) != PHANTOM_VENDOR_ID:
        raise EepromCaptureError("Transport is not associated with Phantom PRO VID 0x25A7")
    product_id = getattr(device, "product_id", None)
    if product_id not in PHANTOM_PRODUCT_IDS:
        raise EepromCaptureError("Transport is not associated with a supported Phantom PRO PID")
    if getattr(device, "interface_number", None) != 1:
        raise EepromCaptureError("Refusing EEPROM capture outside HID interface IF01")

    info = getattr(transport, "info", None)
    if info is None:
        raise EepromCaptureError("HID raw identity has not been verified by opening the transport")
    if (
        getattr(info, "vendor_id", None) != PHANTOM_VENDOR_ID
        or getattr(info, "product_id", None) != product_id
    ):
        raise EepromCaptureError("Opened HID interface reports an unexpected VID/PID")

    read_plan = plan or build_eeprom_read_plan()
    allowed_region_keys = set(DEFAULT_PROFILE_REGION_KEYS)
    if not read_plan.region_keys or any(
        key not in allowed_region_keys for key in read_plan.region_keys
    ):
        raise EepromCaptureError(
            "Capture plan contains a region outside the documented basic profile"
        )
    try:
        canonical_plan = build_eeprom_read_plan(
            read_plan.region_keys,
            max_chunk_size=read_plan.max_chunk_size,
        )
    except (TypeError, ValueError) as exc:
        raise EepromCaptureError(f"Invalid EEPROM capture plan: {exc}") from exc
    if read_plan.requests != canonical_plan.requests:
        raise EepromCaptureError(
            "Capture plan requests do not exactly match the documented EEPROM ranges"
        )
    if read_plan.total_bytes > build_eeprom_read_plan().total_bytes:
        raise EepromCaptureError("Capture plan exceeds the bounded 172-byte profile read")

    reader = EepromReader(
        transport,
        response_timeout=response_timeout,
        notification_callback=notification_callback,
    )
    started = monotonic()
    responses: list[EepromReadResponse] = []
    total = len(read_plan.requests)

    for index, request in enumerate(read_plan.requests, start=1):
        response = reader.read_chunk(request)
        responses.append(response)
        if progress_callback is not None:
            progress_callback(index, total, request)

    identity = ProfileIdentity(
        vendor_id=PHANTOM_VENDOR_ID,
        product_id=product_id,
        sensor_id=EXPECTED_SENSOR_ID_FROM_DRIVER_CONFIG,
        cid=None,
        mid=None,
        model="ARDOR GAMING Phantom PRO",
    )
    assembled = DeviceProfile.from_eeprom_responses(
        responses,
        identity=identity,
        region_keys=read_plan.region_keys,
        require_all=True,
    )
    profile = DeviceProfile.from_region_bytes(
        assembled.raw_regions,
        identity=identity,
        source=(
            "live-eeprom-capture; sensor_id=0x3395 is an expectation from the "
            "bundled original-driver Cfg.ini; CID/MID were not queried"
        ),
    )
    return EepromCaptureResult(
        profile=profile,
        responses=tuple(responses),
        plan=read_plan,
        elapsed_seconds=monotonic() - started,
        notifications=tuple(reader.notifications),
    )


__all__ = [
    "DEFAULT_RESPONSE_TIMEOUT",
    "EXPECTED_SENSOR_ID_FROM_DRIVER_CONFIG",
    "EepromCaptureError",
    "EepromCaptureResult",
    "EepromReadStatusError",
    "EepromReadTimeout",
    "EepromReader",
    "capture_device_profile",
]
