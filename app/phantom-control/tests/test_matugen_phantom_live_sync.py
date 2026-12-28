from __future__ import annotations

import sys
from contextlib import nullcontext
from types import SimpleNamespace

import pytest

from phantom_control import cli
from phantom_control.protocol.profiles import MainRgbMode, MainRgbProfile, calculate_eeprom_checksum


CURRENT = MainRgbProfile.from_bytes(bytes.fromhex("00 FF 00 FF 03 FC 58 00"))


def _profile_bytes(*, mode=MainRgbMode.MODE_3, rgb=(0xFF, 0x00, 0xFF), brightness=0x03, speed=0xFC, reserved=0):
    data = bytearray((int(mode), *rgb, brightness, speed))
    data.append(calculate_eeprom_checksum(bytes(data)))
    data.append(reserved)
    return bytes(data)


class _FakeTransport:
    instances = []

    def __init__(self, device):
        self.device = device
        self.info = SimpleNamespace(vendor_id=device.vendor_id, product_id=device.product_id)
        self.entered = False
        self.closed = False
        self.__class__.instances.append(self)

    def __enter__(self):
        self.entered = True
        return self

    def __exit__(self, exc_type, exc, tb):
        self.closed = True
        return False

    def protocol_session(self):
        return nullcontext(self)


class _FakeReader:
    instances = []

    def __init__(self, transport, **kwargs):
        self.transport = transport
        self.kwargs = kwargs
        self.requests = []
        self.notifications = []
        self.__class__.instances.append(self)

    def read_chunk(self, request):
        self.requests.append((request.address, request.length))
        return object()


def _device(*, interface=1, accessible=True):
    return SimpleNamespace(
        path="/dev/hidraw4",
        vendor_id=0x25A7,
        product_id=0xFA7B,
        interface_number=interface,
        accessible=accessible,
        name="ARDOR GAMING Phantom PRO",
    )


def _result():
    return SimpleNamespace(
        verified=True,
        state=SimpleNamespace(value="verified"),
        coordinator=SimpleNamespace(
            feature_set_attempts=1,
            ack_outcome=SimpleNamespace(value="acknowledged"),
            readback_assessment=None,
            error=None,
        ),
        feature_set_result=17,
        feature_set_error=None,
        ack_error=None,
        preflight_error=None,
    )


def _run(monkeypatch, *, current=CURRENT, color="#8839EF", devices=None, stale=None, confirm=True):
    service_calls = []
    _FakeTransport.instances = []
    _FakeReader.instances = []

    monkeypatch.setattr(cli, "find_phantom", lambda: list(devices if devices is not None else (_device(),)))
    monkeypatch.setattr(cli, "HidrawTransport", _FakeTransport)
    monkeypatch.setattr(cli, "EepromReader", _FakeReader)
    monkeypatch.setattr(cli, "_matugen_main_rgb_lock", lambda: nullcontext())
    monkeypatch.setattr(cli, "read_correlated_input_report", lambda *a, **k: stale)
    monkeypatch.setattr(
        cli.MainRgbProfile,
        "from_eeprom_responses",
        classmethod(lambda cls, responses: current),
    )

    def service_factory(transport, **kwargs):
        def execute(plan):
            service_calls.append((transport, plan, kwargs))
            return _result()
        return SimpleNamespace(execute=execute)

    monkeypatch.setattr(cli, "MainRgbTransactionService", service_factory)
    argv = ["phantomctl", "main-rgb-set-color", "--color", color]
    if confirm:
        argv.append("--confirm-write")
    monkeypatch.setattr(sys, "argv", argv)
    return cli.main(), service_calls


def test_matugen_color_change_uses_live_profile_and_transaction_service(monkeypatch, capsys):
    code, calls = _run(monkeypatch)
    output = capsys.readouterr().out

    assert code == 0
    assert len(calls) == 1
    _transport, plan, kwargs = calls[0]
    assert kwargs == {"ack_timeout": 1.0, "readback_timeout": 1.0}
    assert plan.current_profile.raw == CURRENT.raw
    assert plan.write_request.data == bytes.fromhex("00 88 39 EF 03 FC A6")
    assert plan.expected_profile == bytes.fromhex("00 88 39 EF 03 FC A6 00")
    assert _FakeReader.instances[0].requests == [(0x009C, 10), (0x00A6, 2)]
    assert "Feature SET attempts: 1" in output


def test_matugen_skips_when_live_rgb_already_matches(monkeypatch, capsys):
    current = MainRgbProfile.from_bytes(bytes.fromhex("00 88 39 EF 03 FC A6 00"))
    code, calls = _run(monkeypatch, current=current, color="#8839EF")
    output = capsys.readouterr().out

    assert code == 0
    assert calls == []
    assert "Цвет уже установлен" in output
    assert _FakeReader.instances[0].requests == [(0x009C, 10), (0x00A6, 2)]


def test_matugen_does_not_wake_off_lighting(monkeypatch, capsys):
    off = MainRgbProfile.from_bytes(_profile_bytes(mode=MainRgbMode.OFF))
    code, calls = _run(monkeypatch, current=off, color="#8839EF")
    output = capsys.readouterr().out

    assert code == 0
    assert calls == []
    assert "OFF" in output
    assert "запись пропущена" in output


def test_matugen_preserves_current_mode_and_selectors(monkeypatch, capsys):
    breathing = MainRgbProfile.from_bytes(bytes.fromhex("01 FF 00 FF 6E FF E9 00"))
    code, calls = _run(monkeypatch, current=breathing, color="#8839EF")
    capsys.readouterr()

    assert code == 0
    assert len(calls) == 1
    plan = calls[0][1]
    assert plan.write_request.data[0] == int(MainRgbMode.MODE_2)
    assert plan.write_request.data[4:6] == bytes.fromhex("6E FF")
    assert plan.write_request.data[1:4] == bytes.fromhex("88 39 EF")


def test_matugen_refuses_stale_eeprom_read_before_live_snapshot(monkeypatch, capsys):
    stale_report = bytes.fromhex("09 08") + bytes(15)
    code, calls = _run(monkeypatch, stale=stale_report)
    output = capsys.readouterr().out

    assert code == 2
    assert calls == []
    assert _FakeReader.instances == []
    assert "отложенный EEPROM Read" in output


def test_matugen_refuses_unknown_mode_or_undecodable_selectors(monkeypatch, capsys):
    unknown_body = bytes((0x09, 0xFF, 0x00, 0xFF, 0x03, 0xFC))
    unknown_mode = MainRgbProfile.from_bytes(
        unknown_body + bytes((calculate_eeprom_checksum(unknown_body), 0x00))
    )
    code, calls = _run(monkeypatch, current=unknown_mode)
    output = capsys.readouterr().out
    assert code == 1
    assert calls == []
    assert "Неизвестный Main RGB mode" in output

    invalid_speed = MainRgbProfile.from_bytes(_profile_bytes(speed=0x00))
    code, calls = _run(monkeypatch, current=invalid_speed)
    output = capsys.readouterr().out
    assert code == 1
    assert calls == []
    assert "селекторы" in output


def test_matugen_command_requires_confirmation_before_device_discovery(monkeypatch, capsys):
    monkeypatch.setattr(
        cli,
        "find_phantom",
        lambda: pytest.fail("device discovery must not run without --confirm-write"),
    )
    monkeypatch.setattr(
        sys,
        "argv",
        ["phantomctl", "main-rgb-set-color", "--color", "#8839EF"],
    )
    assert cli.main() == 2
    assert "--confirm-write" in capsys.readouterr().out


def test_matugen_refuses_multiple_or_inaccessible_if01(monkeypatch, capsys):
    code, calls = _run(monkeypatch, devices=(_device(), _device()))
    assert code == 1
    assert calls == []
    assert "несколько" in capsys.readouterr().out

    code, calls = _run(monkeypatch, devices=(_device(accessible=False),))
    assert code == 1
    assert calls == []
    assert "Нет RW-доступа" in capsys.readouterr().out
