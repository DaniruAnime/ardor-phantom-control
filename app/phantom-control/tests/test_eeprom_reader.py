from pathlib import Path

import pytest

from phantom_control.device import HidrawDevice
from phantom_control.protocol.eeprom import EepromReadRequest
from phantom_control.protocol.eeprom_reader import (
    EepromCaptureError,
    EepromReadStatusError,
    EepromReadTimeout,
    EepromReader,
    capture_device_profile,
)
from phantom_control.protocol.reports import calculate_checksum
from phantom_control.transport.hidraw import HidrawInfo


def make_report(request: EepromReadRequest, data: bytes, *, status: int = 0) -> bytes:
    if len(data) != request.length:
        raise ValueError("test data length must match request")
    body = bytearray(14)
    body[0] = status
    body[1:3] = request.address.to_bytes(2, "big")
    body[3] = request.length
    body[4:4 + len(data)] = data
    report = bytearray((0x09, 0x08))
    report.extend(body)
    report.append(calculate_checksum(bytes(report)))
    assert len(report) == 17
    return bytes(report)


def make_notification() -> bytes:
    report = bytearray(17)
    report[0] = 0x09
    report[1] = 0x0A
    report[6] = 0x01
    report[7] = 3
    return bytes(report)


class FakeTransport:
    def __init__(self, reports, *, product_id: int = 0xFA7B):
        self.device = HidrawDevice(
            path=Path("/dev/hidraw4"),
            vendor_id=0x25A7,
            product_id=product_id,
            interface_number=1,
            name="Compx 2.4G Dual Mode Mouse",
            sysfs_path=Path("/sys"),
            accessible=True,
        )
        self.info = HidrawInfo(bus_type=3, vendor_id=0x25A7, product_id=product_id)
        self.reports = list(reports)
        self.sent = []

    def send_eeprom_read_request(self, request):
        self.sent.append(request)
        return 0

    def read_input_report(self, timeout=1.0, max_length=64):
        if self.reports:
            return self.reports.pop(0)
        return None


def test_eeprom_reader_correlates_response_and_skips_other_input_reports():
    request = EepromReadRequest(0x00A0, 4)
    transport = FakeTransport([
        bytes.fromhex("02 00 00 00 00 00 00 00"),
        make_notification(),
        make_report(request, bytes.fromhex("02 88 39 EF")),
    ])
    notifications = []
    reader = EepromReader(
        transport,
        response_timeout=0.1,
        notification_callback=notifications.append,
    )

    response = reader.read_chunk(request)

    assert response.address == 0x00A0
    assert response.data == bytes.fromhex("02 88 39 EF")
    assert transport.sent == [request]
    assert len(notifications) == 1
    assert notifications[0].events[0].value == 3


def test_eeprom_reader_rejects_nonzero_device_status():
    request = EepromReadRequest(0x0000, 2)
    transport = FakeTransport([make_report(request, b"\x00\x00", status=2)])
    with pytest.raises(EepromReadStatusError, match="status 0x02"):
        EepromReader(transport, response_timeout=0.1).read_chunk(request)


def test_eeprom_reader_rejects_mismatched_address():
    request = EepromReadRequest(0x00A0, 2)
    wrong = EepromReadRequest(0x00A2, 2)
    transport = FakeTransport([make_report(wrong, b"\x00\x00")])
    with pytest.raises(ValueError, match="address mismatch"):
        EepromReader(transport, response_timeout=0.1).read_chunk(request)


def test_eeprom_reader_times_out_without_response():
    request = EepromReadRequest(0x00A0, 2)
    transport = FakeTransport([])
    with pytest.raises(EepromReadTimeout, match="Timeout waiting"):
        EepromReader(transport, response_timeout=0.001).read_chunk(request)


@pytest.mark.parametrize(
    "device_kwargs",
    [
        {"vendor_id": 0x1234, "product_id": 0xFA7B, "interface_number": 1},
        {"vendor_id": 0x25A7, "product_id": 0x1234, "interface_number": 1},
        {"vendor_id": 0x25A7, "product_id": 0xFA7B, "interface_number": 0},
    ],
)
def test_capture_rejects_wrong_device_or_interface(device_kwargs):
    transport = FakeTransport([])
    transport.device = HidrawDevice(
        path=Path("/dev/hidraw3"),
        name="unexpected",
        sysfs_path=Path("/sys"),
        accessible=True,
        **device_kwargs,
    )
    with pytest.raises(EepromCaptureError):
        capture_device_profile(transport, response_timeout=0.001)


def test_capture_rejects_unverified_opened_vid_pid():
    transport = FakeTransport([])
    transport.info = HidrawInfo(bus_type=3, vendor_id=0x1234, product_id=0xFA7B)
    with pytest.raises(EepromCaptureError, match="unexpected VID/PID"):
        capture_device_profile(transport)


def test_full_capture_uses_exact_read_plan_and_builds_lossless_profile():
    from phantom_control.protocol.read_plan import build_eeprom_read_plan

    plan = build_eeprom_read_plan()
    reports = [make_report(request, bytes(request.length)) for request in plan.requests]
    transport = FakeTransport(reports)
    progress = []

    result = capture_device_profile(
        transport,
        response_timeout=0.1,
        plan=plan,
        progress_callback=lambda current, total, request: progress.append(
            (current, total, request.address, request.length)
        ),
    )

    assert len(transport.sent) == len(plan.requests) == 20
    assert result.bytes_read == 172
    assert len(result.responses) == 20
    assert len(progress) == 20
    assert result.profile.identity.vendor_id == 0x25A7
    assert result.profile.identity.product_id == 0xFA7B
    assert result.profile.identity.sensor_id == 0x3395
    assert result.profile.identity.cid is None
    assert result.profile.identity.mid is None
    assert "Cfg.ini" in result.profile.source
    assert set(result.profile.available_regions) == set(plan.region_keys)


def test_capture_rejects_noncanonical_plan_before_sending_requests():
    from phantom_control.protocol.eeprom import EepromReadRequest
    from phantom_control.protocol.read_plan import EepromReadPlan

    transport = FakeTransport([])
    invalid_plan = EepromReadPlan(
        region_keys=("polling_rate",),
        requests=(EepromReadRequest(0x0200, 2),),
        max_chunk_size=2,
    )
    with pytest.raises(EepromCaptureError, match="do not exactly match"):
        capture_device_profile(transport, plan=invalid_plan)
    assert transport.sent == []


@pytest.mark.parametrize("timeout", [0, -1, float("nan"), float("inf"), -float("inf")])
def test_eeprom_reader_rejects_nonpositive_or_nonfinite_timeout(timeout):
    with pytest.raises(ValueError, match="finite positive"):
        EepromReader(FakeTransport([]), response_timeout=timeout)


def test_full_capture_accepts_secondary_pid_and_preserves_actual_identity():
    from phantom_control.protocol.read_plan import build_eeprom_read_plan

    plan = build_eeprom_read_plan()
    reports = [make_report(request, bytes(request.length)) for request in plan.requests]
    transport = FakeTransport(reports, product_id=0xFA7C)

    result = capture_device_profile(
        transport,
        response_timeout=0.1,
        plan=plan,
    )

    assert result.profile.identity.vendor_id == 0x25A7
    assert result.profile.identity.product_id == 0xFA7C
    assert len(transport.sent) == 20


def test_capture_rejects_secondary_pid_when_opened_identity_does_not_match():
    from phantom_control.protocol.read_plan import build_eeprom_read_plan

    plan = build_eeprom_read_plan()
    reports = [make_report(request, bytes(request.length)) for request in plan.requests]
    transport = FakeTransport(reports, product_id=0xFA7C)
    transport.info = HidrawInfo(bus_type=3, vendor_id=0x25A7, product_id=0xFA7B)

    with pytest.raises(EepromCaptureError, match="unexpected VID/PID"):
        capture_device_profile(transport, plan=plan)
    assert transport.sent == []
