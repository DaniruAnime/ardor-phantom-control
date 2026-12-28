from __future__ import annotations

from dataclasses import dataclass


INPUT_REPORT_LENGTHS = {
    0x02: 8,
    0x09: 17,
}

FEATURE_REPORT_LENGTHS = {
    0x06: 8,
    0x08: 17,
}


@dataclass(frozen=True, slots=True)
class VendorResponse:
    report_id: int
    command_id: int
    payload: bytes
    checksum: int


def calculate_checksum(data: bytes) -> int:
    """
    Calculate the protocol checksum.

    The sum includes the HID Report ID.
    """
    return (0x55 - sum(data)) & 0xFF


def parse_vendor_response(
    report: bytes,
) -> VendorResponse:
    """Parse and validate a Phantom PRO vendor response."""

    expected_length = INPUT_REPORT_LENGTHS[0x09]

    if len(report) != expected_length:
        raise ValueError(
            f"Invalid response length: {len(report)}, "
            f"expected {expected_length}"
        )

    if report[0] != 0x09:
        raise ValueError(
            f"Unexpected Report ID: 0x{report[0]:02X}"
        )

    expected_checksum = calculate_checksum(report[:-1])
    received_checksum = report[-1]

    if received_checksum != expected_checksum:
        raise ValueError(
            f"Invalid checksum: received 0x{received_checksum:02X}, "
            f"expected 0x{expected_checksum:02X}"
        )

    return VendorResponse(
        report_id=report[0],
        command_id=report[1],
        payload=report[2:-1],
        checksum=received_checksum,
    )
