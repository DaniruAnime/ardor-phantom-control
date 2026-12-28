import pytest

from phantom_control.protocol.paw3395 import (
    Paw3395LiftCutoff,
    Paw3395Register,
    is_angle_snap_enabled,
    is_angle_tune_enabled,
    is_ripple_control_enabled,
    ripple_control_recommended_for_cpi,
    set_angle_snap_enabled,
    set_angle_tune_enabled,
    set_ripple_control_enabled,
)


def test_register_addresses_and_banks():
    assert int(Paw3395Register.ANGLE_SNAP) == 0x0056
    assert int(Paw3395Register.RIPPLE_CONTROL) == 0x005A
    assert Paw3395Register.ANGLE_TUNE1.bank == 0x05
    assert Paw3395Register.ANGLE_TUNE1.register_address == 0x77
    assert Paw3395Register.ANGLE_TUNE2.bank == 0x05
    assert Paw3395Register.ANGLE_TUNE2.register_address == 0x78
    assert Paw3395Register.LIFT_CONFIG.bank == 0x0C
    assert Paw3395Register.LIFT_CONFIG.register_address == 0x4E


def test_lift_cutoff_from_sensor_register_default_is_one_mm():
    # Datasheet default LIFT_CONFIG is 0x08; LIFT[1:0] == 0.
    assert Paw3395LiftCutoff.from_lift_config(0x08) is Paw3395LiftCutoff.MM_1
    assert Paw3395LiftCutoff.MM_1.millimeters == 1


def test_lift_cutoff_two_mm_register_bits():
    assert Paw3395LiftCutoff.from_lift_config(0x0A) is Paw3395LiftCutoff.MM_2
    assert Paw3395LiftCutoff.MM_2.millimeters == 2


def test_lift_cutoff_preserves_reserved_bits():
    # The default has bit 3 set; changing to 2 mm should preserve it.
    assert Paw3395LiftCutoff.MM_2.apply_to_lift_config(0x08) == 0x0A
    assert Paw3395LiftCutoff.MM_1.apply_to_lift_config(0xFA) == 0xF8


@pytest.mark.parametrize("value", [0x01, 0x03])
def test_reserved_lift_cutoff_encodings_are_rejected(value):
    with pytest.raises(ValueError, match="LIFT_CONFIG"):
        Paw3395LiftCutoff.from_lift_config(value)


def test_angle_snap_bit7_preserves_lower_bits():
    assert set_angle_snap_enabled(0x0D, True) == 0x8D
    assert set_angle_snap_enabled(0x8D, False) == 0x0D
    assert is_angle_snap_enabled(0x8D)
    assert not is_angle_snap_enabled(0x0D)


def test_ripple_control_bit7_and_default():
    assert not is_ripple_control_enabled(0x00)
    assert set_ripple_control_enabled(0x00, True) == 0x80
    assert set_ripple_control_enabled(0xA5, False) == 0x25
    assert is_ripple_control_enabled(0xFF)


def test_angle_tune_enable_bit7():
    assert set_angle_tune_enabled(0x00, True) == 0x80
    assert set_angle_tune_enabled(0xD5, False) == 0x55
    assert is_angle_tune_enabled(0x80)
    assert not is_angle_tune_enabled(0x7F)


def test_ripple_control_datasheet_recommendation_threshold():
    assert not ripple_control_recommended_for_cpi(8999)
    assert ripple_control_recommended_for_cpi(9000)
    assert ripple_control_recommended_for_cpi(26000)


@pytest.mark.parametrize("value", [-1, 256, True, 1.5])
def test_register_helpers_reject_invalid_bytes(value):
    with pytest.raises(ValueError):
        set_ripple_control_enabled(value, True)


def test_register_helpers_require_boolean_state():
    with pytest.raises(TypeError):
        set_angle_snap_enabled(0x00, 1)


def test_cpi_threshold_rejects_invalid_values():
    for value in (-1, True, 9000.5):
        with pytest.raises(ValueError):
            ripple_control_recommended_for_cpi(value)
