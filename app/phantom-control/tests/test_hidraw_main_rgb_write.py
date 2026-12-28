from __future__ import annotations

from types import SimpleNamespace

import pytest

from phantom_control.protocol.eeprom import EepromWriteRequest
from phantom_control.protocol.profiles import (
    MAIN_RGB_BRIGHTNESS_CODES_STANDARD,
    MainRgbMode,
    MainRgbProfile,
    calculate_eeprom_checksum,
)
from phantom_control.transport.hidraw import HidrawTransport, hidio_csfeature_request


def _transport() -> HidrawTransport:
    device = SimpleNamespace(
        path="/dev/hidraw4",
        vendor_id=0x25A7,
        product_id=0xFA7B,
        interface_number=1,
    )
    transport = HidrawTransport(device)
    # Unit tests supply a fake descriptor; no real device is opened.
    transport._fd = 123
    return transport


def _main_rgb_data(
    mode: MainRgbMode = MainRgbMode.MODE_3,
    *,
    rgb: tuple[int, int, int] = (0xFF, 0x00, 0xFF),
    brightness_code: int = 0x03,
    speed_code: int = 0xFC,
) -> bytes:
    body = bytearray((int(mode), *rgb, brightness_code, speed_code))
    body.append(calculate_eeprom_checksum(bytes(body)))
    return bytes(body)


def test_send_main_rgb_write_uses_one_exact_feature_set_ioctl(monkeypatch):
    transport = _transport()
    request = EepromWriteRequest(0x00A0, bytes.fromhex("00 FF 00 FF 03 FC 58"))
    calls = []

    def fake_ioctl(fd, ioctl_request, payload, mutate_flag):
        calls.append((fd, ioctl_request, bytes(payload), mutate_flag))
        return 17

    monkeypatch.setattr("phantom_control.transport.hidraw.fcntl.ioctl", fake_ioctl)

    result = transport._send_main_rgb_write_request(request)

    assert result == 17
    assert calls == [(
        123,
        hidio_csfeature_request(17),
        bytes.fromhex("08 07 00 00 A0 07 00 FF 00 FF 03 FC 58 00 00 00 4A"),
        True,
    )]


def test_send_main_rgb_write_rejects_noncanonical_address_or_length(monkeypatch):
    transport = _transport()
    calls = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        lambda *args: calls.append(args),
    )

    valid_data = bytes.fromhex("00 FF 00 FF 03 FC 58")
    with pytest.raises(PermissionError, match="0x00A0"):
        transport._send_main_rgb_write_request(EepromWriteRequest(0x00A1, valid_data))
    with pytest.raises(PermissionError, match="seven-byte"):
        transport._send_main_rgb_write_request(EepromWriteRequest(0x00A0, valid_data[:6]))
    with pytest.raises(PermissionError, match="seven-byte"):
        transport._send_main_rgb_write_request(EepromWriteRequest(0x00A0, valid_data + b"\x00"))

    assert calls == []


def test_send_main_rgb_write_rejects_invalid_checksum_before_ioctl(monkeypatch):
    transport = _transport()
    calls = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        lambda *args: calls.append(args),
    )
    invalid = bytearray.fromhex("00 FF 00 FF 03 FC 58")
    invalid[6] ^= 0x01

    with pytest.raises(ValueError, match="checksum"):
        transport._send_main_rgb_write_request(EepromWriteRequest(0x00A0, bytes(invalid)))
    assert calls == []


def test_send_main_rgb_write_rejects_unknown_mode_before_ioctl(monkeypatch):
    transport = _transport()
    calls = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        lambda *args: calls.append(args),
    )
    data = _main_rgb_data(mode=MainRgbMode.MODE_3)
    invalid = bytearray(data)
    invalid[0] = 0x09
    invalid[6] = calculate_eeprom_checksum(bytes(invalid[:6]))

    with pytest.raises(ValueError, match="Unsupported Main RGB mode"):
        transport._send_main_rgb_write_request(EepromWriteRequest(0x00A0, bytes(invalid)))
    assert calls == []


@pytest.mark.parametrize(
    "brightness_code,speed_code,match",
    [
        (0x00, 0xFC, "brightness byte"),
        (0x03, 0x00, "speed byte"),
    ],
)
def test_send_main_rgb_write_rejects_unknown_selectors(
    monkeypatch, brightness_code, speed_code, match
):
    transport = _transport()
    calls = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        lambda *args: calls.append(args),
    )
    data = _main_rgb_data(
        brightness_code=brightness_code,
        speed_code=speed_code,
    )

    with pytest.raises(ValueError, match=match):
        transport._send_main_rgb_write_request(EepromWriteRequest(0x00A0, data))
    assert calls == []


def test_send_main_rgb_steady_requires_fixed_brightness_code(monkeypatch):
    transport = _transport()
    calls = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        lambda *args: calls.append(args),
    )
    data = _main_rgb_data(
        mode=MainRgbMode.MODE_1,
        brightness_code=MAIN_RGB_BRIGHTNESS_CODES_STANDARD[1],
        speed_code=0x2D,
    )

    with pytest.raises(ValueError, match="fixed first brightness"):
        transport._send_main_rgb_write_request(EepromWriteRequest(0x00A0, data))
    assert calls == []


def test_send_main_rgb_off_requires_current_profile_and_preserves_fields(monkeypatch):
    transport = _transport()
    current = MainRgbProfile.from_bytes(bytes.fromhex("00 FF 00 FF 03 FC 58 00"))
    off_data = _main_rgb_data(
        mode=MainRgbMode.OFF,
        rgb=current.rgb,
        brightness_code=current.brightness_code,
        speed_code=current.speed_code,
    )
    request = EepromWriteRequest(0x00A0, off_data)
    calls = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        lambda fd, ioctl_request, payload, mutate: calls.append(bytes(payload)) or 0,
    )

    with pytest.raises(ValueError, match="require the validated current profile"):
        transport._send_main_rgb_write_request(request)

    transport._send_main_rgb_write_request(request, current_profile=current)
    assert len(calls) == 1
    assert calls[0][6:12] == off_data[:6]


def test_send_main_rgb_off_rejects_changed_existing_fields(monkeypatch):
    transport = _transport()
    current = MainRgbProfile.from_bytes(bytes.fromhex("00 FF 00 FF 03 FC 58 00"))
    altered = _main_rgb_data(
        mode=MainRgbMode.OFF,
        rgb=(0x11, 0x22, 0x33),
        brightness_code=current.brightness_code,
        speed_code=current.speed_code,
    )
    calls = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        lambda *args: calls.append(args),
    )

    with pytest.raises(ValueError, match="must preserve current RGB"):
        transport._send_main_rgb_write_request(
            EepromWriteRequest(0x00A0, altered),
            current_profile=current,
        )
    assert calls == []


def test_send_main_rgb_write_does_not_retry_ioctl_failure(monkeypatch):
    transport = _transport()
    request = EepromWriteRequest(0x00A0, bytes.fromhex("00 FF 00 FF 03 FC 58"))
    calls = []

    def failing_ioctl(*args):
        calls.append(args)
        raise OSError("simulated Feature SET failure")

    monkeypatch.setattr("phantom_control.transport.hidraw.fcntl.ioctl", failing_ioctl)

    with pytest.raises(OSError, match="simulated Feature SET failure"):
        transport._send_main_rgb_write_request(request)
    assert len(calls) == 1


def test_send_main_rgb_write_rejects_raw_bytes(monkeypatch):
    transport = _transport()
    calls = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        lambda *args: calls.append(args),
    )

    with pytest.raises(TypeError, match="EepromWriteRequest"):
        transport._send_main_rgb_write_request(bytes.fromhex("00 FF 00 FF 03 FC 58"))
    assert calls == []



def test_main_rgb_writer_is_not_exposed_as_public_transport_api():
    transport = _transport()

    assert not hasattr(transport, "send_main_rgb_write_request")
    assert callable(transport._send_main_rgb_write_request)
