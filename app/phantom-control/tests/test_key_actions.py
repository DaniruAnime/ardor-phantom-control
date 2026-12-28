import pytest

from phantom_control.protocol.key_actions import (
    DriverIniKeyAction,
    KeyActionDecodeKind,
    decode_hardware_key_code,
    encode_static_key_action,
)


@pytest.mark.parametrize(
    ("major", "minor", "hardware"),
    [
        (0x11, 0x01, 0x00000101),
        (0x12, 0x01, 0x00000401),
        (0x13, 0x01, 0x00000201),
        (0x14, 0x01, 0x00001001),
        (0x15, 0x01, 0x00000801),
        (0x16, 0x01, 0x00023204),
        (0x17, 0x01, 0x00033204),
        (0xA2, 0x08, 0x00000000),
        (0xA7, 0x08, 0x00000008),
        (0xA8, 0x08, 0x00000202),
        (0xA9, 0x08, 0x00000302),
        (0xAA, 0x08, 0x00000102),
        (0xAC, 0x08, 0x00000007),
        (0xB0, 0x08, 0x00000009),
    ],
)
def test_static_forward_key_action_mappings(major, minor, hardware):
    assert encode_static_key_action(major, minor) == hardware


@pytest.mark.parametrize(
    ("hardware", "major", "minor"),
    [
        (0x00000000, 0xA2, 0x08),
        (0x00000007, 0xAC, 0x08),
        (0x00000008, 0xA7, 0x08),
        (0x00000009, 0xB0, 0x08),
        (0x00000101, 0x11, 0x01),
        (0x00000102, 0xAA, 0x08),
        (0x00000201, 0x13, 0x01),
        (0x00000202, 0xA8, 0x08),
        (0x00000302, 0xA9, 0x08),
        (0x00000401, 0x12, 0x01),
        (0x00000801, 0x15, 0x01),
        (0x00001001, 0x14, 0x01),
        (0x00033204, 0x17, 0x01),
    ],
)
def test_static_reverse_key_action_mappings(hardware, major, minor):
    decoded = decode_hardware_key_code(hardware)
    assert decoded.kind is KeyActionDecodeKind.STATIC
    assert decoded.major_code == major
    assert decoded.minor_code == minor


def test_hardware_code_with_low_byte_06_uses_macro_path():
    decoded = decode_hardware_key_code(0x00123406)
    assert decoded.kind is KeyActionDecodeKind.MACRO
    assert decoded.minor_code == 0x05


def test_hardware_code_with_low_byte_04_is_parameterized_a4_action():
    decoded = decode_hardware_key_code(0x00023204)
    assert decoded.kind is KeyActionDecodeKind.PARAMETERIZED
    assert (decoded.major_code, decoded.minor_code) == (0xA4, 0x08)
    assert decoded.parameter == 0x3202


def test_hardware_code_with_low_byte_0a_requires_device_context():
    decoded = decode_hardware_key_code(0x0000010A)
    assert decoded.kind is KeyActionDecodeKind.CONTEXT_REQUIRED
    assert (decoded.major_code, decoded.minor_code) == (0xA6, 0x08)


def test_hardware_code_05_requires_per_entry_context():
    decoded = decode_hardware_key_code(0x05)
    assert decoded.kind is KeyActionDecodeKind.CONTEXT_REQUIRED


def test_unknown_hardware_code_is_not_guessed():
    decoded = decode_hardware_key_code(0xDEADBEEF)
    assert decoded.kind is KeyActionDecodeKind.UNSUPPORTED
    assert decoded.major_code is None


def test_minor_2_3_4_have_same_fixed_forward_code():
    assert encode_static_key_action(0x123456, 0x02) == 0x05
    assert encode_static_key_action(0x123456, 0x03) == 0x05
    assert encode_static_key_action(0x123456, 0x04) == 0x05


def test_unimplemented_dynamic_forward_action_returns_none():
    assert encode_static_key_action(0xA4, 0x08) is None
    assert encode_static_key_action(0xA6, 0x08) is None
    assert encode_static_key_action(0x00, 0x05) is None
    assert encode_static_key_action(0x00, 0x0A) is None
    assert encode_static_key_action(0x00, 0x0B) is None


def test_converter_arguments_are_range_checked():
    with pytest.raises(ValueError, match="24 bits"):
        encode_static_key_action(0x1000000, 1)
    with pytest.raises(ValueError, match="8 bits"):
        encode_static_key_action(0, 0x100)
    with pytest.raises(ValueError, match="32 bits"):
        decode_hardware_key_code(0x100000000)


@pytest.mark.parametrize(
    ("ini_value", "hardware_code"),
    [
        ("0x01,0x11,0x00,0x01", 0x00000101),
        ("0x01,0x13,0x00,0x02", 0x00000201),
        ("0x01,0x12,0x00,0x03", 0x00000401),
        ("0x01,0x14,0x00,0x05", 0x00001001),
        ("0x01,0x15,0x00,0x04", 0x00000801),
        ("0x08,0xAA,0x00,0x06", 0x00000102),
        ("0x08,0xA2,0x00,0x07", 0x00000000),
        ("0x08,0xA2,0x00,0x08", 0x00000000),
        ("0x08,0xA2,0x00,0x09", 0x00000000),
        ("0x08,0xA2,0x00,0x0A", 0x00000000),
    ],
)
def test_factory_cfg_ini_entries_convert_to_expected_hardware_codes(ini_value, hardware_code):
    action = DriverIniKeyAction.parse(ini_value)
    assert action.to_hardware_code() == hardware_code


def test_driver_ini_tuple_fields_follow_loader_layout():
    action = DriverIniKeyAction.parse("0x08,0xA4,0x00000A03,0x06")
    assert action.minor_code == 0x08
    assert action.major_code == 0xA4
    assert action.config_argument == 0x0A03
    assert action.entry_index == 6
    # A4/08 uses an additional field and cannot be statically encoded here.
    assert action.to_hardware_code() is None


def test_driver_ini_parser_rejects_wrong_field_count_and_invalid_values():
    with pytest.raises(ValueError, match="four integers"):
        DriverIniKeyAction.parse("0x01,0x11,0x00")
    with pytest.raises(ValueError, match="invalid integer"):
        DriverIniKeyAction.parse("0x01,not-a-number,0x00,0x01")


def test_driver_ini_parser_checks_field_ranges():
    with pytest.raises(ValueError, match="8 bits"):
        DriverIniKeyAction.parse("0x100,0x11,0,1")
    with pytest.raises(ValueError, match="24 bits"):
        DriverIniKeyAction.parse("1,0x1000000,0,1")


def test_localized_labels_for_confirmed_runtime_descriptors():
    from phantom_control.protocol.key_labels import label_for_descriptor

    expected = {
        (0x11, 0x01): ("tc_click", "Левая клавиша", "Left button"),
        (0x13, 0x01): ("tc_menu", "Правая клавиша", "Right button"),
        (0x12, 0x01): ("tc_middle", "Средняя клавиша", "Middle button"),
        (0x14, 0x01): ("tc_forward", 'Кнопка "Вперед"', "Forward"),
        (0x15, 0x01): ("tc_back", 'Кнопка "Назад"', "Back"),
        (0xA1, 0x02): ("tc_combokey", "Назначение клавиш", "Key combination"),
        (0xA2, 0x08): ("tc_key_off", "Отключить", "Disable"),
        (0xA4, 0x08): ("tc_three", "Тройной клик", "Three click"),
        (0xA7, 0x08): ("tc_fire", 'Кнопка "Огонь"', "Fire key"),
        (0xA8, 0x08): ("tc_dpiadd", "DPI +", "DPI +"),
        (0xA9, 0x08): ("tc_dpisub", "DPI -", "DPI -"),
        (0xAA, 0x08): ("tc_dpiloop", "Цикл DPI", "DPI Loop"),
        (0xAC, 0x08): (
            "tc_reportsw", "Переключение частоты опроса", "Polling rate switch"
        ),
        (0xB0, 0x08): (
            "tc_prosw", "Переключение профилей", "Profile Switch"
        ),
    }
    for descriptor, values in expected.items():
        label = label_for_descriptor(*descriptor)
        assert label is not None
        assert (label.resource_key, label.russian, label.english) == values


def test_macro_decode_has_only_generic_macro_label():
    from phantom_control.protocol.key_labels import label_for_decoded_action

    decoded = decode_hardware_key_code(0x12345606)
    label = label_for_decoded_action(decoded)
    assert label is not None
    assert label.resource_key == "tc_mac_def"
    assert label.display_name("ru-RU") == "Макрос"
    assert label.display_name("en-US") == "Macro"


def test_parameterized_three_click_action_has_label_and_keeps_parameter():
    from phantom_control.protocol.key_labels import label_for_decoded_action

    decoded = decode_hardware_key_code(0x00023204)
    label = label_for_decoded_action(decoded)
    assert label is not None
    assert label.resource_key == "tc_three"
    assert decoded.parameter == 0x3202


def test_ambiguous_combo_key_hardware_code_is_not_given_guessed_label():
    from phantom_control.protocol.key_labels import label_for_decoded_action

    decoded = decode_hardware_key_code(0x00000005)
    assert decoded.kind is KeyActionDecodeKind.CONTEXT_REQUIRED
    assert label_for_decoded_action(decoded) is None


def test_unverified_ui_actions_are_not_given_labels():
    from phantom_control.protocol.key_labels import label_for_descriptor

    # The UI resource names exist, but these exact descriptor-to-label links
    # have not yet been established in the menu-building code.
    assert label_for_descriptor(0xA6, 0x08) is None
    assert label_for_descriptor(0xAE, 0x08) is None
    assert label_for_descriptor(0x16, 0x01) is None


def test_action_label_rejects_unsupported_language():
    from phantom_control.protocol.key_labels import label_for_descriptor

    label = label_for_descriptor(0x11, 0x01)
    assert label is not None
    with pytest.raises(ValueError, match="language"):
        label.display_name("pl")
