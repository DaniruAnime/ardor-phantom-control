from __future__ import annotations

import sys
from types import SimpleNamespace

import pytest

from phantom_control import cli


_CAPTURE_RAW = bytes.fromhex("00 FF 00 FF 03 FC 58 00")


def _profile(*, product_id: int = 0xFA7B):
    return SimpleNamespace(
        identity=SimpleNamespace(
            vendor_id=0x25A7,
            product_id=product_id,
            model="ARDOR GAMING Phantom PRO",
        ),
        raw_regions={"main_rgb": _CAPTURE_RAW},
        source="test-read-only-capture",
    )


def _device(*, product_id: int = 0xFA7B, interface_number: int = 1, accessible: bool = True):
    return SimpleNamespace(
        path="/dev/hidraw4",
        vendor_id=0x25A7,
        product_id=product_id,
        interface_number=interface_number,
        accessible=accessible,
        name="ARDOR GAMING Phantom PRO",
    )


def _result(
    *,
    state: str = "verified",
    attempts: int = 1,
    expected: bytes = bytes.fromhex("00 88 39 EF 03 FC A6 00"),
    actual: bytes | None = None,
):
    if actual is None:
        actual = expected
    assessment = None
    if state in ("verified", "failed") and attempts:
        assessment = SimpleNamespace(
            actual_profile=actual,
            checksum_valid=True,
            reserved_byte_preserved=(actual[7] == expected[7]),
        )
    coordinator = SimpleNamespace(
        feature_set_attempts=attempts,
        ack_outcome=SimpleNamespace(value="acknowledged" if attempts else "not-attempted"),
        readback_assessment=assessment,
        error="read-back mismatch" if state == "failed" else "unknown final state" if state == "indeterminate" else None,
    )
    return SimpleNamespace(
        state=SimpleNamespace(value=state),
        verified=(state == "verified"),
        coordinator=coordinator,
        feature_set_result=17 if attempts else None,
        feature_set_error=None,
        ack_error=None,
        preflight_error="capture changed" if attempts == 0 else None,
        preflight_profile=SimpleNamespace(raw=_CAPTURE_RAW),
    )


class _FakeTransport:
    instances = []

    def __init__(self, device):
        self.device = device
        self.entered = False
        self.closed = False
        self.info = SimpleNamespace(vendor_id=device.vendor_id, product_id=device.product_id)
        self.__class__.instances.append(self)

    def __enter__(self):
        self.entered = True
        return self

    def __exit__(self, exc_type, exc, tb):
        self.closed = True
        return False


def _run(
    monkeypatch,
    *,
    profile=None,
    devices=(),
    result=None,
    confirm=True,
    extra_args=(),
):
    profile = profile or _profile()
    service_calls = []

    monkeypatch.setattr(
        cli.DeviceProfile,
        "load_json",
        staticmethod(lambda _path: profile),
    )
    monkeypatch.setattr(cli, "find_phantom", lambda: list(devices))
    _FakeTransport.instances = []
    monkeypatch.setattr(cli, "HidrawTransport", _FakeTransport)

    def service_factory(transport, **kwargs):
        service_calls.append((transport, kwargs))
        return SimpleNamespace(execute=lambda plan: result or _result())

    monkeypatch.setattr(cli, "MainRgbTransactionService", service_factory)
    argv = [
        "phantomctl", "main-rgb-apply",
        "--capture", "capture.json",
        "--mode", "streaming",
        *extra_args,
    ]
    if confirm:
        argv.append("--confirm-write")
    monkeypatch.setattr(sys, "argv", argv)
    return cli.main(), service_calls


def test_apply_requires_explicit_confirmation_before_device_discovery(monkeypatch, capsys):
    monkeypatch.setattr(
        cli,
        "find_phantom",
        lambda: pytest.fail("device discovery must not run without --confirm-write"),
    )
    monkeypatch.setattr(
        cli,
        "HidrawTransport",
        lambda *_args, **_kwargs: pytest.fail("HID must not open without --confirm-write"),
    )
    monkeypatch.setattr(
        cli.DeviceProfile,
        "load_json",
        staticmethod(lambda _path: pytest.fail("capture should not be loaded before confirmation")),
    )
    monkeypatch.setattr(
        sys,
        "argv",
        ["phantomctl", "main-rgb-apply", "--capture", "capture.json", "--mode", "streaming"],
    )

    assert cli.main() == 2
    assert "--confirm-write" in capsys.readouterr().out


def test_apply_uses_only_unique_if01_and_transaction_service(monkeypatch, capsys):
    if00 = _device(interface_number=0)
    if01 = _device(interface_number=1)
    code, calls = _run(
        monkeypatch,
        devices=(if00, if01),
        extra_args=("--color", "#8839EF"),
    )

    output = capsys.readouterr().out
    assert code == 0
    assert len(calls) == 1
    transport, kwargs = calls[0]
    assert transport.device is if01
    assert kwargs == {"ack_timeout": 1.0, "readback_timeout": 1.0}
    assert "feature_set_sender" not in kwargs
    assert _FakeTransport.instances[0].entered
    assert _FakeTransport.instances[0].closed
    assert "State: verified" in output
    assert "Feature SET attempts: 1" in output


def test_apply_refuses_multiple_if01_devices_before_opening_hid(monkeypatch, capsys):
    code, calls = _run(
        monkeypatch,
        devices=(_device(), _device(product_id=0xFA7C)),
    )
    assert code == 1
    assert calls == []
    assert _FakeTransport.instances == []
    assert "несколько интерфейсов" in capsys.readouterr().out


def test_apply_refuses_inaccessible_if01_before_opening_hid(monkeypatch, capsys):
    code, calls = _run(monkeypatch, devices=(_device(accessible=False),))
    assert code == 1
    assert calls == []
    assert _FakeTransport.instances == []
    assert "Нет RW-доступа" in capsys.readouterr().out


def test_apply_refuses_capture_device_pid_mismatch(monkeypatch, capsys):
    code, calls = _run(
        monkeypatch,
        profile=_profile(product_id=0xFA7B),
        devices=(_device(product_id=0xFA7C),),
    )
    assert code == 1
    assert calls == []
    assert _FakeTransport.instances == []
    assert "не совпадает с capture" in capsys.readouterr().out


def test_apply_reports_preflight_rejection_without_attempting_write(monkeypatch, capsys):
    result = _result(state="failed", attempts=0)
    code, calls = _run(monkeypatch, devices=(_device(),), result=result)
    output = capsys.readouterr().out

    assert code == 2
    assert len(calls) == 1
    assert "Feature SET attempts: 0" in output
    assert "Feature SET не выполнялся" in output


def test_apply_reports_indeterminate_and_warns_against_retry(monkeypatch, capsys):
    result = _result(state="indeterminate", attempts=1)
    code, _calls = _run(monkeypatch, devices=(_device(),), result=result)
    output = capsys.readouterr().out

    assert code == 3
    assert "State: indeterminate" in output
    assert "НЕ повторяй запись" in output


def test_apply_validates_timeouts_before_device_discovery(monkeypatch, capsys):
    monkeypatch.setattr(
        cli,
        "find_phantom",
        lambda: pytest.fail("device discovery must not run for invalid timeout"),
    )
    monkeypatch.setattr(
        sys,
        "argv",
        [
            "phantomctl", "main-rgb-apply", "--capture", "capture.json",
            "--mode", "streaming", "--confirm-write", "--ack-timeout", "nan",
        ],
    )

    assert cli.main() == 2
    assert "конечными положительными" in capsys.readouterr().out
