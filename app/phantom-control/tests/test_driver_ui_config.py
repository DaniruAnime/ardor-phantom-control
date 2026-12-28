import pytest

from phantom_control.driver_ui_config import (
    DpiStageUiLayout,
    DriverUiConfig,
    EnhancePrecisionSetting,
    SystemParametersAction,
)


def test_dpi_h_default_matches_driver_ini_parser_default():
    layout = DpiStageUiLayout.from_ini_value(None)
    assert layout.dpi_h == 10
    assert layout.row_height_px == 29
    assert layout.row_gap_px == 10
    assert layout.row_step_px == 39


def test_dpi_h_ini_25_is_vertical_gap_not_sensor_dpi():
    layout = DpiStageUiLayout.from_ini_value("25")
    assert layout.dpi_h == 25
    assert layout.row_height_px == 29
    assert layout.row_gap_px == 25
    assert layout.row_step_px == 54
    assert layout.ROW_WIDTH_PX == 390
    assert layout.ROW_COUNT == 8


def test_dpi_h_accepts_integer_value():
    assert DpiStageUiLayout.from_ini_value(0).row_step_px == 29


@pytest.mark.parametrize("value", [-1, "-1", "abc", "1.5"])
def test_dpi_h_rejects_negative_or_non_decimal_values(value):
    with pytest.raises(ValueError):
        DpiStageUiLayout.from_ini_value(value)


@pytest.mark.parametrize("value", [True, 1.5, object()])
def test_dpi_h_rejects_wrong_types(value):
    with pytest.raises(TypeError):
        DpiStageUiLayout.from_ini_value(value)


def test_enhance_precision_default_matches_driver_ini_parser_default():
    setting = EnhancePrecisionSetting.from_ini_value(None)
    assert setting.enabled is True
    assert setting.mouse_thresholds == (6, 10, 1)
    assert setting.eeprom_address is None
    assert setting.HOST_ONLY is True


def test_enhance_precision_cfg_ini_zero_disables_threshold_triplet():
    setting = EnhancePrecisionSetting.from_ini_value("0")
    assert setting.enabled is False
    assert setting.mouse_thresholds == (0, 0, 0)


def test_enhance_precision_one_enables_threshold_triplet():
    setting = EnhancePrecisionSetting.from_ini_value(1)
    assert setting.enabled is True
    assert setting.mouse_thresholds == (6, 10, 1)


@pytest.mark.parametrize("value", [-1, 2, "true", "", "0x1"])
def test_enhance_precision_rejects_values_other_than_decimal_zero_or_one(value):
    with pytest.raises(ValueError):
        EnhancePrecisionSetting.from_ini_value(value)


@pytest.mark.parametrize("value", [True, 1.0, object()])
def test_enhance_precision_rejects_wrong_types(value):
    with pytest.raises(TypeError):
        EnhancePrecisionSetting.from_ini_value(value)


def test_driver_ui_config_keeps_dpi_layout_and_host_preference_separate():
    config = DriverUiConfig.from_ini_values(dpi_h=25, enhance_precision=0)
    assert config.dpi_stage_layout.row_step_px == 54
    assert config.enhance_precision.enabled is False
    assert config.enhance_precision.eeprom_address is None


def test_win32_spi_identifiers_are_metadata_only():
    assert SystemParametersAction.SPI_GETMOUSE == 0x03
    assert SystemParametersAction.SPI_SETMOUSE == 0x04
    assert SystemParametersAction.SPI_GETMOUSESPEED == 0x70
    assert SystemParametersAction.SPI_SETMOUSESPEED == 0x71
