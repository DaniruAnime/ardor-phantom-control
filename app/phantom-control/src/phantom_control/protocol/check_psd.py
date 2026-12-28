from __future__ import annotations

import secrets
from dataclasses import dataclass
from math import isfinite
from time import monotonic
from typing import Protocol

from phantom_control.device import PHANTOM_PRODUCT_IDS, PHANTOM_VENDOR_ID
from phantom_control.protocol.input_reports import serialized_transport_function
from phantom_control.protocol.reports import (
    VendorResponse,
    calculate_checksum,
    parse_vendor_response,
)


CHECK_PSD_COMMAND = 0x01
FEATURE_REPORT_ID = 0x08
INPUT_REPORT_ID = 0x09
FEATURE_REPORT_LENGTH = 17
FEATURE_REPORT_BODY_LENGTH = 15
NONCE_LENGTH = 4
NONCE_MIN = 1
NONCE_MAX = 100
DEFAULT_CHECK_PSD_TIMEOUT = 0.6
MAX_UNRELATED_REPORTS = 256


@dataclass(frozen=True, slots=True)
class CheckPsdRequest:
    """Reconstructed read-only CheckPsd (0x01) command.

    The Windows driver's 0x0044E420 builds a 15-byte body with command 0x01,
    marker 0x08 at body offset 4 and four pseudo-random bytes at offsets 5..8.
    Each random byte is ``rand() % 100 + 1``. The original implementation
    seeds its PRNG from system time; this implementation uses the OS CSPRNG
    while preserving the driver's accepted byte range.

    The 32-bit EDX argument at the function entry is overwritten before it is
    copied into the command body. It is not a request pointer or payload.
    """

    nonce: bytes

    def __post_init__(self) -> None:
        data = bytes(self.nonce)
        if len(data) != NONCE_LENGTH:
            raise ValueError(f"CheckPsd nonce must contain exactly {NONCE_LENGTH} bytes")
        if any(value < NONCE_MIN or value > NONCE_MAX for value in data):
            raise ValueError(
                f"CheckPsd nonce bytes must be in range {NONCE_MIN}..{NONCE_MAX}"
            )
        object.__setattr__(self, "nonce", data)

    @classmethod
    def create(cls) -> "CheckPsdRequest":
        """Generate a nonce with the same value range as the Windows driver."""
        return cls(bytes(secrets.randbelow(NONCE_MAX) + NONCE_MIN for _ in range(NONCE_LENGTH)))

    def to_feature_report(self) -> bytes:
        body = bytearray(FEATURE_REPORT_BODY_LENGTH)
        body[0] = CHECK_PSD_COMMAND
        body[4] = 0x08
        body[5:9] = self.nonce

        report = bytearray((FEATURE_REPORT_ID,))
        report.extend(body)
        report.append(calculate_checksum(bytes(report)))
        assert len(report) == FEATURE_REPORT_LENGTH
        return bytes(report)


@dataclass(frozen=True, slots=True)
class DeviceIdentity:
    """Identity fields returned by the driver's CheckPsd command."""

    response: VendorResponse
    status: int
    cid: int
    mid: int


def parse_check_psd_response(
    report: bytes | VendorResponse,
) -> DeviceIdentity:
    """Parse the 17-byte CheckPsd response (Input Report 0x09).

    The Windows routine strips the report ID before processing the payload:
    command is payload[0], status is payload[1], and CID/MID are payload[8:10].
    In the shared ``VendorResponse`` representation, command is separate and
    payload starts at full report offset 2, therefore CID/MID are payload[8]
    and payload[9].
    """
    if isinstance(report, VendorResponse):
        response = report
    else:
        response = parse_vendor_response(report)

    if response.report_id != INPUT_REPORT_ID:
        raise ValueError(
            f"Unexpected report ID: 0x{response.report_id:02X}"
        )

    if response.command_id != CHECK_PSD_COMMAND:
        raise ValueError(
            f"Unexpected CheckPsd response code: 0x{response.command_id:02X}"
        )

    if len(response.payload) < 10:
        raise ValueError(
            f"CheckPsd response payload is too short: "
            f"{len(response.payload)} bytes"
        )

    return DeviceIdentity(
        response=response,
        status=response.payload[0],
        cid=response.payload[8],
        mid=response.payload[9],
    )


class CheckPsdTransport(Protocol):
    device: object
    info: object | None

    def send_check_psd_request(self, request: CheckPsdRequest) -> int: ...

    def read_input_report(
        self, timeout: float = 1.0, max_length: int = 64
    ) -> bytes | None: ...


class CheckPsdError(RuntimeError):
    """Base class for CheckPsd command errors."""


class CheckPsdTimeout(CheckPsdError):
    """The device did not return a CheckPsd response in time."""


class CheckPsdStatusError(CheckPsdError):
    """The device returned a non-zero CheckPsd status."""


@serialized_transport_function
def query_device_identity(
    transport: CheckPsdTransport,
    *,
    timeout: float = DEFAULT_CHECK_PSD_TIMEOUT,
    max_unrelated_reports: int = MAX_UNRELATED_REPORTS,
) -> DeviceIdentity:
    """Send one typed CheckPsd request and read its response from IF01.

    This is an explicit read-only identity query. It does not write EEPROM,
    issue command 0x09, or accept arbitrary report bytes. The timeout matches
    the original driver's three 200-ms response waits. No request resend is
    attempted, so a timeout cannot accidentally duplicate a command.
    """
    if not isinstance(timeout, (int, float)) or not isfinite(timeout) or timeout <= 0:
        raise ValueError("timeout must be a finite positive number")
    if (
        isinstance(max_unrelated_reports, bool)
        or not isinstance(max_unrelated_reports, int)
        or max_unrelated_reports < 1
    ):
        raise ValueError("max_unrelated_reports must be a positive integer")

    device = getattr(transport, "device", None)
    if device is None or getattr(device, "vendor_id", None) != PHANTOM_VENDOR_ID:
        raise CheckPsdError("Transport is not associated with Phantom PRO VID 0x25A7")
    product_id = getattr(device, "product_id", None)
    if product_id not in PHANTOM_PRODUCT_IDS:
        raise CheckPsdError("Transport has an unsupported Phantom PRO product ID")
    if getattr(device, "interface_number", None) != 1:
        raise CheckPsdError("Refusing CheckPsd outside HID interface IF01")

    info = getattr(transport, "info", None)
    if info is None:
        raise CheckPsdError("HID raw identity has not been verified by opening the transport")
    if (
        getattr(info, "vendor_id", None) != PHANTOM_VENDOR_ID
        or getattr(info, "product_id", None) != product_id
    ):
        raise CheckPsdError("Opened HID interface reports an unexpected VID/PID")

    from phantom_control.protocol.input_reports import read_correlated_input_report

    request = CheckPsdRequest.create()
    transport.send_check_psd_request(request)

    deadline = monotonic() + timeout
    while True:
        remaining = deadline - monotonic()
        if remaining <= 0:
            raise CheckPsdTimeout(
                "Phantom PRO did not return a CheckPsd (0x01) response in time"
            )
        report = read_correlated_input_report(
            transport,
            INPUT_REPORT_ID,
            CHECK_PSD_COMMAND,
            timeout=min(0.2, remaining),
            max_length=64,
            max_unrelated_reports=max_unrelated_reports,
        )
        if report is not None:
            break

    identity = parse_check_psd_response(report)
    if identity.status != 0:
        raise CheckPsdStatusError(
            f"CheckPsd failed with device status 0x{identity.status:02X}"
        )
    return identity
