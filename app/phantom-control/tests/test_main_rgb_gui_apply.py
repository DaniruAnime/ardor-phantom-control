from __future__ import annotations

from contextlib import nullcontext
from types import SimpleNamespace

import pytest

from phantom_control.protocol import live_main_rgb
from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.profiles import MainRgbMode, MainRgbProfile


CURRENT = MainRgbProfile.from_bytes(bytes.fromhex("00 FF 00 FF 03 FC 58 00"))


def _device(*, interface=1, accessible=True):
    return SimpleNamespace(
        path="/dev/hidraw4",
        vendor_id=0x25A7,
        product_id=0xFA7B,
        interface_number=interface,
        accessible=accessible,
        name="ARDOR GAMING Phantom PRO",
    )


def _result(*, verified=True, attempts=1, state="verified"):
    return SimpleNamespace(
        verified=verified,
        state=SimpleNamespace(value=state),
        coordinator=SimpleNamespace(
            feature_set_attempts=attempts,
            ack_outcome=SimpleNamespace(value="acknowledged" if attempts else "not-attempted"),
            readback_assessment=None,
            error=None if verified else "read-back mismatch",
        ),
        feature_set_result=17 if attempts else None,
        feature_set_error=None,
        ack_error=None,
        preflight_error=None,
    )


class _FakeTransport:
    instances = []

    def __init__(self, device):
        self.device = device
        self.info = SimpleNamespace(
            vendor_id=device.vendor_id,
            product_id=device.product_id,
        )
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


def _draft():
    return LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_3),
        main_color_hex="#8839EF",
        main_brightness_index=8,
        main_speed_index=10,
        source="gui-test",
    )


def _run(
    monkeypatch,
    *,
    draft=None,
    current=CURRENT,
    devices=None,
    stale=None,
    result=None,
):
    service_calls = []
    _FakeTransport.instances = []
    _FakeReader.instances = []
    monkeypatch.setattr(
        live_main_rgb,
        "find_phantom",
        lambda: list(devices if devices is not None else (_device(),)),
    )
    monkeypatch.setattr(live_main_rgb, "HidrawTransport", _FakeTransport)
    monkeypatch.setattr(live_main_rgb, "EepromReader", _FakeReader)
    monkeypatch.setattr(
        live_main_rgb,
        "main_rgb_transaction_lock",
        lambda: nullcontext(),
    )
    monkeypatch.setattr(
        live_main_rgb,
        "read_correlated_input_report",
        lambda *args, **kwargs: stale,
    )
    monkeypatch.setattr(
        live_main_rgb.MainRgbProfile,
        "from_eeprom_responses",
        classmethod(lambda cls, responses: current),
    )

    def service_factory(transport, **kwargs):
        def execute(plan):
            service_calls.append((transport, plan, kwargs))
            return result or _result()

        return SimpleNamespace(execute=execute)

    monkeypatch.setattr(live_main_rgb, "MainRgbTransactionService", service_factory)
    progress = []
    outcome = live_main_rgb.apply_main_rgb_draft(
        draft or _draft(),
        progress=progress.append,
    )
    return outcome, service_calls, progress


def test_live_apply_reads_current_profile_and_runs_one_transaction(monkeypatch):
    outcome, calls, progress = _run(monkeypatch)

    assert outcome.verified is True
    assert outcome.already_current is False
    assert outcome.feature_set_attempts == 1
    assert len(calls) == 1
    transport, plan, kwargs = calls[0]
    assert transport.device.path == "/dev/hidraw4"
    assert kwargs == {"ack_timeout": 1.0, "readback_timeout": 1.0}
    assert plan.current_profile.raw == CURRENT.raw
    assert plan.write_request.data == bytes.fromhex("00 88 39 EF 03 FC A6")
    assert _FakeReader.instances[0].requests == [(0x009C, 10), (0x00A6, 2)]
    assert any("read-back" in line for line in progress)
    assert all(instance.entered and instance.closed for instance in _FakeTransport.instances)


def test_live_apply_skips_feature_set_when_profile_already_matches(monkeypatch):
    current = MainRgbProfile.from_bytes(bytes.fromhex("00 88 39 EF 03 FC A6 00"))
    outcome, calls, progress = _run(monkeypatch, current=current)

    assert outcome.already_current is True
    assert outcome.verified is True
    assert outcome.feature_set_attempts == 0
    assert calls == []
    assert _FakeReader.instances[0].requests == [(0x009C, 10), (0x00A6, 2)]
    assert any("уже совпадает" in line for line in progress)


def test_live_apply_refuses_stale_eeprom_read_before_snapshot(monkeypatch):
    stale = bytes.fromhex("09 08") + bytes(15)
    with pytest.raises(live_main_rgb.MainRgbLiveApplyError, match="отложенный EEPROM Read"):
        _run(monkeypatch, stale=stale)
    assert _FakeReader.instances == []


def test_live_apply_requires_single_accessible_if01(monkeypatch):
    with pytest.raises(live_main_rgb.MainRgbLiveApplyError, match="не найден"):
        _run(monkeypatch, devices=())
    with pytest.raises(live_main_rgb.MainRgbLiveApplyError, match="несколько"):
        _run(monkeypatch, devices=(_device(), _device()))
    with pytest.raises(PermissionError, match="Нет RW-доступа"):
        _run(monkeypatch, devices=(_device(accessible=False),))
    assert _FakeTransport.instances == []


def test_live_apply_reports_unverified_transaction(monkeypatch):
    fake = _result(verified=False, attempts=1, state="indeterminate")
    outcome, _calls, _progress = _run(monkeypatch, result=fake)
    assert outcome.verified is False
    assert outcome.result is fake


def test_worker_emits_failure_instead_of_raising(monkeypatch):
    os = pytest.importorskip("os")
    os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
    pytest.importorskip("PySide6")
    from phantom_control.ui import device_apply

    monkeypatch.setattr(
        device_apply,
        "apply_main_rgb_draft",
        lambda *args, **kwargs: (_ for _ in ()).throw(RuntimeError("boom")),
    )
    worker = device_apply.MainRgbApplyWorker(_draft())
    failures = []
    worker.failed.connect(failures.append)
    worker.run()
    assert failures == ["RuntimeError: boom"]
