from pathlib import Path

import pytest

from phantom_control.device import HidrawDevice
from phantom_control.protocol.input_reports import InputReportDispatchError
from phantom_control.transport.hidraw import HidrawTransport


def _make_transport(monkeypatch, reports):
    device = HidrawDevice(
        path=Path("/dev/hidraw4"),
        vendor_id=0x25A7,
        product_id=0xFA7B,
        interface_number=1,
        name="Compx 2.4G Dual Mode Mouse",
        sysfs_path=Path("/sys"),
        accessible=True,
    )
    transport = HidrawTransport(device)
    transport._fd = 123
    stream = iter(reports)
    calls = []

    def read_from_fd(timeout, max_length):
        calls.append((timeout, max_length))
        return next(stream, None)

    monkeypatch.setattr(transport, "_read_input_report_from_fd", read_from_fd)
    return transport, calls


def test_matching_reader_preserves_other_reports_in_fifo_order(monkeypatch):
    unrelated_input = bytes.fromhex("02 10 20 30")
    write_ack = bytes.fromhex("09 07 00 00 00")
    eeprom_response = bytes.fromhex("09 08 00 00 A0 02 11 22")
    transport, _ = _make_transport(
        monkeypatch,
        (unrelated_input, write_ack, eeprom_response),
    )

    assert transport.read_input_report_for(0x09, 0x08, timeout=0.1) == eeprom_response
    assert transport.read_input_report() == unrelated_input
    assert transport.read_input_report() == write_ack


def test_buffered_ack_can_be_claimed_by_a_later_reader(monkeypatch):
    write_ack = bytes.fromhex("09 07 00 00 00")
    eeprom_response = bytes.fromhex("09 08 00 00 A0 02 11 22")
    transport, calls = _make_transport(monkeypatch, (write_ack, eeprom_response))

    assert transport.read_input_report_for(0x09, 0x08, timeout=0.1) == eeprom_response
    first_call_count = len(calls)
    assert transport.read_input_report_for(0x09, 0x07, timeout=0.1) == write_ack
    assert len(calls) == first_call_count


def test_consumer_can_handle_notifications_without_buffering_them(monkeypatch):
    notification = bytes.fromhex("09 0A 00 00 00 00 01 03")
    other_response = bytes.fromhex("09 01 00 01 02 03")
    eeprom_response = bytes.fromhex("09 08 00 00 A0 02 11 22")
    consumed = []
    transport, _ = _make_transport(
        monkeypatch,
        (notification, other_response, eeprom_response),
    )

    def consume(report):
        if report[:2] == b"\x09\x0A":
            consumed.append(report)
            return True
        return False

    assert transport.read_input_report_for(
        0x09,
        0x08,
        timeout=0.1,
        consume_unmatched=consume,
    ) == eeprom_response
    assert consumed == [notification]
    assert transport.read_input_report() == other_response


def test_unrelated_limit_raises_without_dropping_reports(monkeypatch):
    first = bytes.fromhex("02 01")
    second = bytes.fromhex("09 07 00")
    transport, _ = _make_transport(monkeypatch, (first, second))

    with pytest.raises(InputReportDispatchError, match="Too many unrelated"):
        transport.read_input_report_for(
            0x09,
            0x08,
            timeout=0.1,
            max_unrelated_reports=1,
        )

    assert transport.read_input_report() == first
    assert transport.read_input_report() == second


def test_targeted_reader_returns_none_on_timeout(monkeypatch):
    transport, _ = _make_transport(monkeypatch, ())
    assert transport.read_input_report_for(0x09, 0x08, timeout=0.0) is None


def test_read_input_report_drains_pending_reports_before_device(monkeypatch):
    first = bytes.fromhex("02 01")
    transport, calls = _make_transport(monkeypatch, ())
    transport._pending_input_reports.append(first)

    assert transport.read_input_report(timeout=0.1) == first
    assert calls == []


def test_closed_transport_does_not_return_buffered_reports(monkeypatch):
    transport, _ = _make_transport(monkeypatch, ())
    transport._fd = None
    transport._pending_input_reports.append(b"\x09\x07")
    with pytest.raises(RuntimeError, match="not open"):
        transport.read_input_report()
