import pytest

from phantom_control.protocol.setting_labels import (
    DRIVER_UI_VISIBILITY_KEYS,
    HOST_SETTING_LABELS,
    SETTING_LABELS,
    host_setting_label,
    setting_label,
)


@pytest.mark.parametrize(
    ("key", "ru", "en"),
    [
        ("polling_rate", "Частота опроса", "Polling Rate"),
        ("lod", "LOD", "LOD"),
        ("ripple", "Пульсация", "Ripple control"),
        ("fix_line", "Линия", "Angle snapping"),
        ("dpi_effect", "Подсветка DPI", "DPI Effect"),
        ("sleep_time", "Время спящего режима", "Dormancy time"),
        ("debounce", "Отклик", "Debounce"),
        (
            "light_off_on_move",
            "Отключить подсветку при движении",
            "Turn off light when moving",
        ),
    ],
)
def test_setting_labels_match_driver_xml_resources(key, ru, en):
    assert setting_label(key, "ru") == ru
    assert setting_label(key, "en-US") == en
    assert SETTING_LABELS[key].eeprom_address is not None


def test_unknown_setting_label_is_not_invented():
    with pytest.raises(KeyError, match="Unknown device setting"):
        setting_label("motion_sync", "en")


def test_visibility_keys_are_metadata_not_eeprom_aliases():
    assert DRIVER_UI_VISIBILITY_KEYS["lod"] == "ShowLOD"
    assert DRIVER_UI_VISIBILITY_KEYS["polling_rate"] == "ShowUsbRate"
    assert DRIVER_UI_VISIBILITY_KEYS["motion_sync"] == "ShowMotionSync"


def test_enhance_precision_label_is_host_only_not_device_setting():
    assert host_setting_label("enhance_precision", "ru") == "Улучшить точность указателя"
    assert host_setting_label("enhance_precision", "en-US") == "Improve pointer precision"
    assert HOST_SETTING_LABELS["enhance_precision"].resource_key == "tc_adv_str5"
    assert HOST_SETTING_LABELS["enhance_precision"].eeprom_address is None
    assert "enhance_precision" not in SETTING_LABELS


def test_unknown_host_setting_label_is_not_invented():
    with pytest.raises(KeyError, match="Unknown host setting"):
        host_setting_label("lod", "en")
