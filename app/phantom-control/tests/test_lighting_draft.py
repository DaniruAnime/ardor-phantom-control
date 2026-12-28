from __future__ import annotations

import json

import pytest

from phantom_control.driver_config import DriverLedDefaults
from phantom_control.protocol.eeprom import (
    EepromReadRequest,
    parse_eeprom_read_response,
)
from phantom_control.protocol.lighting_draft import (
    LIGHTING_DRAFT_SCHEMA,
    LightingSettingsDraft,
    build_main_rgb_read_modify_write_plan,
    encode_main_rgb_write_block,
    build_main_rgb_write_request,
)
from phantom_control.protocol.profiles import (
    MainRgbMode,
    MainRgbProfile,
    LogoRgbProfile,
    MAIN_RGB_BRIGHTNESS_CODES_MODE_0,
    MAIN_RGB_BRIGHTNESS_CODES_STANDARD,
    MAIN_RGB_SPEED_CODES_MODE_0,
    MAIN_RGB_SPEED_CODES_STANDARD,
    calculate_eeprom_checksum,
)
from phantom_control.protocol.read_plan import EepromReadPlan
from phantom_control.protocol.reports import calculate_checksum


def test_unknown_lighting_draft_does_not_claim_live_values() -> None:
    draft = LightingSettingsDraft.unknown()
    assert draft.main_mode_code is None
    assert draft.main_color_hex is None
    assert draft.logo_mode_code is None
    assert draft.logo_color_hex is None
    assert draft.source == "unknown-not-read-from-device"
    assert draft.to_dict()["state"] == "local-draft-not-read-from-device"


def test_ledparam_import_maps_ui_mode_and_keeps_logo_unknown() -> None:
    defaults = DriverLedDefaults(mode=3, speed=10, brightness=8, red=255, green=0, blue=255)
    draft = LightingSettingsDraft.from_led_defaults(defaults)
    assert draft.main_mode_code == int(MainRgbMode.MODE_3)
    assert draft.main_mode_label == "Поток"
    assert draft.main_color_hex == "#FF00FF"
    assert draft.main_speed_index == 10
    assert draft.main_brightness_index == 8
    assert draft.logo_mode_code is None
    assert draft.logo_color_hex is None
    assert draft.source == "driver-cfg-ledparam-template"


def test_ledparam_rejects_unknown_ui_mode_and_out_of_range_indexes() -> None:
    with pytest.raises(ValueError, match="mode index"):
        LightingSettingsDraft.from_led_defaults(
            DriverLedDefaults(mode=7, speed=1, brightness=1, red=1, green=2, blue=3)
        )
    with pytest.raises(ValueError, match="speed index"):
        LightingSettingsDraft.from_led_defaults(
            DriverLedDefaults(mode=1, speed=0, brightness=1, red=1, green=2, blue=3)
        )


def test_main_rgb_and_logo_rgb_profiles_are_imported_independently() -> None:
    main_data = bytearray((0x00, 0x11, 0x22, 0x33, 3, 0x5C, 0, 0))
    main_data[6] = calculate_eeprom_checksum(bytes(main_data[:6]))
    main = MainRgbProfile.from_bytes(bytes(main_data))
    # Logo: mode 2, byte +6 = 0xAA (brightness table index 4 -> light 5),
    # byte +8 = 0 (outside valid speed range 1..5 -> unknown).
    logo = LogoRgbProfile.from_bytes(bytes((0xAA, 0xBB, 0xCC, 0, 2, 0x53, 0xAA, 0xD8, 0, 0x55)))

    draft = LightingSettingsDraft.from_profiles(main=main, logo=logo)
    assert draft.main_mode_code == 0
    assert draft.main_color_hex == "#112233"
    assert draft.main_brightness_index == 8
    assert draft.main_speed_index == 2
    assert draft.logo_mode_code == 2
    assert draft.logo_mode_label == "Режим 2 (название не восстановлено)"
    assert draft.logo_color_hex == "#AABBCC"
    assert draft.logo_light_index == 5
    assert draft.logo_speed_index is None


def test_logo_mode4_raw_light_outside_ui_range_stays_unknown() -> None:
    logo = LogoRgbProfile.from_bytes(bytes((1, 2, 3, 0, 4, 0x51, 0x7D, 0xD8, 3, 0x52)))
    draft = LightingSettingsDraft.from_profiles(logo=logo)
    assert draft.logo_mode_code == 4
    assert draft.logo_light_index is None
    assert draft.logo_speed_index == 3


def test_logo_mode4_raw_light_inside_ui_range_is_not_promoted_to_editable_index() -> None:
    # The OEM decoder returns raw byte + 1 for modes 4..5, while the writer
    # always table-encodes an explicitly selected slider index. Do not feed
    # this asymmetric decoded value back as a 1..10 brightness selection.
    logo = LogoRgbProfile.from_bytes(bytes((1, 2, 3, 0, 4, 0x51, 0x04, 0x51, 3, 0x52)))
    assert logo.light_index == 5
    draft = LightingSettingsDraft.from_profiles(logo=logo)
    assert draft.logo_mode_code == 4
    assert draft.logo_light_index is None
    assert draft.logo_speed_index == 3


def test_lighting_draft_json_round_trip_and_schema() -> None:
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#FfB3B1",
        main_brightness_index=4,
        main_speed_index=7,
        logo_mode_code=3,
        logo_color_hex="#8839EF",
        logo_light_index=6,
        logo_speed_index=5,
        source="manual-draft",
    )
    payload = json.loads(draft.to_json())
    assert payload["schema"] == LIGHTING_DRAFT_SCHEMA
    restored = LightingSettingsDraft.from_json(draft.to_json())
    assert restored == draft


def test_lighting_draft_save_and_load(tmp_path) -> None:
    draft = LightingSettingsDraft(main_mode_code=2, main_color_hex="#123456")
    path = draft.save_json(tmp_path / "lighting.json")
    assert path.is_absolute()
    assert LightingSettingsDraft.load_json(path) == draft


def test_lighting_draft_rejects_invalid_colors_modes_and_unknown_fields() -> None:
    with pytest.raises(ValueError, match="#RRGGBB"):
        LightingSettingsDraft(main_color_hex="red")
    with pytest.raises(ValueError, match="Main RGB mode"):
        LightingSettingsDraft(main_mode_code=0xFF)
    with pytest.raises(ValueError, match="Logo RGB mode"):
        LightingSettingsDraft(logo_mode_code=6)

    payload = LightingSettingsDraft.unknown().to_dict()
    payload["main_rgb"]["unsafe_write"] = True
    with pytest.raises(ValueError, match="unknown fields"):
        LightingSettingsDraft.from_dict(payload)


def test_cfg_ini_import_reads_ledparam_as_main_template(tmp_path) -> None:
    ini = tmp_path / "Cfg.ini"
    ini.write_text(
        "[OPT]\nLEDParam=3,10,8,255,0,255\n"
        "[DEV_1]\nSensor=0x3395\nCID=0x2C\nMID=0x04\nDM=1\nDPI=800\nDC=255,0,0\n",
        encoding="utf-8",
    )
    draft = LightingSettingsDraft.from_driver_ini(ini)
    assert draft.main_mode_code == int(MainRgbMode.MODE_3)
    assert draft.main_color_hex == "#FF00FF"
    assert draft.logo_mode_code is None


def test_mode_specific_fields_are_validated() -> None:
    with pytest.raises(ValueError, match="fixed brightness"):
        LightingSettingsDraft(main_mode_code=int(MainRgbMode.MODE_1), main_brightness_index=4)
    with pytest.raises(ValueError, match="between 1 and 5"):
        LightingSettingsDraft(logo_mode_code=4, logo_speed_index=6)


def test_encode_main_rgb_regular_mode_uses_common_lookup_tables() -> None:
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#8839EF",
        main_brightness_index=2,
        main_speed_index=3,
    )

    block = encode_main_rgb_write_block(draft)

    assert block[:6] == bytes((0x01, 0x88, 0x39, 0xEF, 0xE6, 0x4B))
    assert len(block) == 7
    assert block[6] == calculate_eeprom_checksum(block[:6])


def test_encode_main_rgb_mode_zero_uses_its_dedicated_tables() -> None:
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_3),
        main_color_hex="#123456",
        main_brightness_index=8,
        main_speed_index=10,
    )

    block = encode_main_rgb_write_block(draft)

    assert block[:6] == bytes((0x00, 0x12, 0x34, 0x56, 0x03, 0xFC))
    assert block[6] == calculate_eeprom_checksum(block[:6])


def test_encode_main_rgb_steady_mode_uses_fixed_first_brightness() -> None:
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_1),
        main_color_hex="#010203",
        main_brightness_index=None,
        main_speed_index=1,
    )

    block = encode_main_rgb_write_block(draft)

    assert block[0] == int(MainRgbMode.MODE_1)
    assert block[4] == 0xFF
    assert block[5] == 0x2D


def test_encode_main_rgb_off_preserves_existing_values_and_rechecks_checksum() -> None:
    original = bytearray((0x00, 0x88, 0x39, 0xEF, 0xFF, 0x32, 0x00, 0x00))
    original[6] = calculate_eeprom_checksum(bytes(original[:6]))
    current = MainRgbProfile.from_bytes(bytes(original))
    draft = LightingSettingsDraft(main_mode_code=int(MainRgbMode.OFF))

    block = encode_main_rgb_write_block(draft, current_profile=current)

    assert block[:1] == b"\x04"
    assert block[1:6] == current.raw[1:6]
    assert block[6] == calculate_eeprom_checksum(block[:6])
    assert block[6] == (0x51 - sum(current.raw[1:6])) & 0xFF
    assert len(block) == 7  # The writer leaves EEPROM byte 0xA7 untouched.



def test_build_main_rgb_write_request_creates_offline_feature_report() -> None:
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_3),
        main_color_hex="#FF00FF",
        main_brightness_index=8,
        main_speed_index=10,
    )

    request = build_main_rgb_write_request(draft)

    assert request.address == 0x00A0
    assert request.data == bytes.fromhex("00 FF 00 FF 03 FC 58")
    assert request.to_feature_report() == bytes.fromhex(
        "08 07 00 00 A0 07 00 FF 00 FF 03 FC 58 00 00 00 4A"
    )


def test_main_rgb_mode_2_encoder_and_loader_use_standard_speed_table() -> None:
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#123456",
        main_brightness_index=1,
        main_speed_index=1,
    )

    block = encode_main_rgb_write_block(draft)
    profile = MainRgbProfile.from_bytes(block + b"\x00")

    assert block[0] == 0x01
    assert block[5] == 0x2D  # Writer and loader both use the standard table.
    assert profile.ui_mode_index == 2
    assert profile.speed_index == 1


def test_main_rgb_mode_5_encoder_keeps_raw_mode_code_05() -> None:
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_5),
        main_color_hex="#123456",
        main_brightness_index=1,
        main_speed_index=1,
    )

    block = encode_main_rgb_write_block(draft)
    profile = MainRgbProfile.from_bytes(block + b"\x00")

    assert block[0] == 0x05
    assert profile.ui_mode_index == 5
    assert profile.speed_index == 1


def test_build_main_rgb_off_write_request_preserves_current_fields() -> None:
    original = bytearray.fromhex("00 88 39 EF FF 32 00 00")
    original[6] = calculate_eeprom_checksum(bytes(original[:6]))
    current = MainRgbProfile.from_bytes(bytes(original))
    draft = LightingSettingsDraft(main_mode_code=int(MainRgbMode.OFF))

    request = build_main_rgb_write_request(draft, current_profile=current)

    assert request.address == 0x00A0
    assert request.data[:6] == bytes.fromhex("04 88 39 EF FF 32")
    assert request.data[6] == calculate_eeprom_checksum(request.data[:6])
    assert request.length == 7

def test_encode_main_rgb_off_requires_a_valid_current_block() -> None:
    draft = LightingSettingsDraft(main_mode_code=int(MainRgbMode.OFF))
    with pytest.raises(ValueError, match="requires the current"):
        encode_main_rgb_write_block(draft)


def test_encode_main_rgb_requires_complete_active_mode_draft() -> None:
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#123456",
        main_brightness_index=None,
        main_speed_index=2,
    )
    with pytest.raises(ValueError, match="brightness is not selected"):
        encode_main_rgb_write_block(draft)


_ACTIVE_MAIN_RGB_MODES = (
    MainRgbMode.MODE_1,
    MainRgbMode.MODE_2,
    MainRgbMode.MODE_3,
    MainRgbMode.MODE_4,
    MainRgbMode.MODE_5,
    MainRgbMode.MODE_6,
)
_RGB_BOUNDARY_COLORS = (
    "#000000",
    "#FFFFFF",
    "#FF0000",
    "#00FF00",
    "#0000FF",
    "#8839EF",
    "#FFB3B1",
)


def _main_rgb_profile_bytes(
    mode: MainRgbMode = MainRgbMode.MODE_2,
    *,
    rgb: tuple[int, int, int] = (0x12, 0x34, 0x56),
    brightness_index: int = 1,
    speed_index: int = 1,
    reserved: int = 0xA7,
) -> bytes:
    brightness_table = (
        MAIN_RGB_BRIGHTNESS_CODES_MODE_0
        if mode is MainRgbMode.MODE_3
        else MAIN_RGB_BRIGHTNESS_CODES_STANDARD
    )
    speed_table = (
        MAIN_RGB_SPEED_CODES_MODE_0
        if mode is MainRgbMode.MODE_3
        else MAIN_RGB_SPEED_CODES_STANDARD
    )
    data = bytearray((
        int(mode),
        *rgb,
        brightness_table[brightness_index - 1],
        speed_table[speed_index - 1],
    ))
    data.append(calculate_eeprom_checksum(bytes(data)))
    data.append(reserved)
    return bytes(data)


def _make_readback_response(address: int, data: bytes, *, status: int = 0):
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


def test_main_rgb_encoder_decoder_round_trip_all_valid_selector_combinations():
    """Exhaust all allowed mode/brightness/speed selectors across RGB edges."""
    cases = 0
    for mode in _ACTIVE_MAIN_RGB_MODES:
        brightness_indexes = (1,) if mode is MainRgbMode.MODE_1 else range(1, 11)
        for color in _RGB_BOUNDARY_COLORS:
            for brightness_index in brightness_indexes:
                for speed_index in range(1, 11):
                    draft = LightingSettingsDraft(
                        main_mode_code=int(mode),
                        main_color_hex=color,
                        main_brightness_index=brightness_index,
                        main_speed_index=speed_index,
                    )
                    encoded = encode_main_rgb_write_block(draft)
                    profile = MainRgbProfile.from_bytes(encoded + b"\xA7")

                    assert len(encoded) == 7
                    assert encoded[0] == int(mode)
                    assert profile.mode is mode
                    assert profile.ui_mode_index == {
                        MainRgbMode.MODE_1: 1,
                        MainRgbMode.MODE_2: 2,
                        MainRgbMode.MODE_3: 3,
                        MainRgbMode.MODE_4: 4,
                        MainRgbMode.MODE_5: 5,
                        MainRgbMode.MODE_6: 6,
                    }[mode]
                    assert profile.hex_color == color.upper()
                    assert profile.brightness_index == brightness_index
                    assert profile.speed_index == speed_index
                    assert encoded[6] == calculate_eeprom_checksum(encoded[:6])

                    expected_brightness = (
                        MAIN_RGB_BRIGHTNESS_CODES_MODE_0
                        if mode is MainRgbMode.MODE_3
                        else MAIN_RGB_BRIGHTNESS_CODES_STANDARD
                    )[brightness_index - 1]
                    expected_speed = (
                        MAIN_RGB_SPEED_CODES_MODE_0
                        if mode is MainRgbMode.MODE_3
                        else MAIN_RGB_SPEED_CODES_STANDARD
                    )[speed_index - 1]
                    assert encoded[4] == expected_brightness
                    assert encoded[5] == expected_speed
                    cases += 1

    assert cases == 3570


def test_main_rgb_encoder_decoder_round_trip_every_rgb_channel_byte_value():
    """Each channel byte is lossless for every value in the full 0..255 range."""
    for channel in range(3):
        for value in range(256):
            rgb = [0x12, 0x34, 0x56]
            rgb[channel] = value
            color = "#{:02X}{:02X}{:02X}".format(*rgb)
            draft = LightingSettingsDraft(
                main_mode_code=int(MainRgbMode.MODE_2),
                main_color_hex=color,
                main_brightness_index=4,
                main_speed_index=7,
            )
            encoded = encode_main_rgb_write_block(draft)
            profile = MainRgbProfile.from_bytes(encoded + b"\x00")
            assert profile.rgb == tuple(rgb)


def test_main_rgb_full_read_modify_write_plan_preserves_reserved_and_verifies_all_8_bytes():
    current = MainRgbProfile.from_bytes(
        _main_rgb_profile_bytes(
            MainRgbMode.MODE_2,
            rgb=(0x88, 0x39, 0xEF),
            brightness_index=3,
            speed_index=6,
            reserved=0xC7,
        )
    )
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_3),
        main_color_hex="#FFB3B1",
        main_brightness_index=8,
        main_speed_index=10,
    )

    plan = build_main_rgb_read_modify_write_plan(
        draft,
        current_profile=current,
    )

    assert plan.write_request.address == 0x00A0
    assert plan.write_request.length == 7
    assert plan.expected_profile == plan.write_request.data + b"\xC7"
    assert plan.expected_profile[7] == current.reserved
    assert [(item.address, item.length) for item in plan.readback_requests] == [
        (0x009C, 10),
        (0x00A6, 2),
    ]

    first = _make_readback_response(
        0x009C,
        bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6],
    )
    second = _make_readback_response(0x00A6, plan.expected_profile[6:8])
    assessment = plan.assess_readback((first, second))

    assert assessment.matches is True
    assert assessment.checksum_valid is True
    assert assessment.reserved_byte_preserved is True
    assert assessment.verified is True
    assert assessment.first_mismatch_address is None


def test_main_rgb_full_read_modify_write_off_preserves_all_existing_fields():
    current = MainRgbProfile.from_bytes(
        _main_rgb_profile_bytes(
            MainRgbMode.MODE_3,
            rgb=(0x88, 0x39, 0xEF),
            brightness_index=8,
            speed_index=10,
            reserved=0x5A,
        )
    )
    draft = LightingSettingsDraft(main_mode_code=int(MainRgbMode.OFF))

    plan = build_main_rgb_read_modify_write_plan(
        draft,
        current_profile=current,
    )

    assert plan.write_request.data[0] == int(MainRgbMode.OFF)
    assert plan.write_request.data[1:6] == current.raw[1:6]
    assert plan.expected_profile[7] == 0x5A
    assert plan.expected_profile[6] == calculate_eeprom_checksum(
        plan.expected_profile[:6]
    )


def test_main_rgb_full_read_modify_write_readback_detects_reserved_byte_change():
    current = MainRgbProfile.from_bytes(_main_rgb_profile_bytes())
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#010203",
        main_brightness_index=1,
        main_speed_index=1,
    )
    plan = build_main_rgb_read_modify_write_plan(draft, current_profile=current)
    first = _make_readback_response(
        0x009C,
        bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6],
    )
    second = _make_readback_response(
        0x00A6,
        plan.expected_profile[6:7] + bytes((plan.expected_profile[7] ^ 0xFF,)),
    )

    assessment = plan.assess_readback((first, second))

    assert assessment.matches is False
    assert assessment.reserved_byte_preserved is False
    assert assessment.first_mismatch_address == 0x00A7
    assert assessment.verified is False


def test_main_rgb_full_read_modify_write_readback_requires_reserved_byte_coverage():
    current = MainRgbProfile.from_bytes(_main_rgb_profile_bytes())
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#010203",
        main_brightness_index=1,
        main_speed_index=1,
    )
    incomplete_plan = EepromReadPlan(
        region_keys=("main_rgb",),
        requests=(EepromReadRequest(0x00A0, 7),),
        max_chunk_size=10,
    )

    with pytest.raises(ValueError, match="does not cover range.*0x00A7"):
        build_main_rgb_read_modify_write_plan(
            draft,
            current_profile=current,
            read_plan=incomplete_plan,
        )


def test_main_rgb_full_read_modify_write_readback_rejects_gaps_and_conflicts():
    current = MainRgbProfile.from_bytes(_main_rgb_profile_bytes())
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#010203",
        main_brightness_index=1,
        main_speed_index=1,
    )
    plan = build_main_rgb_read_modify_write_plan(draft, current_profile=current)
    first = _make_readback_response(
        0x009C,
        bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6],
    )

    with pytest.raises(ValueError, match="first missing address is 0x00A6"):
        plan.assess_readback((first,))

    conflicting_data = bytearray(first.data)
    conflicting_data[-1] ^= 0xFF  # The canonical 0x009C+10 chunk now disagrees at 0x00A5.
    conflicting = _make_readback_response(0x009C, bytes(conflicting_data))
    with pytest.raises(ValueError, match="conflicting.*0x00A5"):
        plan.assess_readback((first, conflicting))


def test_main_rgb_full_read_modify_write_readback_reports_checksum_mismatch():
    current = MainRgbProfile.from_bytes(_main_rgb_profile_bytes())
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#010203",
        main_brightness_index=1,
        main_speed_index=1,
    )
    plan = build_main_rgb_read_modify_write_plan(draft, current_profile=current)
    first = _make_readback_response(
        0x009C,
        bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6],
    )
    second_data = bytes((plan.expected_profile[6] ^ 0x01, plan.expected_profile[7]))
    second = _make_readback_response(0x00A6, second_data)

    assessment = plan.assess_readback((first, second))

    assert assessment.matches is False
    assert assessment.checksum_valid is False
    assert assessment.first_mismatch_address == 0x00A6


def test_main_rgb_full_read_modify_write_readback_rejects_failed_status():
    current = MainRgbProfile.from_bytes(_main_rgb_profile_bytes())
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#010203",
        main_brightness_index=1,
        main_speed_index=1,
    )
    plan = build_main_rgb_read_modify_write_plan(draft, current_profile=current)
    failed = _make_readback_response(
        0x009C,
        bytes.fromhex("DE AD BE EF") + plan.expected_profile[:6],
        status=1,
    )
    second = _make_readback_response(0x00A6, plan.expected_profile[6:8])

    with pytest.raises(ValueError, match="read-back failed with status 0x01"):
        plan.assess_readback((failed, second))


def test_main_rgb_full_read_modify_write_rejects_noncanonical_ad_hoc_readback():
    current = MainRgbProfile.from_bytes(_main_rgb_profile_bytes())
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#010203",
        main_brightness_index=1,
        main_speed_index=1,
    )
    plan = build_main_rgb_read_modify_write_plan(draft, current_profile=current)
    ad_hoc = _make_readback_response(0x00A0, plan.expected_profile)

    with pytest.raises(ValueError, match="selected canonical request"):
        plan.assess_readback((ad_hoc,))


def test_main_rgb_read_modify_write_inherits_unmodified_fields_from_current_profile():
    current = MainRgbProfile.from_bytes(
        _main_rgb_profile_bytes(
            MainRgbMode.MODE_2,
            rgb=(0x88, 0x39, 0xEF),
            brightness_index=4,
            speed_index=6,
            reserved=0x6B,
        )
    )
    # Only the color is changed. Mode, brightness and speed come from the
    # validated pre-write snapshot instead of being guessed or defaulted.
    draft = LightingSettingsDraft(main_color_hex="#FFB3B1")

    plan = build_main_rgb_read_modify_write_plan(draft, current_profile=current)
    actual = MainRgbProfile.from_bytes(plan.expected_profile)

    assert actual.mode is current.mode
    assert actual.rgb == (0xFF, 0xB3, 0xB1)
    assert actual.brightness_index == current.brightness_index == 4
    assert actual.speed_index == current.speed_index == 6
    assert actual.reserved == current.reserved == 0x6B


def test_main_rgb_read_modify_write_reencodes_inherited_indexes_for_new_mode():
    current = MainRgbProfile.from_bytes(
        _main_rgb_profile_bytes(
            MainRgbMode.MODE_3,
            rgb=(0x11, 0x22, 0x33),
            brightness_index=8,
            speed_index=10,
        )
    )
    draft = LightingSettingsDraft(main_mode_code=int(MainRgbMode.MODE_2))

    plan = build_main_rgb_read_modify_write_plan(draft, current_profile=current)
    actual = MainRgbProfile.from_bytes(plan.expected_profile)

    assert actual.mode is MainRgbMode.MODE_2
    assert actual.rgb == current.rgb
    assert actual.brightness_index == 8
    assert actual.speed_index == 10
    assert actual.brightness_code == MAIN_RGB_BRIGHTNESS_CODES_STANDARD[7]
    assert actual.speed_code == MAIN_RGB_SPEED_CODES_STANDARD[9]


def test_main_rgb_read_modify_write_requires_explicit_indexes_when_current_is_off():
    current = MainRgbProfile.from_bytes(
        _main_rgb_profile_bytes(
            MainRgbMode.OFF,
            rgb=(0x11, 0x22, 0x33),
            brightness_index=1,
            speed_index=1,
        )
    )
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#445566",
    )

    with pytest.raises(ValueError, match="brightness is unknown"):
        build_main_rgb_read_modify_write_plan(draft, current_profile=current)


def test_main_rgb_read_modify_write_respects_explicit_zero_raw_streaming_mode():
    current = MainRgbProfile.from_bytes(
        _main_rgb_profile_bytes(
            MainRgbMode.MODE_2,
            rgb=(0x11, 0x22, 0x33),
            brightness_index=3,
            speed_index=4,
        )
    )
    draft = LightingSettingsDraft(main_mode_code=int(MainRgbMode.MODE_3))

    plan = build_main_rgb_read_modify_write_plan(draft, current_profile=current)
    actual = MainRgbProfile.from_bytes(plan.expected_profile)

    assert actual.mode is MainRgbMode.MODE_3
    assert actual.brightness_index == current.brightness_index == 3
    assert actual.speed_index == current.speed_index == 4
    assert actual.brightness_code == MAIN_RGB_BRIGHTNESS_CODES_MODE_0[2]
    assert actual.speed_code == MAIN_RGB_SPEED_CODES_MODE_0[3]


def test_main_rgb_off_read_modify_write_rejects_unapplied_field_edits():
    current = MainRgbProfile.from_bytes(_main_rgb_profile_bytes())
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.OFF),
        main_color_hex="#AABBCC",
    )

    with pytest.raises(ValueError, match="OFF cannot apply color"):
        build_main_rgb_read_modify_write_plan(draft, current_profile=current)


def test_main_rgb_profile_can_be_assembled_from_canonical_read_chunks():
    expected = _main_rgb_profile_bytes(
        MainRgbMode.MODE_3,
        rgb=(0xFF, 0x00, 0xFF),
        brightness_index=8,
        speed_index=10,
        reserved=0x5C,
    )
    first = _make_readback_response(
        0x009C,
        bytes.fromhex("DE AD BE EF") + expected[:6],
    )
    second = _make_readback_response(0x00A6, expected[6:8])

    profile = MainRgbProfile.from_eeprom_responses((first, second))

    assert profile.raw == expected
    assert profile.hex_color == "#FF00FF"
    assert profile.brightness_index == 8
    assert profile.speed_index == 10
    assert profile.reserved == 0x5C
