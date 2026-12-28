import pytest

from phantom_control.protocol.device_settings import (
    DebounceSetting,
    FixLineSetting,
    LightOffOnMoveSetting,
    LodSetting,
    MotionSyncSetting,
    PollingRate,
    PollingRateSetting,
    RippleSetting,
    SleepTimeSetting,
)
from phantom_control.protocol.profiles import EEPROM_REGIONS
from phantom_control.protocol.reports import VendorResponse
from phantom_control.protocol.eeprom import EepromReadResponse


def make_response(address: int, data: bytes, status: int = 0) -> EepromReadResponse:
    payload = (
        bytes((status, (address >> 8) & 0xFF, address & 0xFF, len(data)))
        + data
        + bytes(10 - len(data))
    )
    return EepromReadResponse(
        status=status,
        address=address,
        length=len(data),
        data=data,
        padding=bytes(10 - len(data)),
        checksum=0,
        vendor_response=VendorResponse(
            report_id=0x09,
            command_id=0x08,
            payload=payload,
            checksum=0,
        ),
    )


def pair(value: int) -> bytes:
    return bytes((value, (0x55 - value) & 0xFF))


@pytest.mark.parametrize(
    ("selector", "expected_rate", "driver_code"),
    [
        (0x08, PollingRate.HZ_125, 0x0125),
        (0x04, PollingRate.HZ_250, 0x0250),
        (0x02, PollingRate.HZ_500, 0x0500),
        (0x01, PollingRate.HZ_1000, 0x1000),
    ],
)
def test_polling_rate_selector_bidirectional_mapping(selector, expected_rate, driver_code):
    setting = PollingRateSetting.from_bytes(pair(selector))
    assert setting.rate is expected_rate
    assert setting.rate.hz == expected_rate.hz
    assert setting.rate.driver_code == driver_code
    assert setting.to_eeprom_data() == pair(selector)
    assert PollingRate.from_driver_code(driver_code) is expected_rate


def test_polling_rate_can_parse_address_correlated_eeprom_response():
    setting = PollingRateSetting.from_eeprom_response(make_response(0x00, pair(0x02)))
    assert setting.rate is PollingRate.HZ_500


def test_polling_rate_rejects_unknown_selector():
    with pytest.raises(ValueError, match="Unsupported polling-rate"):
        PollingRateSetting.from_bytes(pair(0x03))


def test_polling_rate_rejects_bad_checksum():
    with pytest.raises(ValueError, match="checksum"):
        PollingRateSetting.from_bytes(bytes((0x02, 0x00)))


def test_polling_rate_rejects_response_from_wrong_eeprom_address():
    with pytest.raises(ValueError, match="address mismatch"):
        PollingRateSetting.from_eeprom_response(make_response(0x02, pair(0x02)))


@pytest.mark.parametrize(
    ("setting_type", "region_key", "value"),
    [
        (LodSetting, "lod", 0x01),
        (DebounceSetting, "debounce", 8),
        (FixLineSetting, "fix_line", 1),
        (RippleSetting, "ripple", 0),
        (LightOffOnMoveSetting, "light_off_on_move", 1),
        (MotionSyncSetting, "motion_sync", 1),
    ],
)
def test_complemented_byte_setting_models_parse_known_addresses(
    setting_type, region_key, value
):
    region = EEPROM_REGIONS[region_key]
    setting = setting_type.from_eeprom_response(
        make_response(region.address, pair(value))
    )
    assert setting.value == value
    assert setting.raw == pair(value)
    assert setting.to_eeprom_data() == pair(value)


def test_lod_keeps_driver_state_code_without_claiming_physical_distance():
    setting = LodSetting.from_bytes(pair(2))
    assert setting.state_code == 2


def test_debounce_exposes_ui_milliseconds():
    setting = DebounceSetting.from_bytes(pair(8))
    assert setting.milliseconds == 8


def test_sleep_time_uses_ten_second_eeprom_units():
    setting = SleepTimeSetting.from_eeprom_response(
        make_response(0xAD, pair(6))
    )
    assert setting.value == 6
    assert setting.seconds == 60


@pytest.mark.parametrize(("value", "expected"), [(0, False), (1, True), (2, None), (0xA5, None)])
def test_motion_sync_interprets_only_boolean_values(value, expected):
    setting = MotionSyncSetting.from_bytes(pair(value))
    assert setting.value == value
    assert setting.enabled is expected


def test_motion_sync_checkbox_builder_matches_boolean_pair():
    assert MotionSyncSetting.from_checkbox(False).raw == pair(0)
    assert MotionSyncSetting.from_checkbox(True).raw == pair(1)


def test_motion_sync_checkbox_builder_rejects_non_boolean_values():
    with pytest.raises(TypeError, match="bool"):
        MotionSyncSetting.from_checkbox(1)


def test_legacy_unknown_ab_name_aliases_motion_sync_model():
    from phantom_control.protocol.device_settings import UnidentifiedABSetting

    assert UnidentifiedABSetting is MotionSyncSetting


def test_complemented_settings_reject_invalid_checksum():
    with pytest.raises(ValueError, match="checksum"):
        DebounceSetting.from_bytes(bytes((8, 0)))


def test_dpi_stage_count_region_is_two_bytes():
    region = EEPROM_REGIONS["dpi_stage_count"]
    assert region.address == 0x02
    assert region.length == 2


@pytest.mark.parametrize(
    ("checked", "raw"),
    [(True, bytes((0x01, 0x54))), (False, bytes((0x02, 0x53)))],
)
def test_lod_ui_checkbox_translation_matches_driver_boolean_mapping(checked, raw):
    setting = LodSetting.from_driver_ui_checkbox(checked)
    assert setting.raw == raw
    assert setting.driver_ui_checkbox is checked


def test_lod_ui_checkbox_translation_rejects_non_boolean_values():
    with pytest.raises(TypeError, match="bool"):
        LodSetting.from_driver_ui_checkbox(1)


def test_lod_unknown_state_does_not_invent_ui_checkbox_value():
    setting = LodSetting.from_bytes(pair(0x7F))
    assert setting.driver_ui_checkbox is None
