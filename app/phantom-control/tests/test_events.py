import pytest

from phantom_control.protocol.events import (
    DeviceEvent,
    DeviceEventType,
    NotificationFlag,
    parse_device_notification,
)


def make_report(flags: int) -> bytes:
    report = bytearray(17)
    report[0] = 0x09
    report[1] = 0x0A
    report[6] = flags
    report[7] = 3
    report[8] = 0xF2
    report[10] = 0x44
    return bytes(report)


def test_parse_dpi_notification():
    notification = parse_device_notification(
        make_report(int(NotificationFlag.DPI_LEVEL))
    )

    assert notification.flags == 0x01
    assert notification.events[0].event_type is DeviceEventType.DPI_LEVEL
    assert notification.events[0].value == 3
    assert notification.unknown_flags == 0


def test_parse_polling_rate_notification_masks_low_nibble():
    notification = parse_device_notification(
        make_report(int(NotificationFlag.POLLING_RATE))
    )

    assert notification.events == (
        DeviceEvent(DeviceEventType.POLLING_RATE, 0x02),
    )


def test_parse_combined_notification_events_in_driver_order():
    flags = (
        NotificationFlag.DPI_LEVEL
        | NotificationFlag.POLLING_RATE
        | NotificationFlag.RESET
        | NotificationFlag.MAIN_RGB_CHANGED
        | NotificationFlag.LOGO_RGB_CHANGED
        | NotificationFlag.DPI_EFFECT_CHANGED
    )

    notification = parse_device_notification(make_report(int(flags)))

    assert [event.event_type for event in notification.events] == [
        DeviceEventType.DPI_LEVEL,
        DeviceEventType.POLLING_RATE,
        DeviceEventType.RESET,
        DeviceEventType.MAIN_RGB_CHANGED,
        DeviceEventType.LOGO_RGB_CHANGED,
        DeviceEventType.DPI_EFFECT_CHANGED,
    ]
    assert [event.value for event in notification.events] == [
        3, 0x02, 0x44, None, None, None,
    ]


def test_preserve_unknown_notification_flags():
    notification = parse_device_notification(make_report(0x10))

    assert notification.events == ()
    assert notification.unknown_flags == 0x10


@pytest.mark.parametrize(
    ("report", "message"),
    [
        (b"\x09\x0A", "length"),
        (bytes([0x02]) + bytes(16), "Report ID"),
        (bytes([0x09, 0x01]) + bytes(15), "internal notification type"),
    ],
)
def test_reject_invalid_notifications(report, message):
    with pytest.raises(ValueError, match=message):
        parse_device_notification(report)
