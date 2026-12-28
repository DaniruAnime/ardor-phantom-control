import pytest

from phantom_control.protocol.profiles import (
    EEPROM_REGIONS,
    DpiColorTable,
    DpiEffectProfile,
    DpiHardwareProfile,
    DpiHardwareStage,
    DpiSelection,
    DpiStageCount,
    KeyMatrixEntry,
    KeyMatrixProfile,
    LogoRgbModeSetting,
    LogoRgbProfile,
    MainRgbMode,
    MainRgbProfile,
    MAIN_RGB_SPEED_CODES_MODE_0,
    MAIN_RGB_SPEED_CODES_STANDARD,
    LedParamDefaults,
    calculate_eeprom_checksum,
)


MAIN_RGB_CAPTURE = bytes.fromhex("02 88 39 EF FF 32 72 00")


def test_parse_known_main_rgb_capture():
    profile = MainRgbProfile.from_bytes(MAIN_RGB_CAPTURE)

    assert profile.mode_code == 0x02
    assert profile.rgb == (0x88, 0x39, 0xEF)
    assert profile.hex_color == "#8839EF"
    # The loader reads byte 4 as brightness and byte 5 as speed.
    assert profile.brightness_code == 0xFF
    assert profile.speed_code == 0x32
    assert profile.ui_mode_index == 1
    # EEPROM mode 0x02 uses the driver's fixed brightness selection 1.
    assert profile.brightness_index == 1
    assert profile.speed_index == 2
    assert profile.mode is MainRgbMode.MODE_1
    assert profile.checksum == 0x72
    assert profile.reserved == 0x00
    assert profile.raw == MAIN_RGB_CAPTURE


def test_main_rgb_requires_exact_block_length():
    with pytest.raises(ValueError, match="8 bytes"):
        MainRgbProfile.from_bytes(MAIN_RGB_CAPTURE[:-1])


def test_main_rgb_rejects_bad_checksum():
    corrupt = bytearray(MAIN_RGB_CAPTURE)
    corrupt[6] ^= 0x01

    with pytest.raises(ValueError, match="checksum"):
        MainRgbProfile.from_bytes(bytes(corrupt))


def test_main_rgb_checksum_helper_matches_capture():
    assert calculate_eeprom_checksum(MAIN_RGB_CAPTURE[:6]) == 0x72


def test_led_param_cfg_default_field_order_and_values():
    defaults = LedParamDefaults.parse("3,10,8,255,0,255")

    assert defaults.mode_index == 3
    assert defaults.speed_index == 10
    assert defaults.brightness_index == 8
    assert defaults.rgb == (255, 0, 255)


def test_led_param_rejects_wrong_number_of_fields():
    with pytest.raises(ValueError, match="exactly 6"):
        LedParamDefaults.parse("3,10,8,255,0")


def test_led_param_rejects_out_of_range_slider_values():
    with pytest.raises(ValueError, match="speed index"):
        LedParamDefaults.parse("3,11,8,255,0,255")


def test_main_rgb_mode_three_uses_alternate_brightness_and_speed_tables():
    # Cfg.ini LEDParam=3,10,8,255,0,255 maps to EEPROM mode 0x00,
    # brightness table[7] == 3 and speed table[9] == 0xFC.
    data = bytes.fromhex("00 FF 00 FF 03 FC 58 00")
    profile = MainRgbProfile.from_bytes(data)

    assert profile.mode is MainRgbMode.MODE_3
    assert profile.ui_mode_index == 3
    assert profile.brightness_index == 8
    assert profile.speed_index == 10


def test_main_rgb_raw_mode_01_uses_standard_speed_table():
    data = bytearray((0x01, 0xFF, 0x11, 0x22, 0xFF, MAIN_RGB_SPEED_CODES_STANDARD[0], 0, 0))
    data[6] = calculate_eeprom_checksum(bytes(data[:6]))
    profile = MainRgbProfile.from_bytes(bytes(data))

    assert profile.ui_mode_index == 2
    assert profile.brightness_index == 1
    assert profile.speed_index == 1


def test_main_rgb_raw_mode_01_does_not_use_streaming_speed_table():
    data = bytearray((0x01, 0xFF, 0x11, 0x22, 0xFF, MAIN_RGB_SPEED_CODES_MODE_0[0], 0, 0))
    data[6] = calculate_eeprom_checksum(bytes(data[:6]))
    profile = MainRgbProfile.from_bytes(bytes(data))

    # The alternate table beginning 0x48 belongs only to raw mode 0x00
    # (Streaming), not raw mode 0x01 (Breathing).
    assert profile.speed_index is None


@pytest.mark.parametrize(
    ("ui_index", "mode", "raw_code"),
    [
        (0, MainRgbMode.OFF, 0x04),
        (1, MainRgbMode.MODE_1, 0x02),
        (2, MainRgbMode.MODE_2, 0x01),
        (3, MainRgbMode.MODE_3, 0x00),
        (4, MainRgbMode.MODE_4, 0x03),
        (5, MainRgbMode.MODE_5, 0x05),
        (6, MainRgbMode.MODE_6, 0x07),
    ],
)
def test_main_rgb_ui_mode_mapping_matches_loader_and_apply_writer(ui_index, mode, raw_code):
    brightness = 0x0A if raw_code == 0x00 else 0xFF
    speed = (
        MAIN_RGB_SPEED_CODES_MODE_0[0]
        if raw_code == 0x00
        else MAIN_RGB_SPEED_CODES_STANDARD[0]
    )
    data = bytearray((raw_code, 0x11, 0x22, 0x33, brightness, speed, 0, 0))
    data[6] = calculate_eeprom_checksum(bytes(data[:6]))
    profile = MainRgbProfile.from_bytes(bytes(data))

    assert int(mode) == raw_code
    assert profile.ui_mode_index == ui_index
    if raw_code == 0x04:
        assert profile.speed_index is None
    else:
        assert profile.speed_index == 1


def test_main_rgb_off_mode_has_no_brightness_or_speed_selection():
    data = bytes((0x04, 0, 0, 0, 0, 0, 0x51, 0))
    profile = MainRgbProfile.from_bytes(data)

    assert profile.mode is MainRgbMode.OFF
    assert profile.ui_mode_index == 0
    assert profile.brightness_index is None
    assert profile.speed_index is None


def test_parse_logo_rgb_uses_distinct_light_and_speed_offsets():
    # EEPROM +6 is the light/brightness code (brightness table 0x5DB590);
    # EEPROM +8 is the raw speed code (1..5). See decoder 0x0040EDF0.
    rgb = bytes((0x11, 0x22, 0x33))
    mode = 0x02
    light = 0x96  # brightness table index 5 -> light_index 6
    speed = 0x03
    data = rgb + bytes((
        calculate_eeprom_checksum(rgb),
        mode,
        (0x55 - mode) & 0xFF,
        light,
        (0x55 - light) & 0xFF,
        speed,
        (0x55 - speed) & 0xFF,
    ))
    profile = LogoRgbProfile.from_bytes(data)

    assert profile.rgb == (0x11, 0x22, 0x33)
    assert profile.hex_color == "#112233"
    assert profile.rgb_check == calculate_eeprom_checksum(rgb)
    assert profile.mode_code == 0x02
    assert profile.mode_complement_valid
    assert profile.light_code == 0x96
    assert profile.light_index == 6
    assert profile.light_complement_valid
    assert profile.speed_code == 0x03
    assert profile.speed_index == 3
    assert profile.speed_complement_valid
    assert profile.complements_valid
    assert profile.raw == data


def test_logo_rgb_preserves_bad_complements_instead_of_rejecting_block():
    data = bytearray(bytes.fromhex("11 22 33 00 02 00 32 00 08 00"))
    profile = LogoRgbProfile.from_bytes(bytes(data))

    assert not profile.rgb_check_valid
    assert not profile.mode_complement_valid
    assert not profile.light_complement_valid
    assert not profile.speed_complement_valid
    assert not profile.complements_valid


def test_logo_rgb_mode4_light_uses_raw_byte_plus_one_like_driver():
    # Decoder 0x0040EDF0 skips the brightness-table lookup for modes 4..5
    # and stores raw byte +6 plus one; byte +8 outside 1..5 is invalid speed.
    data = bytes.fromhex("11 22 33 00 04 51 32 23 08 4D")
    profile = LogoRgbProfile.from_bytes(data)

    assert profile.mode_supported
    assert profile.light_index == 0x32 + 1
    assert profile.speed_index is None


def test_logo_rgb_requires_exact_block_length():
    with pytest.raises(ValueError, match="10 bytes"):
        LogoRgbProfile.from_bytes(bytes(9))


def test_parse_dpi_selection_and_validate_checksum():
    data = bytes((0x02, 0x53))  # 0x55 - 0x02 = 0x53
    profile = DpiSelection.from_bytes(data, stage_count=6)

    assert profile.index == 2
    assert profile.checksum == 0x53
    assert profile.raw == data


def test_dpi_selection_can_be_parsed_without_assuming_stage_count():
    profile = DpiSelection.from_bytes(bytes((0x08, 0x4D)))
    assert profile.index == 8


def test_dpi_selection_rejects_bad_checksum():
    with pytest.raises(ValueError, match="checksum"):
        DpiSelection.from_bytes(bytes((0x02, 0x00)))


def test_dpi_selection_rejects_index_outside_supplied_stage_count():
    with pytest.raises(ValueError, match="outside"):
        DpiSelection.from_bytes(bytes((0x06, 0x4F)), stage_count=6)


def test_dpi_selection_rejects_nonpositive_stage_count():
    with pytest.raises(ValueError, match="positive"):
        DpiSelection.from_bytes(bytes((0x00, 0x55)), stage_count=0)


def test_key_matrix_preserves_sixteen_four_byte_records():
    data = bytes(range(64))
    profile = KeyMatrixProfile.from_bytes(data)

    assert len(profile.records) == 16
    assert len(profile.entries) == 16
    assert profile.records[0] == bytes((0, 1, 2, 3))
    assert profile.records[-1] == bytes((60, 61, 62, 63))
    assert b"".join(profile.records) == data
    assert profile.raw == data
    assert profile.entries[0].index == 0
    assert profile.entries[0].raw_code == 0x03020100
    assert profile.entries[0].hardware_code == 0x03020100
    assert profile.entries[-1].raw_code == 0x3F3E3D3C
    assert profile.entries[-1].hardware_code == 0x3F3E3D3C


def test_key_matrix_entry_decodes_known_static_hardware_code():
    data = bytearray(64)
    data[0:4] = (0x00000101).to_bytes(4, byteorder="little")

    entry = KeyMatrixProfile.from_bytes(bytes(data)).entries[0]
    decoded = entry.decode_action()

    assert decoded.hardware_code == 0x00000101
    assert decoded.kind.value == "static"
    assert (decoded.major_code, decoded.minor_code) == (0x11, 0x01)


def test_live_key_matrix_capture_recognizes_trailing_check_bytes_and_action_codes():
    data = bytes.fromhex("0101005301020052010400500108004C0110004402010052040A03440800004D0700004E02020051020300500000005500000055000000550000005500000055")
    profile = KeyMatrixProfile.from_bytes(data)

    assert len(profile.entries) == 16
    assert all(entry.check_byte_valid for entry in profile.entries)
    assert profile.entries[0].raw_code == 0x53000101
    assert profile.entries[0].action_code == 0x00000101
    assert profile.entries[0].trailing_check_byte == 0x53

    left = profile.entries[0].decode_action()
    assert left.kind.value == "static"
    assert (left.major_code, left.minor_code) == (0x11, 0x01)

    parameterized = profile.entries[6].decode_action()
    assert parameterized.kind.value == "parameterized"
    assert (parameterized.major_code, parameterized.minor_code) == (0xA4, 0x08)
    assert parameterized.parameter == 0x0A03

    disabled = profile.entries[11].decode_action()
    assert profile.entries[11].action_code == 0
    assert disabled.kind.value == "static"
    assert (disabled.major_code, disabled.minor_code) == (0xA2, 0x08)


def test_key_matrix_marks_driver_macro_slots_without_decoding_action():
    data = bytearray(64)
    data[4:8] = bytes.fromhex("06 34 12 00")
    data[4 * 3 : 4 * 4] = bytes.fromhex("01 34 12 00")

    profile = KeyMatrixProfile.from_bytes(bytes(data))

    assert profile.entries[1].raw_code == 0x00123406
    assert profile.entries[1].hardware_code == 0x00123406
    assert profile.entries[1].low_byte == 0x06
    assert profile.entries[1].has_macro_marker is True
    assert profile.entries[1].decode_action().kind.value == "macro"
    assert profile.entries[3].has_macro_marker is False
    assert tuple(entry.index for entry in profile.macro_entries) == (1,)
    assert profile.entries[1].raw == bytes.fromhex("06 34 12 00")


def test_key_matrix_entry_rejects_invalid_index_or_length():
    with pytest.raises(ValueError, match="index"):
        KeyMatrixEntry(index=16, raw=bytes(4))
    with pytest.raises(ValueError, match="4 bytes"):
        KeyMatrixEntry(index=0, raw=bytes(3))


def test_key_matrix_can_be_assembled_from_eeprom_response_chunks():
    data = bytes(range(64))
    profile = KeyMatrixProfile.from_eeprom_responses(
        _make_eeprom_responses(0x60, data)
    )
    assert profile.raw == data
    assert len(profile.entries) == 16


def test_key_matrix_requires_exact_block_length():
    with pytest.raises(ValueError, match="64 bytes"):
        KeyMatrixProfile.from_bytes(bytes(63))


def test_eeprom_region_spans_and_known_evidence():
    assert EEPROM_REGIONS["main_rgb"].address == 0xA0
    assert EEPROM_REGIONS["main_rgb"].length == 8
    assert EEPROM_REGIONS["logo_rgb"].address == 0x54
    assert EEPROM_REGIONS["logo_rgb"].length == 10
    assert EEPROM_REGIONS["key_matrix"].end_address == 0xA0


def test_opaque_region_keeps_bytes_without_interpreting_them():
    region = EEPROM_REGIONS["dpi_settings"]
    block = region.parse_opaque(bytes(range(region.length)))

    assert block.address == 0x0C
    assert block.data == bytes(range(0x20))


def test_opaque_region_rejects_wrong_length():
    region = EEPROM_REGIONS["dpi_colors"]
    with pytest.raises(ValueError, match="requires 32 bytes"):
        region.parse_opaque(bytes(31))


def test_region_rejects_address_wrap():
    from phantom_control.protocol.profiles import EepromRegion

    with pytest.raises(ValueError, match="exceeds"):
        EepromRegion("bad", 0xFFFF, 2, "test")


def _make_eeprom_response(address: int, data: bytes, status: int = 0):
    from phantom_control.protocol.eeprom import EepromReadResponse
    from phantom_control.protocol.reports import VendorResponse

    vendor = VendorResponse(
        report_id=0x09,
        command_id=0x08,
        payload=bytes((status, (address >> 8) & 0xFF, address & 0xFF, len(data)))
        + data
        + bytes(10 - len(data)),
        checksum=0,
    )
    return EepromReadResponse(
        status=status,
        address=address,
        length=len(data),
        data=data,
        padding=b"",
        checksum=0,
        vendor_response=vendor,
    )


def _make_eeprom_responses(address: int, data: bytes, chunk_size: int = 10):
    return [
        _make_eeprom_response(address + offset, data[offset : offset + chunk_size])
        for offset in range(0, len(data), chunk_size)
    ]


def test_main_rgb_can_be_built_from_correlated_eeprom_response():
    profile = MainRgbProfile.from_eeprom_response(
        _make_eeprom_response(0xA0, MAIN_RGB_CAPTURE)
    )
    assert profile.hex_color == "#8839EF"


def test_main_rgb_rejects_response_from_wrong_address():
    with pytest.raises(ValueError, match="address mismatch"):
        MainRgbProfile.from_eeprom_response(
            _make_eeprom_response(0x54, MAIN_RGB_CAPTURE)
        )


def test_logo_rgb_can_be_built_from_correlated_eeprom_response():
    data = bytes.fromhex("11 22 33 A4 02 B5 04 C6 07 D8")
    profile = LogoRgbProfile.from_eeprom_response(
        _make_eeprom_response(0x54, data)
    )
    assert profile.hex_color == "#112233"


def test_logo_rgb_rejects_nonzero_eeprom_status():
    data = bytes.fromhex("11 22 33 A4 02 B5 04 C6 07 D8")
    with pytest.raises(ValueError, match="status"):
        LogoRgbProfile.from_eeprom_response(
            _make_eeprom_response(0x54, data, status=1)
        )


def test_dpi_selection_can_be_built_from_correlated_response():
    profile = DpiSelection.from_eeprom_response(
        _make_eeprom_response(0x04, bytes((0x02, 0x53))),
        stage_count=6,
    )
    assert profile.index == 2


def test_dpi_selection_rejects_wrong_response_address():
    with pytest.raises(ValueError, match="address mismatch"):
        DpiSelection.from_eeprom_response(
            _make_eeprom_response(0x00, bytes((0x02, 0x53)))
        )


def test_dpi_stage_count_is_two_byte_value_and_complement_at_0x02():
    response = _make_eeprom_response(0x02, bytes((0x06, 0x4F)))
    profile = DpiStageCount.from_eeprom_response(response)
    assert profile.count == 6
    assert profile.checksum == 0x4F
    assert profile.raw == bytes((0x06, 0x4F))


def test_dpi_stage_count_rejects_bad_complement():
    with pytest.raises(ValueError, match="checksum"):
        DpiStageCount.from_bytes(bytes((0x06, 0x00)))


def test_dpi_stage_count_rejects_more_than_eight_hardware_slots():
    with pytest.raises(ValueError, match="exceeds the 8 hardware slots"):
        DpiStageCount.from_bytes(bytes((0x09, 0x4C)))


def test_dpi_hardware_stage_decodes_packed_x_y_fields_for_3395():
    # x=7 -> 400 DPI; y=15 -> 800 DPI; both mode low bits request x2.
    stage = DpiHardwareStage.from_bytes(bytes((7, 15, 0x11, 0xA5)))

    assert stage.x_raw == 7
    assert stage.y_raw == 15
    assert stage.x_mode == 1
    assert stage.y_mode == 1
    assert stage.crc_byte == 0xA5  # preserved; its validation is not established
    assert stage.dpi_x(0x3395) == 800
    assert stage.dpi_y(0x3395) == 1600


def test_dpi_hardware_stage_decodes_upper_raw_bits_from_packed_byte():
    stage = DpiHardwareStage.from_bytes(bytes((7, 8, 0xCC, 0x00)))

    assert stage.x_raw == 0x307
    assert stage.y_raw == 0x308
    assert stage.dpi_x(0x3395) == (0x307 + 1) * 50
    assert stage.dpi_y(0x3395) == (0x308 + 1) * 50


def test_dpi_hardware_stage_rejects_unknown_sensor_conversion():
    stage = DpiHardwareStage.from_bytes(bytes((7, 7, 0, 0)))
    with pytest.raises(NotImplementedError, match="not implemented"):
        stage.dpi_x(0x3335)


def test_dpi_hardware_profile_parses_only_active_records_and_preserves_rest():
    data = bytes((7, 7, 0x00, 0xA1)) * 2 + bytes(range(24))
    profile = DpiHardwareProfile.from_bytes(data, stage_count=2)

    assert len(profile.stages) == 2
    assert profile.stage_count == 2
    assert profile.stages[0].dpi_x(0x3395) == 400
    assert profile.stages[0].dpi_y(0x3395) == 400
    assert len(profile.unused_records) == 6
    assert b"".join(profile.unused_records) == data[8:]
    assert profile.raw == data


def test_dpi_hardware_profile_requires_exact_32_byte_block():
    with pytest.raises(ValueError, match="exactly 32 bytes"):
        DpiHardwareProfile.from_bytes(bytes(31), stage_count=1)


def test_dpi_hardware_profile_checks_stage_count_bounds():
    with pytest.raises(ValueError, match="between 0 and 8"):
        DpiHardwareProfile.from_bytes(bytes(32), stage_count=9)


def test_dpi_hardware_profile_can_be_built_from_correlated_response():
    data = bytes((7, 7, 0x00, 0x00)) * 8
    profile = DpiHardwareProfile.from_eeprom_responses(
        _make_eeprom_responses(0x0C, data),
        stage_count=6,
    )
    assert len(profile.stages) == 6


def test_dpi_color_table_parses_eight_rgb_checksum_records():
    colors = ((0xFF, 0x00, 0x00), (0x00, 0x00, 0xFF)) + ((0, 0, 0),) * 6
    records = tuple(
        bytes(rgb) + bytes((calculate_eeprom_checksum(bytes(rgb)),))
        for rgb in colors
    )
    data = b"".join(records)
    table = DpiColorTable.from_bytes(data)

    assert len(table.colors) == 8
    assert table.colors[0].rgb == (255, 0, 0)
    assert table.colors[1].rgb == (0, 0, 255)
    assert all(color.checksum_valid for color in table.colors)
    assert table.raw == data


def test_dpi_color_table_preserves_invalid_checksum_without_guessing_repair():
    data = bytearray(32)
    data[:4] = bytes((0xFF, 0x00, 0x00, 0x00))
    table = DpiColorTable.from_bytes(bytes(data))

    assert not table.colors[0].checksum_valid
    assert table.colors[0].checksum == 0x00
    assert table.raw[:4] == bytes((0xFF, 0x00, 0x00, 0x00))


def test_dpi_color_table_can_be_built_from_correlated_response():
    data = bytes(32)
    table = DpiColorTable.from_eeprom_responses(
        _make_eeprom_responses(0x2C, data)
    )
    assert len(table.colors) == 8


def test_dpi_block_assembly_rejects_missing_or_out_of_order_chunks():
    data = bytes(32)
    chunks = _make_eeprom_responses(0x0C, data)

    with pytest.raises(ValueError, match="address mismatch"):
        DpiHardwareProfile.from_eeprom_responses(
            [chunks[0], chunks[2], chunks[1], chunks[3]],
            stage_count=6,
        )

    color_chunks = _make_eeprom_responses(0x2C, data)
    with pytest.raises(ValueError, match="Incomplete"):
        DpiColorTable.from_eeprom_responses(color_chunks[:2])


def test_dpi_color_table_rejects_wrong_length():
    with pytest.raises(ValueError, match="exactly 32 bytes"):
        DpiColorTable.from_bytes(bytes(31))


@pytest.mark.parametrize(
    ("mode", "ru_label", "en_label"),
    [
        (MainRgbMode.MODE_1, "Стабильная", "Steady"),
        (MainRgbMode.MODE_2, "Дыхание", "Breathing"),
        (MainRgbMode.MODE_3, "Поток", "Streaming"),
        (MainRgbMode.MODE_4, "Неон", "Neon"),
        (MainRgbMode.MODE_5, "Бег", "Single color flow"),
        (MainRgbMode.MODE_6, "Цветное дыхание", "Colorful breathing"),
        (MainRgbMode.OFF, "Выкл.", "OFF"),
    ],
)
def test_main_rgb_modes_have_exact_localized_resource_labels(mode, ru_label, en_label):
    assert mode.localized_label("ru-RU") == ru_label
    assert mode.localized_label("en-US") == en_label


def test_main_rgb_mode_rejects_unknown_locale():
    with pytest.raises(ValueError, match="Unsupported locale"):
        MainRgbMode.MODE_1.localized_label("de")


def test_logo_rgb_mode_overlay_is_same_bytes_as_profile_offsets_four_and_five():
    data = bytes.fromhex("11 22 33 A4 00 55 04 51 07 4E")
    profile = LogoRgbProfile.from_bytes(data)
    overlay = profile.mode_state

    assert profile.is_off is True
    assert overlay == LogoRgbModeSetting.from_bytes(bytes.fromhex("00 55"))
    assert overlay.is_off is True
    assert overlay.complement_valid is True
    assert overlay.mode_supported is False


def test_logo_rgb_mode_overlay_accepts_supported_raw_modes_without_labels():
    overlay = LogoRgbModeSetting.from_bytes(bytes((3, 0x52)))
    assert overlay.mode_code == 3
    assert overlay.mode_supported is True
    assert overlay.is_off is False
    assert overlay.complement_valid is True


def test_logo_rgb_mode_overlay_requires_two_bytes():
    with pytest.raises(ValueError, match="exactly 2 bytes"):
        LogoRgbModeSetting.from_bytes(b"\x00")


def test_dpi_effect_region_is_six_bytes_not_the_broader_profile_label_span():
    assert EEPROM_REGIONS["dpi_effect_profile"].address == 0x4C
    assert EEPROM_REGIONS["dpi_effect_profile"].length == 6
    assert EEPROM_REGIONS["dpi_effect_profile"].end_address == 0x52


def test_dpi_effect_profile_parses_three_complement_pairs():
    raw = bytes((0x02, 0x53, 0x80, 0xD5, 0x08, 0x4D))
    effect = DpiEffectProfile.from_bytes(raw)

    assert (effect.value_0, effect.value_1, effect.value_2) == (2, 0x80, 8)
    assert effect.complement_validity == (True, True, True)
    assert effect.effect_mode_label == "Дыхание"
    assert effect.light_index == 5
    assert effect.speed_code == 8
    assert effect.raw == raw
    assert len(effect.raw) == 6


def test_dpi_effect_profile_can_parse_a_correlated_six_byte_read_response():
    raw = bytes((0x01, 0x54, 0x02, 0x53, 0x03, 0x52))
    effect = DpiEffectProfile.from_eeprom_response(
        _make_eeprom_response(0x4C, raw)
    )
    assert effect.raw == raw


def test_dpi_effect_profile_requires_exact_six_byte_read():
    with pytest.raises(ValueError, match="exactly 6 bytes"):
        DpiEffectProfile.from_bytes(bytes(8))
