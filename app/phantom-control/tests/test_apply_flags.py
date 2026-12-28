import pytest

from phantom_control.protocol.apply_flags import (
    ApplyFlagGroup,
    DeviceSettingApplyFlag,
    EEPROM_APPLY_TARGETS,
    EXCLUDED_APPLY_ACTIONS,
    ProfileOptionApplyFlag,
    targets_for_flags,
    unknown_flag_bits,
)


def test_profile_option_flags_map_to_expected_eeprom_regions():
    selected = targets_for_flags(
        ApplyFlagGroup.PROFILE_OPTIONS,
        int(ProfileOptionApplyFlag.LOGO_RGB | ProfileOptionApplyFlag.DPI_EFFECT),
    )
    assert [(item.setting, item.address) for item in selected] == [
        ("DPI Effect", 0x4C),
        ("Logo RGB", 0x54),
    ]


def test_device_setting_flag_map_covers_confirmed_settings():
    all_flags = 0
    for flag in DeviceSettingApplyFlag:
        all_flags |= int(flag)
    selected = targets_for_flags(ApplyFlagGroup.DEVICE_SETTINGS, all_flags)

    assert {item.address for item in selected} == {
        0x00, 0x02, 0x04, 0x0A, 0x0C, 0x2C, 0xA9, 0xAB, 0xAD, 0xAF, 0xB1, 0xB3,
    }
    assert len(selected) == len(DeviceSettingApplyFlag)


def test_polling_rate_apply_flag_selects_address_zero():
    selected = targets_for_flags(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.POLLING_RATE,
    )
    assert len(selected) == 1
    assert selected[0].address == 0x00
    assert selected[0].length == 2


def test_variable_length_apply_targets_are_marked_as_dynamic():
    selected = targets_for_flags(
        ApplyFlagGroup.PROFILE_OPTIONS,
        ProfileOptionApplyFlag.LOGO_RGB | ProfileOptionApplyFlag.DPI_EFFECT,
    )
    assert all(item.length is None for item in selected)
    assert "mode zero" in selected[1].condition.lower()
    assert "first value is zero" in selected[0].condition.lower()


def test_unknown_flag_bits_are_preserved_not_silently_mapped():
    assert unknown_flag_bits(ApplyFlagGroup.DEVICE_SETTINGS, 0x100) == 0x100
    assert targets_for_flags(ApplyFlagGroup.DEVICE_SETTINGS, 0x100) == ()


def test_command_09_side_effect_is_explicitly_excluded_from_eeprom_map():
    assert len(EXCLUDED_APPLY_ACTIONS) == 1
    action = EXCLUDED_APPLY_ACTIONS[0]
    assert action.flag == 0x100
    assert "0x09" in action.description
    assert all(target.flag != action.flag for target in EEPROM_APPLY_TARGETS)


@pytest.mark.parametrize("flags", [-1, 0x1_0000_0000])
def test_apply_flag_lookup_rejects_out_of_range_masks(flags):
    with pytest.raises(ValueError, match="32-bit"):
        targets_for_flags(ApplyFlagGroup.DEVICE_SETTINGS, flags)


def test_apply_flag_lookup_rejects_bool_as_mask():
    with pytest.raises(TypeError, match="integer"):
        targets_for_flags(ApplyFlagGroup.DEVICE_SETTINGS, True)


def test_motion_sync_apply_flag_maps_to_eeprom_ab():
    selected = targets_for_flags(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.MOTION_SYNC,
    )
    assert len(selected) == 1
    target = selected[0]
    assert target.setting == "Motion Sync"
    assert target.address == 0xAB
    assert target.length == 2
    assert "ShowMotionSync" in target.evidence
    assert "PAW3395" in target.evidence
