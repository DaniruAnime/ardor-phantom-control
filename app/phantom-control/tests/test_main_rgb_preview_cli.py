from __future__ import annotations

import sys
from types import SimpleNamespace

import pytest

from phantom_control import cli
from phantom_control.protocol.profiles import calculate_eeprom_checksum


CAPTURE_BYTES = bytes.fromhex("00 FF 00 FF 03 FC 58 00")


def _profile(raw: bytes = CAPTURE_BYTES, *, vendor_id: int = 0x25A7, product_id: int = 0xFA7B):
    return SimpleNamespace(
        identity=SimpleNamespace(
            model="ARDOR GAMING Phantom PRO",
            vendor_id=vendor_id,
            product_id=product_id,
        ),
        source="live-eeprom-capture",
        raw_regions={"main_rgb": raw},
    )


def _run_preview(monkeypatch, profile, *arguments):
    monkeypatch.setattr(cli.DeviceProfile, "load_json", staticmethod(lambda _path: profile))
    monkeypatch.setattr(
        cli,
        "find_phantom",
        lambda: pytest.fail("offline Main RGB preview must not enumerate HID devices"),
    )
    monkeypatch.setattr(
        cli,
        "HidrawTransport",
        lambda *_args, **_kwargs: pytest.fail("offline Main RGB preview must not open HID"),
    )
    monkeypatch.setattr(
        sys,
        "argv",
        ["phantomctl", "main-rgb-preview", "--capture", "capture.json", *arguments],
    )
    return cli.main()


def test_main_rgb_preview_is_offline_and_prints_exact_seven_and_eight_bytes(monkeypatch, capsys):
    result = _run_preview(
        monkeypatch,
        _profile(),
        "--mode", "streaming",
        "--color", "#8839EF",
    )

    output = capsys.readouterr().out
    expected = bytearray((0x00, 0x88, 0x39, 0xEF, 0x03, 0xFC))
    expected.append(calculate_eeprom_checksum(bytes(expected)))
    expected_eight = bytes(expected) + b"\x00"

    assert result == 0
    assert "00 88 39 EF 03 FC" in output
    assert expected.hex(" ").upper() in output
    assert expected_eight.hex(" ").upper() in output
    assert "0x00A7 сохранён без записи: 0x00" in output
    assert "Feature Report preview (17 байт, НЕ отправлен)" in output
    assert "ioctl и Feature SET не вызывались" in output
    assert "EEPROM не изменялась" in output


def test_main_rgb_preview_inherits_unspecified_values(monkeypatch, capsys):
    result = _run_preview(monkeypatch, _profile(), "--mode", "streaming")
    output = capsys.readouterr().out

    assert result == 0
    # The source capture is already Streaming, #FF00FF, brightness UI 8, speed UI 10.
    assert "00 FF 00 FF 03 FC 58" in output


def test_main_rgb_preview_off_changes_only_mode_and_checksum(monkeypatch, capsys):
    result = _run_preview(monkeypatch, _profile(), "--mode", "off")
    output = capsys.readouterr().out

    expected = bytearray.fromhex("04 FF 00 FF 03 FC")
    expected.append(calculate_eeprom_checksum(bytes(expected)))
    assert result == 0
    assert expected.hex(" ").upper() in output
    assert "0x00A7 сохранён без записи: 0x00" in output


def test_main_rgb_preview_rejects_off_with_color_without_hid(monkeypatch, capsys):
    result = _run_preview(
        monkeypatch,
        _profile(),
        "--mode", "off",
        "--color", "#8839EF",
    )
    output = capsys.readouterr().out

    assert result == 1
    assert "OFF preview changes only mode/checksum" in output
    assert "HID не открывался" in output


def test_main_rgb_preview_rejects_non_phantom_capture(monkeypatch, capsys):
    result = _run_preview(
        monkeypatch,
        _profile(vendor_id=0x1234),
        "--mode", "streaming",
    )
    output = capsys.readouterr().out

    assert result == 1
    assert "not a supported Phantom PRO" in output
    assert "HID не открывался" in output


def test_main_rgb_preview_rejects_capture_without_main_rgb(monkeypatch, capsys):
    profile = _profile()
    profile.raw_regions = {}
    result = _run_preview(monkeypatch, profile, "--mode", "streaming")
    output = capsys.readouterr().out

    assert result == 1
    assert "does not contain the main_rgb" in output


def test_main_rgb_preview_rejects_invalid_color_without_hid(monkeypatch, capsys):
    result = _run_preview(
        monkeypatch,
        _profile(),
        "--mode", "streaming",
        "--color", "not-a-color",
    )
    output = capsys.readouterr().out

    assert result == 1
    assert "#RRGGBB" in output
    assert "HID не открывался" in output
