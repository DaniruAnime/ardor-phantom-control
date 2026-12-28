from __future__ import annotations

from collections import deque
from types import SimpleNamespace

from phantom_control.protocol.check_psd import query_device_identity
from phantom_control.protocol.eeprom import EepromReadRequest
from phantom_control.protocol.eeprom_reader import EepromReader
from phantom_control.protocol.input_reports import read_correlated_input_report
from phantom_control.protocol.reports import calculate_checksum


def _eeprom_report(request: EepromReadRequest, data: bytes, *, status: int = 0) -> bytes:
    assert len(data) == request.length
    payload = (
        bytes((status,))
        + request.address.to_bytes(2, "big")
        + bytes((request.length,))
        + data
        + bytes(10 - request.length)
    )
    report = bytearray((0x09, 0x08))
    report.extend(payload)
    report.append(calculate_checksum(bytes(report)))
    return bytes(report)


def _notification_report() -> bytes:
    report = bytearray(17)
    report[0] = 0x09
    report[1] = 0x0A
    report[6] = 0x01
    report[7] = 3
    return bytes(report)


def _check_psd_report(*, status: int = 0, cid: int = 0x2C, mid: int = 0x04) -> bytes:
    payload = bytearray(14)
    payload[0] = status
    payload[8] = cid
    payload[9] = mid
    report = bytearray((0x09, 0x01))
    report.extend(payload)
    report.append(calculate_checksum(bytes(report)))
    return bytes(report)


class DispatchingFakeTransport:
    """Small FIFO-capable transport double matching HidrawTransport's API."""

    def __init__(self, reports: tuple[bytes, ...]) -> None:
        self.device = SimpleNamespace(
            vendor_id=0x25A7,
            product_id=0xFA7B,
            interface_number=1,
        )
        self.info = SimpleNamespace(vendor_id=0x25A7, product_id=0xFA7B)
        self.reports = deque(reports)
        self.pending = deque()
        self.sent_eeprom: list[EepromReadRequest] = []
        self.sent_check_psd = 0
        self.dispatch_calls: list[tuple[int, int]] = []

    def send_eeprom_read_request(self, request: EepromReadRequest) -> int:
        self.sent_eeprom.append(request)
        return 0

    def send_check_psd_request(self, request) -> int:
        self.sent_check_psd += 1
        return 0

    def read_input_report(self, timeout: float = 1.0, max_length: int = 64):
        raise AssertionError("typed readers must use read_input_report_for")

    def read_input_report_for(
        self,
        report_id: int,
        command_id: int,
        timeout: float = 1.0,
        max_length: int = 64,
        *,
        max_unrelated_reports: int = 256,
        consume_unmatched=None,
    ) -> bytes | None:
        self.dispatch_calls.append((report_id, command_id))
        unrelated = 0

        def matches(report: bytes) -> bool:
            return len(report) >= 2 and report[0] == report_id and report[1] == command_id

        def retain_or_consume(report: bytes) -> None:
            nonlocal unrelated
            unrelated += 1
            consumed = consume_unmatched(report) if consume_unmatched is not None else False
            if type(consumed) is not bool:
                raise TypeError("consume_unmatched must return bool")
            if not consumed:
                self.pending.append(report)

        old_pending = tuple(self.pending)
        self.pending.clear()
        for index, report in enumerate(old_pending):
            if matches(report):
                self.pending.extend(old_pending[index + 1 :])
                return report
            retain_or_consume(report)
            if unrelated > max_unrelated_reports:
                self.pending.extend(old_pending[index + 1 :])
                raise RuntimeError("too many unrelated reports")

        while self.reports:
            report = self.reports.popleft()
            if matches(report):
                return report
            retain_or_consume(report)
            if unrelated > max_unrelated_reports:
                raise RuntimeError("too many unrelated reports")
        return None


def test_eeprom_reader_uses_dispatcher_and_consumes_notifications_without_losing_ack():
    request = EepromReadRequest(0x00A0, 2)
    ack = bytes.fromhex("09 07 00 00 00")
    other = bytes.fromhex("02 10 20 30")
    notification = _notification_report()
    response = _eeprom_report(request, bytes.fromhex("11 22"))
    transport = DispatchingFakeTransport((ack, other, notification, response))
    notifications = []

    result = EepromReader(
        transport,
        response_timeout=0.1,
        notification_callback=notifications.append,
    ).read_chunk(request)

    assert result.address == 0x00A0
    assert result.data == bytes.fromhex("11 22")
    assert transport.sent_eeprom == [request]
    assert transport.dispatch_calls == [(0x09, 0x08)]
    assert len(notifications) == 1

    assert read_correlated_input_report(
        transport, 0x09, 0x07, timeout=0.1
    ) == ack
    assert read_correlated_input_report(
        transport, 0x02, 0x10, timeout=0.1
    ) == other


def test_check_psd_uses_dispatcher_and_preserves_unmatched_protocol_replies():
    ack = bytes.fromhex("09 07 00 00 00")
    request = EepromReadRequest(0x00A0, 2)
    eeprom_response = _eeprom_report(request, bytes.fromhex("33 44"))
    notification = _notification_report()
    check_psd_response = _check_psd_report()
    transport = DispatchingFakeTransport(
        (ack, eeprom_response, notification, check_psd_response)
    )

    identity = query_device_identity(transport, timeout=0.1)

    assert identity.cid == 0x2C
    assert identity.mid == 0x04
    assert transport.sent_check_psd == 1
    assert transport.dispatch_calls == [(0x09, 0x01)]
    assert read_correlated_input_report(transport, 0x09, 0x07, timeout=0.1) == ack
    assert read_correlated_input_report(transport, 0x09, 0x08, timeout=0.1) == eeprom_response
    assert read_correlated_input_report(transport, 0x09, 0x0A, timeout=0.1) == notification
