from __future__ import annotations

from collections import deque
from pathlib import Path
from types import SimpleNamespace

import pytest

from phantom_control.device import HidrawDevice
from phantom_control.protocol.eeprom import EepromReadRequest
from phantom_control.protocol.lighting_draft import (
    LightingSettingsDraft,
    build_main_rgb_read_modify_write_plan,
)
from phantom_control.protocol.profiles import (
    MainRgbMode,
    MainRgbProfile,
    calculate_eeprom_checksum,
)
from phantom_control.protocol.reports import calculate_checksum
from phantom_control.protocol.transaction import (
    MainRgbAckOutcome,
    MainRgbTransactionState,
)
from phantom_control.protocol.transaction_service import MainRgbTransactionService
from phantom_control.transport.hidraw import HidrawInfo, HidrawTransport


def _profile_bytes() -> bytes:
    data = bytearray.fromhex("00 FF 00 FF 03 FC 58 00")
    data[6] = calculate_eeprom_checksum(bytes(data[:6]))
    return bytes(data)


def _plan(*, off: bool = False):
    current = MainRgbProfile.from_bytes(_profile_bytes())
    draft = (
        LightingSettingsDraft(main_mode_code=int(MainRgbMode.OFF))
        if off
        else LightingSettingsDraft(main_color_hex="#FFB3B1")
    )
    return build_main_rgb_read_modify_write_plan(
        draft,
        current_profile=current,
    )


def _ack_report(status: int = 0) -> bytes:
    report = bytearray((0x09, 0x07))
    report.extend(bytes((status,)) + bytes(13))
    report.append(calculate_checksum(bytes(report)))
    return bytes(report)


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
    assert len(report) == 17
    return bytes(report)


class _IoctlHarness:
    """Emulate Feature SET and queue corresponding Input Reports."""

    def __init__(
        self,
        expected_profile: bytes,
        *,
        ack: bool = True,
        write_exception: bool = False,
        actual_profile: bytes | None = None,
        preflight_profile: bytes | None = None,
    ) -> None:
        self.expected_profile = bytes(expected_profile)
        self.actual_profile = bytes(actual_profile or expected_profile)
        self.preflight_profile = bytes(
            preflight_profile
            if preflight_profile is not None
            else bytes.fromhex("00 FF 00 FF 03 FC 58 00")
        )
        self.ack = ack
        self.write_exception = write_exception
        self.incoming: deque[bytes] = deque()
        self.write_reports: list[bytes] = []
        self.read_requests: list[tuple[int, int]] = []
        self.all_feature_reports: list[bytes] = []

    def ioctl(self, fd, request, payload, mutate_flag):
        report = bytes(payload)
        self.all_feature_reports.append(report)
        assert fd == 123
        assert mutate_flag is True
        assert len(report) == 17
        assert report[0] == 0x08

        command = report[1]
        if command == 0x07:
            self.write_reports.append(report)
            if self.ack:
                self.incoming.append(_ack_report())
            if self.write_exception:
                # Model an ambiguous host error: the device may have accepted
                # the report even though ioctl raised to the caller.
                raise OSError("simulated ambiguous Feature SET error")
            return len(report)

        if command == 0x08:
            address = int.from_bytes(report[3:5], "big")
            length = report[5]
            self.read_requests.append((address, length))
            profile = (
                self.preflight_profile
                if len(self.read_requests) <= 2
                else self.actual_profile
            )
            if (address, length) == (0x009C, 10):
                data = bytes.fromhex("DE AD BE EF") + profile[:6]
            elif (address, length) == (0x00A6, 2):
                data = profile[6:8]
            else:
                raise AssertionError(
                    f"unexpected EEPROM read request 0x{address:04X}+{length}"
                )
            self.incoming.append(_read_report(address, data))
            return len(report)

        raise AssertionError(f"unexpected Feature SET command 0x{command:02X}")


def _transport(monkeypatch, harness: _IoctlHarness) -> HidrawTransport:
    device = HidrawDevice(
        path=Path("/dev/hidraw4"),
        vendor_id=0x25A7,
        product_id=0xFA7B,
        interface_number=1,
        name="Phantom PRO integration test double",
        sysfs_path=Path("/sys"),
        accessible=True,
    )
    transport = HidrawTransport(device)
    # Synthetic fd: this test never opens /dev/hidraw4.
    transport._fd = 123
    transport.info = HidrawInfo(bus_type=3, vendor_id=0x25A7, product_id=0xFA7B)

    def read_from_fd(timeout=1.0, max_length=64):
        if not harness.incoming:
            return None
        report = harness.incoming.popleft()
        return report[:max_length]

    monkeypatch.setattr(transport, "_read_input_report_from_fd", read_from_fd)
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        harness.ioctl,
    )
    return transport


def _service(transport: HidrawTransport) -> MainRgbTransactionService:
    # No injected feature_set_sender: exercise the production typed writer
    # binding while ioctl and Input Reports are fully simulated.
    return MainRgbTransactionService(
        transport,
        ack_timeout=0.01,
        readback_timeout=0.05,
    )


def test_real_transport_binding_completes_one_shot_main_rgb_transaction(monkeypatch):
    plan = _plan()
    harness = _IoctlHarness(plan.expected_profile)
    transport = _transport(monkeypatch, harness)

    result = _service(transport).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.verified is True
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.ACKNOWLEDGED
    assert harness.write_reports == [plan.write_request.to_feature_report()]
    assert harness.read_requests == [
        (0x009C, 10), (0x00A6, 2), (0x009C, 10), (0x00A6, 2)
    ]
    assert len(harness.all_feature_reports) == 5
    assert result.readback_responses[0].address == 0x009C
    assert result.readback_responses[1].address == 0x00A6


def test_real_transport_binding_passes_current_profile_for_off_mode(monkeypatch):
    plan = _plan(off=True)
    harness = _IoctlHarness(plan.expected_profile)
    transport = _transport(monkeypatch, harness)

    result = _service(transport).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert len(harness.write_reports) == 1
    assert harness.write_reports[0][6:13] == plan.write_request.data
    assert plan.write_request.data[0] == int(MainRgbMode.OFF)
    assert plan.write_request.data[1:6] == plan.current_profile.raw[1:6]


def test_real_transport_ack_timeout_does_not_retry_write(monkeypatch):
    plan = _plan()
    harness = _IoctlHarness(plan.expected_profile, ack=False)
    transport = _transport(monkeypatch, harness)

    result = _service(transport).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.ACK_TIMEOUT
    assert len(harness.write_reports) == 1
    assert harness.read_requests == [
        (0x009C, 10), (0x00A6, 2), (0x009C, 10), (0x00A6, 2)
    ]


def test_real_transport_ambiguous_feature_set_error_still_reads_back_once(monkeypatch):
    plan = _plan()
    harness = _IoctlHarness(
        plan.expected_profile,
        ack=False,
        write_exception=True,
    )
    transport = _transport(monkeypatch, harness)

    result = _service(transport).execute(plan)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.FEATURE_SET_FAILED
    assert "ambiguous Feature SET error" in result.feature_set_error
    assert len(harness.write_reports) == 1
    assert harness.read_requests == [
        (0x009C, 10), (0x00A6, 2), (0x009C, 10), (0x00A6, 2)
    ]
    assert len(result.preflight_responses) == 2
    assert result.preflight_profile is not None
    assert result.preflight_profile.raw == plan.current_profile.raw


def test_real_transport_refuses_stale_ack_before_any_feature_set(monkeypatch):
    plan = _plan()
    harness = _IoctlHarness(plan.expected_profile)
    transport = _transport(monkeypatch, harness)
    stale = _ack_report()
    transport._pending_input_reports.append(stale)

    result = _service(transport).execute(plan)

    assert result.state is MainRgbTransactionState.FAILED
    assert result.coordinator.feature_set_attempts == 0
    assert result.preflight_report == stale
    assert result.ack_report is None
    assert result.ack_error is None
    assert harness.all_feature_reports == []


def test_real_transport_refuses_stale_eeprom_response_before_any_feature_set(monkeypatch):
    plan = _plan()
    harness = _IoctlHarness(plan.expected_profile)
    transport = _transport(monkeypatch, harness)
    stale = _read_report(0x009C, bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6])
    transport._pending_input_reports.append(stale)

    result = _service(transport).execute(plan)

    assert result.state is MainRgbTransactionState.FAILED
    assert result.coordinator.feature_set_attempts == 0
    assert result.preflight_report == stale
    assert harness.all_feature_reports == []



def test_real_transport_refuses_write_when_fresh_source_profile_changed(monkeypatch):
    plan = _plan()
    changed = bytearray(plan.current_profile.raw)
    changed[2] ^= 0x01
    changed[6] = calculate_eeprom_checksum(bytes(changed[:6]))
    harness = _IoctlHarness(
        plan.expected_profile,
        preflight_profile=bytes(changed),
    )
    transport = _transport(monkeypatch, harness)

    result = _service(transport).execute(plan)

    assert result.state is MainRgbTransactionState.FAILED
    assert result.coordinator.feature_set_attempts == 0
    assert harness.write_reports == []
    assert harness.read_requests == [(0x009C, 10), (0x00A6, 2)]
    assert result.preflight_profile.raw == bytes(changed)


def test_transaction_holds_exclusive_protocol_session_until_readback(monkeypatch):
    from threading import Event, Thread

    plan = _plan()
    harness = _IoctlHarness(plan.expected_profile, ack=False)
    transport = _transport(monkeypatch, harness)
    writer_entered = Event()
    release_writer = Event()
    competing_read_finished = Event()
    result_holder = {}

    def blocking_sender(request):
        writer_entered.set()
        if not release_writer.wait(2.0):
            raise TimeoutError("test did not release simulated writer")
        return 0

    service = MainRgbTransactionService(
        transport,
        feature_set_sender=blocking_sender,
        ack_timeout=0.01,
        readback_timeout=0.05,
    )

    def run_transaction():
        result_holder["result"] = service.execute(plan)

    transaction_thread = Thread(target=run_transaction)
    transaction_thread.start()
    assert writer_entered.wait(1.0)

    def competing_reader():
        transport.read_input_report_for(0x09, 0x07, timeout=0.0)
        competing_read_finished.set()

    reader_thread = Thread(target=competing_reader)
    reader_thread.start()
    assert not competing_read_finished.wait(0.05)

    release_writer.set()
    transaction_thread.join(2.0)
    reader_thread.join(2.0)

    assert not transaction_thread.is_alive()
    assert not reader_thread.is_alive()
    assert result_holder["result"].state is MainRgbTransactionState.VERIFIED
    assert competing_read_finished.is_set()


def test_real_transport_complete_readback_mismatch_is_failed(monkeypatch):
    plan = _plan()
    wrong = bytearray(plan.expected_profile)
    wrong[2] ^= 0x01
    harness = _IoctlHarness(plan.expected_profile, actual_profile=bytes(wrong))
    transport = _transport(monkeypatch, harness)

    result = _service(transport).execute(plan)

    assert result.state is MainRgbTransactionState.FAILED
    assert result.coordinator.readback_assessment is not None
    assert result.coordinator.readback_assessment.first_mismatch_address == 0x00A2
    assert len(harness.write_reports) == 1



def test_transaction_session_prevents_competing_reader_from_stealing_ack(monkeypatch):
    """The transaction owns the complete request/response stream."""
    from concurrent.futures import ThreadPoolExecutor, TimeoutError
    from threading import Event

    plan = _plan()
    harness = _IoctlHarness(plan.expected_profile)
    transport = _transport(monkeypatch, harness)
    write_entered = Event()
    release_write = Event()
    import phantom_control.protocol.transaction_service as transaction_service_module

    original_dispatch = transaction_service_module.read_correlated_input_report

    def paused_ack_dispatch(target, report_id, command_id, **kwargs):
        # Pause after the writer's method has returned (and its per-method lock
        # has been released), but before the transaction consumes the ACK. Only
        # execute()'s outer protocol_session can protect this interval.
        if command_id == 0x07 and harness.write_reports and not write_entered.is_set():
            write_entered.set()
            if not release_write.wait(3):
                raise TimeoutError("test did not release the ACK dispatcher")
        return original_dispatch(target, report_id, command_id, **kwargs)

    monkeypatch.setattr(
        transaction_service_module,
        "read_correlated_input_report",
        paused_ack_dispatch,
    )

    with ThreadPoolExecutor(max_workers=2) as executor:
        transaction_future = executor.submit(_service(transport).execute, plan)
        assert write_entered.wait(1), "transaction did not reach ACK dispatch"
        competing_future = executor.submit(
            transport.read_input_report_for,
            0x09,
            0x07,
            timeout=0.25,
        )
        try:
            # Without execute()'s outer session lock, the competing reader
            # would consume the already queued ACK in this interval.
            with pytest.raises(TimeoutError):
                competing_future.result(timeout=0.05)
        finally:
            release_write.set()

        result = transaction_future.result(timeout=2)
        competing_result = competing_future.result(timeout=2)

    assert result.state is MainRgbTransactionState.VERIFIED
    assert result.coordinator.ack_outcome is MainRgbAckOutcome.ACKNOWLEDGED
    assert competing_result is None
    assert len(harness.write_reports) == 1


def test_protocol_session_releases_lock_after_exception(monkeypatch):
    """An exception inside a session must not strand the transport lock."""
    from concurrent.futures import ThreadPoolExecutor

    harness = _IoctlHarness(_plan().expected_profile)
    transport = _transport(monkeypatch, harness)

    with pytest.raises(RuntimeError, match="injected session failure"):
        with transport.protocol_session():
            raise RuntimeError("injected session failure")

    def acquire_from_another_thread():
        with transport.protocol_session():
            return True

    with ThreadPoolExecutor(max_workers=1) as executor:
        assert executor.submit(acquire_from_another_thread).result(timeout=1) is True


def test_close_waits_for_active_protocol_session_and_clears_buffer(monkeypatch):
    """close() must wait until the current protocol owner exits."""
    from concurrent.futures import ThreadPoolExecutor, TimeoutError

    harness = _IoctlHarness(_plan().expected_profile)
    transport = _transport(monkeypatch, harness)
    transport._pending_input_reports.append(bytes.fromhex("09 07 00 00 00"))
    closed_fds = []
    monkeypatch.setattr(
        "phantom_control.transport.hidraw.os.close",
        lambda fd: closed_fds.append(fd),
    )

    with ThreadPoolExecutor(max_workers=1) as executor:
        with transport.protocol_session():
            close_future = executor.submit(transport.close)
            with pytest.raises(TimeoutError):
                close_future.result(timeout=0.05)
            assert transport.is_open
            assert len(transport._pending_input_reports) == 1

        close_future.result(timeout=1)

    assert closed_fds == [123]
    assert transport.is_open is False
    assert not transport._pending_input_reports
