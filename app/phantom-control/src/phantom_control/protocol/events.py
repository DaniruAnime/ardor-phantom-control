from __future__ import annotations

from dataclasses import dataclass
from enum import IntEnum, IntFlag


INPUT_REPORT_ID = 0x09
DEVICE_NOTIFICATION_TYPE = 0x0A
DEVICE_NOTIFICATION_LENGTH = 17


class NotificationFlag(IntFlag):
    DPI_LEVEL = 0x01
    POLLING_RATE = 0x02
    RESET = 0x04
    DPI_EFFECT_CHANGED = 0x20
    LOGO_RGB_CHANGED = 0x40
    MAIN_RGB_CHANGED = 0x80


class DeviceEventType(IntEnum):
    DPI_LEVEL = 1
    POLLING_RATE = 2
    RESET = 3
    MAIN_RGB_CHANGED = 4
    LOGO_RGB_CHANGED = 5
    DPI_EFFECT_CHANGED = 6


@dataclass(frozen=True, slots=True)
class DeviceEvent:
    """One event emitted by the driver's internal 0x0A notification."""

    event_type: DeviceEventType
    value: int | None


@dataclass(frozen=True, slots=True)
class DeviceNotification:
    """Decoded event bitfield from an Input Report ID 0x09."""

    flags: int
    events: tuple[DeviceEvent, ...]
    unknown_flags: int


def parse_device_notification(report: bytes) -> DeviceNotification:
    """Decode an asynchronous device notification without I/O.

    Layout established from the original driver's service-thread parser:
      report[0]  HID Report ID (0x09)
      report[1]  internal notification type (0x0A)
      report[6]  event bitfield
      report[7]  DPI index, when bit 0 is set
      report[8]  polling-rate code (low nibble), when bit 1 is set
      report[10] reset/event value, when bit 2 is set

    The Windows driver does not validate the trailing byte as a checksum
    in this notification path, so this parser deliberately does not impose
    the response checksum rule used by parse_vendor_response().
    """
    if len(report) != DEVICE_NOTIFICATION_LENGTH:
        raise ValueError(
            f"Invalid notification length: {len(report)}, "
            f"expected {DEVICE_NOTIFICATION_LENGTH}"
        )

    if report[0] != INPUT_REPORT_ID:
        raise ValueError(
            f"Unexpected notification Report ID: 0x{report[0]:02X}"
        )

    if report[1] != DEVICE_NOTIFICATION_TYPE:
        raise ValueError(
            "Unexpected internal notification type: "
            f"0x{report[1]:02X}"
        )

    flags = report[6]
    events: list[DeviceEvent] = []

    if flags & NotificationFlag.DPI_LEVEL:
        events.append(
            DeviceEvent(DeviceEventType.DPI_LEVEL, report[7])
        )

    if flags & NotificationFlag.POLLING_RATE:
        events.append(
            DeviceEvent(DeviceEventType.POLLING_RATE, report[8] & 0x0F)
        )

    if flags & NotificationFlag.RESET:
        events.append(
            DeviceEvent(DeviceEventType.RESET, report[10])
        )

    if flags & NotificationFlag.MAIN_RGB_CHANGED:
        events.append(
            DeviceEvent(DeviceEventType.MAIN_RGB_CHANGED, None)
        )

    if flags & NotificationFlag.LOGO_RGB_CHANGED:
        events.append(
            DeviceEvent(DeviceEventType.LOGO_RGB_CHANGED, None)
        )

    if flags & NotificationFlag.DPI_EFFECT_CHANGED:
        events.append(
            DeviceEvent(DeviceEventType.DPI_EFFECT_CHANGED, None)
        )

    known_mask = int(
        NotificationFlag.DPI_LEVEL
        | NotificationFlag.POLLING_RATE
        | NotificationFlag.RESET
        | NotificationFlag.DPI_EFFECT_CHANGED
        | NotificationFlag.LOGO_RGB_CHANGED
        | NotificationFlag.MAIN_RGB_CHANGED
    )

    return DeviceNotification(
        flags=flags,
        events=tuple(events),
        unknown_flags=flags & ~known_mask,
    )
