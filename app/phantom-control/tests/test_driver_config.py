from pathlib import Path

import pytest

from phantom_control.driver_config import (
    DriverConfigError,
    DriverLedDefaults,
    load_driver_ini,
    parse_driver_ini_text,
)


CFG = """\
[OPT]
Title=Phantom PRO Wireless
VID=0x25A7
PID=0xFA7B
PID2=0xFA7C
EnhancePrecision=0
Debounce=8
LEDParam=3,10,8,255,0,255
Sensor3395Max=26000

[DEV_1]
Sensor=0x3395
CID=0x2C
MID=0x04
ShowLOD=1
ShowRipple=1
DPIH=25
DM=6
DPI=400,800,1600,2400,3200,6400
DC=255,0,0,0,0,255,0,255,0,255,255,0,0,255,255,255,0,255
DEFLEVEL=1
DR=0x1000
KM=12
"""


def test_parse_phantom_pro_device_section_and_dpi_arrays():
    config = parse_driver_ini_text(CFG)
    device = config.find_device(sensor_id=0x3395, cid=0x2C, mid=0x04)

    assert config.options.vendor_id == 0x25A7
    assert config.options.product_id == 0xFA7B
    assert config.options.secondary_product_id == 0xFA7C
    assert config.options.enhance_precision is not None
    assert config.options.enhance_precision.enabled is False
    assert config.options.debounce_default_ms == 8
    assert config.options.sensor3395_ui_max == 26000
    assert config.options.led_defaults == DriverLedDefaults(3, 10, 8, 255, 0, 255)

    assert device.dpi_stage_count == 6
    assert device.dpi_values == (400, 800, 1600, 2400, 3200, 6400)
    assert tuple(color.hex_rgb for color in device.dpi_colors) == (
        "#FF0000",
        "#0000FF",
        "#00FF00",
        "#FFFF00",
        "#00FFFF",
        "#FF00FF",
    )
    assert device.dpi_stage_layout.dpi_h == 25
    assert device.dpi_stage_layout.row_step_px == 54
    assert device.default_level_raw == 1
    assert device.ui_flags["ShowLOD"] is True
    assert device.ui_flags["ShowRipple"] is True
    assert device.ui_flags["ShowMotionSync"] is None
    assert device.options["DR"] == "0x1000"
    assert device.options["KM"] == "12"


def test_driver_config_reads_file(tmp_path: Path):
    path = tmp_path / "Cfg.ini"
    path.write_text(CFG, encoding="utf-8")
    config = load_driver_ini(path)
    assert config.devices[0].section_name == "DEV_1"


def test_dm_must_match_number_of_dpi_values():
    broken = CFG.replace("DM=6", "DM=5")
    with pytest.raises(DriverConfigError, match="DPI contains 6 values, DM declares 5"):
        parse_driver_ini_text(broken)


def test_dc_must_contain_one_rgb_triplet_per_dpi_stage():
    broken = CFG.replace("DC=255,0,0,", "DC=255,0,")
    with pytest.raises(DriverConfigError, match="DC contains"):
        parse_driver_ini_text(broken)


def test_dc_components_must_be_bytes():
    broken = CFG.replace("DC=255,0,0", "DC=256,0,0")
    with pytest.raises(DriverConfigError, match="DC RGB components"):
        parse_driver_ini_text(broken)


def test_dm_cannot_exceed_hardware_eight_dpi_stages():
    broken = CFG.replace("DM=6", "DM=9")
    with pytest.raises(DriverConfigError, match="DM must be in range 1..8"):
        parse_driver_ini_text(broken)


def test_no_device_section_is_rejected():
    with pytest.raises(DriverConfigError, match=r"No \[DEV_n\]"):
        parse_driver_ini_text("[OPT]\nVID=0x25A7\n")


def test_unknown_show_flag_is_not_assumed_hidden():
    config = parse_driver_ini_text(CFG)
    device = config.devices[0]
    assert device.ui_flags["ShowMotionSync"] is None


def test_led_param_requires_exactly_six_values():
    with pytest.raises(DriverConfigError, match="expected 6 values"):
        DriverLedDefaults.parse("3,10,8,255,0")


def test_find_device_rejects_non_unique_or_missing_identity():
    config = parse_driver_ini_text(CFG)
    with pytest.raises(DriverConfigError, match="found 0"):
        config.find_device(sensor_id=0x3395, cid=0x2C, mid=0x03)
