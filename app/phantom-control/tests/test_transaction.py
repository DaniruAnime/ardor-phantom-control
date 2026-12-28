from __future__ import annotations

import pytest

from phantom_control.protocol.eeprom import (
    EepromReadRequest,
    parse_eeprom_read_response,
    parse_eeprom_write_response,
)
from phantom_control.protocol.lighting_draft import (
    LightingSettingsDraft,
    build_main_rgb_read_modify_write_plan,
)
from phantom_control.protocol.profiles import (
    MAIN_RGB_BRIGHTNESS_CODES_STANDARD,
    MAIN_RGB_SPEED_CODES_STANDARD,
    MainRgbMode,
    MainRgbProfile,
    calculate_eeprom_checksum,
)
from phantom_control.protocol.reports import calculate_checksum
from phantom_control.protocol.transaction import (
    MainRgbAckOutcome,
    MainRgbTransactionCoordinator,
    MainRgbTransactionState,
)


def _current_profile() -> MainRgbProfile:
    data = bytearray((
        int(MainRgbMode.MODE_2),
        0x88,
        0x39,
        0xEF,
        MAIN_RGB_BRIGHTNESS_CODES_STANDARD[3],
        MAIN_RGB_SPEED_CODES_STANDARD[5],
        0,
        0x6B,
    ))
    data[6] = calculate_eeprom_checksum(bytes(data[:6]))
    return MainRgbProfile.from_bytes(bytes(data))


def _build_plan():
    draft = LightingSettingsDraft(main_color_hex="#FFB3B1")
    return build_main_rgb_read_modify_write_plan(
        draft,
        current_profile=_current_profile(),
    )


def _read_response(address: int, data: bytes, *, status: int = 0):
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
    return parse_eeprom_read_response(
        bytes(report),
        request=EepromReadRequest(address=address, length=len(data)),
    )


def _matching_readback(plan):
    expected = plan.expected_profile
    return (
        _read_response(0x009C, bytes.fromhex("DE AD BE EF") + expected[:6]),
        _read_response(0x00A6, expected[6:8]),
    )


def _ack(status: int = 0):
    payload = bytes((status,)) + bytes(13)
    report = bytearray((0x09, 0x07))
    report.extend(payload)
    report.append(calculate_checksum(bytes(report)))
    return parse_eeprom_write_response(bytes(report))


def _reach_ack_wait(coordinator: MainRgbTransactionCoordinator) -> None:
    coordinator.complete_preflight()
    coordinator.start_feature_set()
    coordinator.record_feature_set(True)


def test_main_rgb_transaction_success_requires_readback_after_ack() -> None:
    plan = _build_plan()
    coordinator = MainRgbTransactionCoordinator(plan)

    coordinator.complete_preflight()
    assert coordinator.state is MainRgbTransactionState.READY
    coordinator.start_feature_set()
    assert coordinator.feature_set_attempts == 1
    coordinator.record_feature_set(True)
    assert coordinator.state is MainRgbTransactionState.ACK_WAIT
    coordinator.record_ack(_ack(0))

    assert coordinator.ack_outcome is MainRgbAckOutcome.ACKNOWLEDGED
    assert coordinator.state is MainRgbTransactionState.READBACK_REQUIRED
    coordinator.start_readback()
    assessment = coordinator.complete_readback(_matching_readback(plan))

    assert assessment is not None and assessment.verified
    assert coordinator.state is MainRgbTransactionState.VERIFIED
    assert coordinator.terminal
    assert coordinator.history == (
        MainRgbTransactionState.PREFLIGHT,
        MainRgbTransactionState.READY,
        MainRgbTransactionState.FEATURE_SET_PENDING,
        MainRgbTransactionState.ACK_WAIT,
        MainRgbTransactionState.READBACK_REQUIRED,
        MainRgbTransactionState.READBACK,
        MainRgbTransactionState.VERIFIED,
    )


def test_ack_timeout_does_not_retry_and_matching_readback_verifies() -> None:
    plan = _build_plan()
    coordinator = MainRgbTransactionCoordinator(plan)
    _reach_ack_wait(coordinator)

    coordinator.record_ack(None)
    assert coordinator.ack_outcome is MainRgbAckOutcome.ACK_TIMEOUT
    assert coordinator.state is MainRgbTransactionState.READBACK_REQUIRED
    assert coordinator.write_retry_allowed is False
    assert coordinator.feature_set_attempts == 1

    coordinator.start_readback()
    assessment = coordinator.complete_readback(_matching_readback(plan))

    assert assessment is not None and assessment.verified
    assert coordinator.state is MainRgbTransactionState.VERIFIED
    assert coordinator.feature_set_attempts == 1


def test_rejected_ack_does_not_override_matching_readback() -> None:
    plan = _build_plan()
    coordinator = MainRgbTransactionCoordinator(plan)
    _reach_ack_wait(coordinator)

    coordinator.record_ack(_ack(0x02))
    assert coordinator.ack_outcome is MainRgbAckOutcome.ACK_REJECTED
    coordinator.start_readback()
    assessment = coordinator.complete_readback(_matching_readback(plan))

    assert assessment is not None and assessment.verified
    assert coordinator.state is MainRgbTransactionState.VERIFIED


def test_feature_set_error_requires_readback_and_never_resends() -> None:
    plan = _build_plan()
    coordinator = MainRgbTransactionCoordinator(plan)
    coordinator.complete_preflight()
    coordinator.start_feature_set()
    coordinator.record_feature_set(False)

    assert coordinator.ack_outcome is MainRgbAckOutcome.FEATURE_SET_FAILED
    assert coordinator.state is MainRgbTransactionState.READBACK_REQUIRED
    assert coordinator.write_retry_allowed is False
    assert coordinator.feature_set_attempts == 1

    coordinator.start_readback()
    assessment = coordinator.complete_readback(_matching_readback(plan))
    assert assessment is not None and assessment.verified
    assert coordinator.state is MainRgbTransactionState.VERIFIED


def test_complete_mismatching_readback_is_failed_not_indeterminate() -> None:
    plan = _build_plan()
    coordinator = MainRgbTransactionCoordinator(plan)
    _reach_ack_wait(coordinator)
    coordinator.record_ack(_ack(0))
    coordinator.start_readback()

    expected = bytearray(plan.expected_profile)
    expected[1] ^= 0x01
    actual = (
        _read_response(0x009C, bytes.fromhex("DE AD BE EF") + bytes(expected[:6])),
        _read_response(0x00A6, bytes(expected[6:8])),
    )
    assessment = coordinator.complete_readback(actual)

    assert assessment is not None
    assert assessment.verified is False
    assert coordinator.state is MainRgbTransactionState.FAILED
    assert "0x00A1" in (coordinator.error or "")


def test_incomplete_readback_is_indeterminate() -> None:
    plan = _build_plan()
    coordinator = MainRgbTransactionCoordinator(plan)
    _reach_ack_wait(coordinator)
    coordinator.record_ack(_ack(0))
    coordinator.start_readback()

    incomplete = (_read_response(
        0x009C,
        bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6],
    ),)
    assert coordinator.complete_readback(incomplete) is None
    assert coordinator.state is MainRgbTransactionState.INDETERMINATE
    assert "does not cover requested range" in (coordinator.error or "")


def test_failed_status_in_readback_is_indeterminate() -> None:
    plan = _build_plan()
    coordinator = MainRgbTransactionCoordinator(plan)
    _reach_ack_wait(coordinator)
    coordinator.record_ack(_ack(0))
    coordinator.start_readback()

    expected = plan.expected_profile
    responses = (
        _read_response(
            0x009C,
            bytes.fromhex("DE AD BE EF") + expected[:6],
            status=1,
        ),
        _read_response(0x00A6, expected[6:8]),
    )
    assert coordinator.complete_readback(responses) is None
    assert coordinator.state is MainRgbTransactionState.INDETERMINATE
    assert "status 0x01" in (coordinator.error or "")


def test_unavailable_readback_is_indeterminate() -> None:
    coordinator = MainRgbTransactionCoordinator(_build_plan())
    _reach_ack_wait(coordinator)
    coordinator.record_ack(_ack(0))
    coordinator.start_readback()
    coordinator.mark_readback_unavailable("hidraw read timed out")

    assert coordinator.state is MainRgbTransactionState.INDETERMINATE
    assert coordinator.error == "hidraw read timed out"
    assert coordinator.terminal


def test_preflight_rejection_never_attempts_a_write() -> None:
    coordinator = MainRgbTransactionCoordinator(_build_plan())
    coordinator.reject_preflight("device identity mismatch")

    assert coordinator.state is MainRgbTransactionState.FAILED
    assert coordinator.feature_set_attempts == 0
    assert coordinator.ack_outcome is MainRgbAckOutcome.NOT_ATTEMPTED


def test_transaction_rejects_out_of_order_and_duplicate_write_transitions() -> None:
    coordinator = MainRgbTransactionCoordinator(_build_plan())

    with pytest.raises(RuntimeError, match="expected ready"):
        coordinator.start_feature_set()

    coordinator.complete_preflight()
    coordinator.start_feature_set()
    with pytest.raises(RuntimeError, match="only once"):
        coordinator.start_feature_set()

    coordinator.record_feature_set(True)
    coordinator.record_ack(_ack(0))
    coordinator.start_readback()
    coordinator.complete_readback(_matching_readback(coordinator.plan))

    with pytest.raises(RuntimeError, match="expected ready"):
        coordinator.start_feature_set()
    assert coordinator.feature_set_attempts == 1


def test_invalid_feature_set_result_is_rejected_without_state_change() -> None:
    coordinator = MainRgbTransactionCoordinator(_build_plan())
    coordinator.complete_preflight()
    coordinator.start_feature_set()

    with pytest.raises(TypeError, match="must be a bool"):
        coordinator.record_feature_set(1)  # type: ignore[arg-type]
    assert coordinator.state is MainRgbTransactionState.FEATURE_SET_PENDING
    assert coordinator.feature_set_attempts == 1
