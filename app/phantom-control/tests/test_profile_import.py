from __future__ import annotations

from phantom_control.protocol.device_profile import DeviceProfile, ProfileIdentity
from phantom_control.protocol.profile_import import drafts_from_device_profile
from phantom_control.protocol.profiles import calculate_eeprom_checksum


def _pair(value: int) -> bytes:
    return bytes((value, calculate_eeprom_checksum(bytes((value,)))))


def _color(rgb: tuple[int, int, int]) -> bytes:
    return bytes((*rgb, calculate_eeprom_checksum(bytes(rgb))))


def make_complete_profile(*, invalid_first_dpi_color: bool = False) -> DeviceProfile:
    first_color = bytearray(_color((255, 0, 0)))
    if invalid_first_dpi_color:
        first_color[3] ^= 0x01

    regions = {
        "polling_rate": _pair(0x02),  # 500 Hz
        "dpi_stage_count": _pair(2),
        "dpi_selection": _pair(1),
        "lod": _pair(1),
        "dpi_settings": bytes((7, 7, 0, 0, 15, 15, 0, 0)) + bytes(24),
        "dpi_colors": (
            bytes(first_color)
            + _color((0, 255, 0))
            + b"".join(_color((0, 0, 0)) for _ in range(6))
        ),
        "dpi_effect_profile": _pair(0) * 3,
        "logo_rgb": bytes((
            0x88, 0x39, 0xEF,
            calculate_eeprom_checksum(bytes((0x88, 0x39, 0xEF))),
            0x02, calculate_eeprom_checksum(bytes((0x02,))),
            0x32, calculate_eeprom_checksum(bytes((0x32,))),
            0x00, 0x55,
        )),
        "key_matrix": bytes.fromhex("01 01 00 00") * 16,
        "main_rgb": bytes.fromhex("02 88 39 EF FF 32 72 00"),
        "debounce": _pair(10),
        "motion_sync": _pair(1),
        "sleep_time": _pair(3),
        "fix_line": _pair(1),
        "ripple": _pair(0),
        "light_off_on_move": _pair(0),
    }
    return DeviceProfile.from_region_bytes(
        regions,
        identity=ProfileIdentity(
            vendor_id=0x25A7,
            product_id=0xFA7B,
            sensor_id=0x3395,
            cid=None,
            mid=None,
        ),
        source="test-live-capture",
    )


def test_live_profile_import_builds_all_editor_drafts_from_validated_raw_blocks():
    imported = drafts_from_device_profile(make_complete_profile())

    assert imported.available_sections == (
        "DPI",
        "DPI Effect",
        "Подсветка",
        "Кнопки",
        "Сенсор",
    )
    assert len(imported.dpi.stages) == 2
    assert (imported.dpi.stages[0].x_cpi, imported.dpi.stages[0].y_cpi) == (400, 400)
    assert imported.dpi.stages[0].color_hex == "#FF0000"
    assert (imported.dpi.stages[1].x_cpi, imported.dpi.stages[1].y_cpi) == (800, 800)
    assert imported.dpi.stages[1].color_hex == "#00FF00"
    assert imported.dpi.active_stage_index == 1
    assert imported.dpi_effect is not None
    assert (
        imported.dpi_effect.value_0,
        imported.dpi_effect.value_1,
        imported.dpi_effect.value_2,
    ) == (0, 0, 0)

    assert imported.lighting.main_color_hex == "#8839EF"
    assert imported.lighting.logo_color_hex == "#8839EF"
    assert imported.buttons.slots[0].original_hardware_code == 0x00000101
    assert imported.sensor.polling_rate_hz == 500
    assert imported.sensor.lod_eeprom_state == 1
    assert imported.sensor.angle_snap_enabled is True
    assert imported.sensor.ripple_control_enabled is False
    assert imported.sensor.motion_sync_enabled is True
    assert imported.sensor.debounce_ms == 10
    assert imported.sensor.sleep_seconds == 30
    assert imported.sensor.light_off_on_move is False

    assert any("CID/MID не запрашивались" in warning for warning in imported.warnings)
    assert any("KeyMatrix" in warning for warning in imported.warnings)
    assert any("LOD" in warning for warning in imported.warnings)


def test_invalid_dpi_color_prevents_only_dpi_import_and_preserves_other_sections():
    imported = drafts_from_device_profile(
        make_complete_profile(invalid_first_dpi_color=True)
    )

    assert imported.dpi is None
    assert imported.lighting is not None
    assert imported.buttons is not None
    assert imported.sensor is not None
    assert any("checksum" in warning.lower() for warning in imported.warnings)
