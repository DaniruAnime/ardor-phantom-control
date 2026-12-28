from __future__ import annotations

from collections import deque
from dataclasses import replace
from pathlib import Path
from types import SimpleNamespace

import pytest

from phantom_control.device import HidrawDevice
from phantom_control.protocol.eeprom import (
    EepromReadRequest,
    EepromWriteRequest,
    parse_eeprom_read_response,
)
from phantom_control.protocol.lighting_draft import (
    LightingSettingsDraft,
    build_main_rgb_read_modify_write_plan,
)
from phantom_control.protocol.profiles import MainRgbProfile, calculate_eeprom_checksum
from phantom_control.protocol.reports import calculate_checksum
from phantom_control.protocol.transaction import MainRgbAckOutcome, MainRgbTransactionState
from phantom_control.protocol.transaction_service import (
    MainRgbTransactionPreflightError,
    MainRgbTransactionService,
)
from phantom_control.transport.hidraw import HidrawInfo


def _read_report(address: int, data: bytes, *, status: int = 0) -> bytes:
    assert 1 <= len(data) <= 10
    payload = (
        bytes((status,))
        + address.to_bytes(2, "big")
        + bytes((len(data),))
        + data
        + bytes(10 - len(data))
    )
    report = bytearray((0x09, 0x08))
    report.extend(payload)
    report.append(calculate_checksum(bytes(report)))
    return bytes(report)


def _ack_report(status: int = 0) -> bytes:
    report = bytearray((0x09, 0x07))
    report.extend(bytes((status,)) + bytes(13))
    report.append(calculate_checksum(bytes(report)))
    return bytes(report)


def _notification_report() -> bytes:
    report = bytearray(17)
    report[0] = 0x09
    report[1] = 0x0A
    report[6] = 0x01
    report[7] = 3
    return bytes(report)


def _plan():
    source = bytearray.fromhex("00 FF 00 FF 03 FC 58 00")
    source[6] = calculate_eeprom_checksum(bytes(source[:6]))
    current = MainRgbProfile.from_bytes(bytes(source))
    draft = LightingSettingsDraft(main_color_hex="#FFB3B1")
    return build_main_rgb_read_modify_write_plan(draft, current_profile=current)


class FakeTransport:
    def __init__(self, expected_profile: bytes, *, reports=(), pending=(), preflight_profile=None):
        self.device = HidrawDevice(
            path=Path("/dev/hidraw4"),
            vendor_id=0x25A7,
            product_id=0xFA7B,
            interface_number=1,
            name="Phantom PRO test double",
            sysfs_path=Path("/sys"),
            accessible=True,
        )
        self.info = HidrawInfo(bus_type=3, vendor_id=0x25A7, product_id=0xFA7B)
        self.expected_profile = expected_profile
        self.preflight_profile = bytes(
            preflight_profile
            if preflight_profile is not None
            else bytes.fromhex("00 FF 00 FF 03 FC 58 00")
        )
        self.read_request_count = 0
        self.reports = deque(reports)
        self.pending = deque(pending)
        self.read_requests: list[EepromReadRequest] = []

    def read_input_report(self, timeout=1.0, max_length=64):
        raise AssertionError("service must use correlated report dispatch")

    def send_eeprom_read_request(self, request: EepromReadRequest):
        self.read_requests.append(request)
        self.read_request_count += 1
        profile = (
            self.preflight_profile
            if self.read_request_count <= 2
            else self.expected_profile
        )
        if request.address == 0x009C:
            data = bytes.fromhex("DE AD BE EF") + profile[:6]
        elif request.address == 0x00A6:
            data = profile[6:8]
        else:
            raise AssertionError(f"unexpected read request {request}")
        self.reports.append(_read_report(request.address, data))
        return 0

    def read_input_report_for(
        self,
        report_id,
        command_id,
        timeout=1.0,
        max_length=64,
        *,
        max_unrelated_reports=256,
        consume_unmatched=None,
    ):
        unrelated = 0
        for queue in (self.pending, self.reports):
            buffered = tuple(queue)
            queue.clear()
            for index, report in enumerate(buffered):
                if len(report) >= 2 and report[0] == report_id and report[1] == command_id:
                    queue.extend(buffered[index + 1 :])
                    return report
                unrelated += 1
                consumed = consume_unmatched(report) if consume_unmatched is not None else False
                if type(consumed) is not bool:
                    raise TypeError("consume_unmatched must return bool")
                if not consumed:
                    self.pending.append(report)
                if unrelated > max_unrelated_reports:
                    self.pending.extend(buffered[index + 1 :])
                    raise RuntimeError("too many unrelated reports")
        return None


def _service(transport, sender, **kwargs):
    return MainRgbTransactionService(
        transport,
        feature_set_sender=sender,
        ack_timeout=0.01,
        readback_timeout=0.01,
        **kwargs,
    )


def test_service_success_requires_full_readback_even_after_ack():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    sends = []

    def sender(request: EepromWriteRequest):
        sends.append(request)
        transport.reports.append(_ack_report(0))
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.verified
    assert sends == [plan.write_request]
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.ACKNOWLEDGED
    assert len(result.preflight_responses) == 2
    assert result.preflight_profile.raw == plan.current_profile.raw
    assert len(result.readback_responses) == 2
    assert [item.address for item in transport.read_requests] == [
        0x009C, 0x00A6, 0x009C, 0x00A6
    ]


def test_service_ack_timeout_still_verifies_by_readback_without_retry():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    sends = []

    def sender(request):
        sends.append(request)
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.ACK_TIMEOUT
    assert result.ack_report is None
    assert len(sends) == 1


def test_service_feature_set_exception_does_not_retry_and_reads_back():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    calls = []

    def sender(request):
        calls.append(request)
        raise OSError("simulated ioctl error")

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.FEATURE_SET_FAILED
    assert "simulated ioctl error" in result.feature_set_error
    assert calls == [plan.write_request]


def test_service_rejected_ack_does_not_prevent_verified_readback():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    calls = []

    def sender(request):
        calls.append(request)
        transport.reports.append(_ack_report(status=2))
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.ACK_REJECTED
    assert calls == [plan.write_request]


def test_service_complete_mismatch_is_failed():
    plan = _plan()
    wrong = bytearray(plan.expected_profile)
    wrong[1] ^= 0x01
    transport = FakeTransport(bytes(wrong))

    def sender(request):
        transport.reports.append(_ack_report())
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.FAILED
    assert result.coordinator.readback_assessment is not None
    assert result.coordinator.readback_assessment.first_mismatch_address == 0x00A1


def test_service_unavailable_readback_is_indeterminate():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    original_send = transport.send_eeprom_read_request
    postwrite_reads = {"count": 0}

    def unavailable_postwrite_read(request):
        postwrite_reads["count"] += 1
        if postwrite_reads["count"] <= 2:
            return original_send(request)
        transport.read_requests.append(request)
        return 0

    transport.send_eeprom_read_request = unavailable_postwrite_read

    def sender(request):
        transport.reports.append(_ack_report())
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.INDETERMINATE
    assert "read-back unavailable" in result.coordinator.error.lower()


def test_service_ack_dispatch_error_is_classified_and_readback_continues():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    fail_ack_wait = {"enabled": False}
    original_reader = transport.read_input_report_for
    calls = []

    def read_input_report_for(report_id, command_id, *args, **kwargs):
        if command_id == 0x07 and fail_ack_wait["enabled"]:
            raise RuntimeError("simulated ACK dispatcher failure")
        return original_reader(report_id, command_id, *args, **kwargs)

    transport.read_input_report_for = read_input_report_for

    def sender(request):
        calls.append(request)
        fail_ack_wait["enabled"] = True
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.ACK_UNAVAILABLE
    assert "simulated ACK dispatcher failure" in result.ack_error
    assert calls == [plan.write_request]


def test_service_malformed_ack_is_classified_and_readback_continues():
    plan = _plan()
    malformed = bytearray(_ack_report())
    malformed[-1] ^= 0x01
    transport = FakeTransport(plan.expected_profile)
    calls = []

    def sender(request):
        calls.append(request)
        transport.reports.append(bytes(malformed))
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.ACK_INVALID
    assert "Invalid EEPROM Write ACK" in result.ack_error
    assert calls == [plan.write_request]


def test_service_refuses_queued_stale_ack_before_feature_set():
    plan = _plan()
    stale = _ack_report()
    transport = FakeTransport(plan.expected_profile, reports=(stale,))
    calls = []

    result = _service(transport, lambda request: calls.append(request) or 0).execute(plan)

    assert result.state is MainRgbTransactionState.FAILED
    assert result.coordinator.feature_set_attempts == 0
    assert calls == []
    assert result.preflight_report == stale
    assert result.ack_report is None
    assert result.ack_error is None


def test_service_consumes_notifications_during_readback_and_preserves_other_reports():
    plan = _plan()
    unrelated = bytes.fromhex("02 10 20 30")
    notification = _notification_report()
    transport = FakeTransport(plan.expected_profile, reports=(unrelated, notification))

    def sender(request):
        transport.reports.append(_ack_report())
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert len(result.notifications) == 1
    assert result.notifications[0].events[0].value == 3
    assert transport.pending == deque((unrelated,))



def test_service_refuses_write_when_fresh_preflight_profile_changed():
    plan = _plan()
    changed = bytearray(plan.current_profile.raw)
    changed[1] ^= 0x01
    changed[6] = calculate_eeprom_checksum(bytes(changed[:6]))
    transport = FakeTransport(
        plan.expected_profile,
        preflight_profile=bytes(changed),
    )
    writes = []

    result = _service(
        transport,
        lambda request: writes.append(request) or 0,
    ).execute(plan)

    assert result.state is MainRgbTransactionState.FAILED
    assert result.coordinator.feature_set_attempts == 0
    assert writes == []
    assert result.preflight_profile.raw == bytes(changed)
    assert "changed since plan creation" in result.preflight_error
    assert len(result.preflight_responses) == 2


def test_service_rejects_noncanonical_readback_plan_before_invoking_writer():
    plan = _plan()
    ad_hoc = replace(
        plan,
        readback_requests=(EepromReadRequest(0x00A0, 8),),
    )
    transport = FakeTransport(plan.expected_profile)
    calls = []

    with pytest.raises(MainRgbTransactionPreflightError, match="canonical EEPROM chunks"):
        _service(transport, lambda request: calls.append(request) or 0).execute(ad_hoc)
    assert calls == []


def test_service_rejects_wrong_device_before_invoking_writer():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    transport.device = SimpleNamespace(
        vendor_id=0x1234, product_id=0xFA7B, interface_number=1
    )
    calls = []

    service = _service(transport, lambda request: calls.append(request) or 0)
    with pytest.raises(MainRgbTransactionPreflightError, match="VID 0x25A7"):
        service.execute(plan)
    assert calls == []


def test_service_constructor_rejects_invalid_timeouts():
    transport = FakeTransport(_plan().expected_profile)
    for value in (0, -1, float("nan"), float("inf")):
        with pytest.raises(ValueError, match="finite positive"):
            MainRgbTransactionService(
                transport,
                feature_set_sender=lambda request: 0,
                ack_timeout=value,
            )


def test_service_readback_status_failure_is_indeterminate():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)

    original_send = transport.send_eeprom_read_request
    postwrite_reads = {"count": 0}

    def send_failed_read(request):
        postwrite_reads["count"] += 1
        if postwrite_reads["count"] <= 2:
            return original_send(request)
        transport.read_requests.append(request)
        if request.address == 0x009C:
            data = bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6]
        else:
            data = plan.expected_profile[6:8]
        transport.reports.append(_read_report(request.address, data, status=1))
        return 0

    transport.send_eeprom_read_request = send_failed_read

    def sender(request):
        transport.reports.append(_ack_report())
        return 0

    result = _service(transport, sender).execute(plan)

    assert result.state is MainRgbTransactionState.INDETERMINATE
    assert "status 0x01" in result.coordinator.error


def test_service_refuses_stale_eeprom_read_response_before_feature_set():
    plan = _plan()
    stale = _read_report(
        0x009C,
        bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6],
    )
    transport = FakeTransport(plan.expected_profile, pending=(stale,))
    sends = []

    result = _service(
        transport,
        lambda request: sends.append(request) or 0,
    ).execute(plan)

    assert result.state is MainRgbTransactionState.FAILED
    assert result.coordinator.feature_set_attempts == 0
    assert sends == []
    assert transport.read_requests == []
    assert result.preflight_report == stale
    assert "stale EEPROM Read response" in result.preflight_error


def test_service_uses_typed_transport_writer_when_callback_is_omitted():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    calls = []

    def typed_writer(request, *, current_profile=None):
        calls.append((request, current_profile))
        transport.reports.append(_ack_report())
        return 17

    transport._send_main_rgb_write_request = typed_writer
    service = MainRgbTransactionService(
        transport,
        ack_timeout=0.01,
        readback_timeout=0.01,
    )

    result = service.execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert calls == [(plan.write_request, plan.current_profile)]
    assert result.feature_set_result == 17
    assert [(item.address, item.length) for item in transport.read_requests] == [
        (0x009C, 10), (0x00A6, 2), (0x009C, 10), (0x00A6, 2)
    ]
    assert len(result.preflight_responses) == 2
    assert result.preflight_profile is not None
    assert result.preflight_profile.raw == plan.current_profile.raw


def test_service_requires_typed_transport_writer_when_callback_is_omitted():
    plan = _plan()
    transport = FakeTransport(plan.expected_profile)
    service = MainRgbTransactionService(
        transport,
        ack_timeout=0.01,
        readback_timeout=0.01,
    )

    with pytest.raises(
        MainRgbTransactionPreflightError,
        match="typed Main RGB EEPROM write support",
    ):
        service.execute(plan)

    assert transport.read_requests == []

