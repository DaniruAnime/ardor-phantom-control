from __future__ import annotations

import json

import pytest

from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
from phantom_control.protocol.dpi_draft import DpiSettingsDraft
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft
from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.local_profile import (
    DEVICE_METADATA,
    LOCAL_PROFILE_SCHEMA,
    LOCAL_PROFILE_VERSION,
    LocalConfigurationProfile,
)
from phantom_control.protocol.sensor_draft import SensorSettingsDraft


def make_profile() -> LocalConfigurationProfile:
    dpi = DpiSettingsDraft.factory_template()
    lighting = LightingSettingsDraft(
        main_mode_code=2,
        main_color_hex="#8839EF",
        main_brightness_index=1,
        main_speed_index=3,
        logo_mode_code=1,
        logo_color_hex="#123456",
        logo_speed_index=4,
        source="manual-draft",
    )
    buttons = ButtonSettingsDraft.unknown().assign(0, 0x00000101).assign(7, 0x00000801)
    sensor = SensorSettingsDraft(
        polling_rate_hz=1000,
        lod_eeprom_state=2,
        angle_snap_enabled=False,
        ripple_control_enabled=True,
        motion_sync_enabled=None,
        debounce_ms=8,
        sleep_seconds=600,
        light_off_on_move=False,
    )
    return LocalConfigurationProfile(
        name="Competitive",
        description="Test profile; local only",
        dpi=dpi,
        lighting=lighting,
        buttons=buttons,
        sensor=sensor,
        dpi_effect=DpiEffectSettingsDraft(1, 2, 3),
    )


def test_local_profile_round_trip_preserves_all_sections() -> None:
    profile = make_profile()
    restored = LocalConfigurationProfile.from_json(profile.to_json())
    assert restored == profile
    assert restored.buttons.slots[0].proposed_hardware_code == 0x101
    assert restored.sensor.motion_sync_enabled is None
    assert restored.lighting.main_color_hex == "#8839EF"
    assert restored.dpi.stages[0].x_cpi == 400
    assert (
        restored.dpi_effect.value_0,
        restored.dpi_effect.value_1,
        restored.dpi_effect.value_2,
    ) == (1, 2, 3)


def test_profile_declares_local_not_applied_state() -> None:
    payload = make_profile().to_dict()
    assert payload["state"] == "local-draft-not-applied"
    assert payload["schema"] == LOCAL_PROFILE_SCHEMA
    assert payload["version"] == LOCAL_PROFILE_VERSION


def test_profile_contains_phantom_pro_identity() -> None:
    assert make_profile().to_dict()["device"] == DEVICE_METADATA


def test_profile_save_load_round_trip_is_atomic_json(tmp_path) -> None:
    path = tmp_path / "subdir" / "profile.phantom.json"
    profile = make_profile()
    returned = profile.save_json(path)
    assert returned == path.resolve()
    assert LocalConfigurationProfile.load_json(path) == profile
    assert json.loads(path.read_text(encoding="utf-8"))["schema"] == LOCAL_PROFILE_SCHEMA
    assert list(path.parent.glob("*.tmp")) == []


def test_profile_accepts_secondary_phantom_pro_product_id() -> None:
    payload = make_profile().to_dict()
    payload["device"]["pid"] = "FA7C"
    restored = LocalConfigurationProfile.from_dict(payload)
    assert restored == make_profile()
    # Exports use the canonical primary PID while imports accept both OEM IDs.
    assert restored.to_dict()["device"]["pid"] == "FA7B"


def test_profile_rejects_wrong_device_identity() -> None:
    payload = make_profile().to_dict()
    payload["device"]["pid"] = "FA7D"
    with pytest.raises(ValueError, match="identity"):
        LocalConfigurationProfile.from_dict(payload)


@pytest.mark.parametrize("state", ["applied", "device-capture", None])
def test_profile_rejects_non_local_state(state) -> None:
    payload = make_profile().to_dict()
    payload["state"] = state
    with pytest.raises(ValueError, match="local-draft-not-applied"):
        LocalConfigurationProfile.from_dict(payload)


def test_profile_rejects_unknown_top_level_keys() -> None:
    payload = make_profile().to_dict()
    payload["hid_write"] = True
    with pytest.raises(ValueError, match="unknown top-level"):
        LocalConfigurationProfile.from_dict(payload)


def test_profile_rejects_incomplete_sections() -> None:
    payload = make_profile().to_dict()
    del payload["sections"]["sensor"]
    with pytest.raises(ValueError, match="sections"):
        LocalConfigurationProfile.from_dict(payload)


def test_profile_rejects_wrong_nested_schema() -> None:
    payload = make_profile().to_dict()
    payload["sections"]["dpi"]["schema"] = "wrong"
    with pytest.raises(ValueError, match="DPI draft schema"):
        LocalConfigurationProfile.from_dict(payload)


def test_profile_rejects_invalid_name_and_description() -> None:
    profile = make_profile()
    with pytest.raises(ValueError, match="name"):
        LocalConfigurationProfile("   ", profile.dpi, profile.lighting, profile.buttons, profile.sensor)
    with pytest.raises(ValueError, match="description"):
        LocalConfigurationProfile("Name", profile.dpi, profile.lighting, profile.buttons, profile.sensor, "x" * 513)


def test_profile_rejects_invalid_json() -> None:
    with pytest.raises(ValueError, match="invalid local profile JSON"):
        LocalConfigurationProfile.from_json("{")


def test_profile_rejects_file_over_size_limit(tmp_path) -> None:
    path = tmp_path / "large.json"
    path.write_text(" " * (2 * 1024 * 1024 + 1), encoding="utf-8")
    with pytest.raises(ValueError, match="2 MiB"):
        LocalConfigurationProfile.load_json(path)


def test_profile_empty_template_does_not_claim_live_sensor_or_button_values() -> None:
    profile = LocalConfigurationProfile.empty_template()
    assert profile.dpi.source == "factory-cfg-template"
    assert profile.buttons.has_unknown_original_values
    assert profile.sensor.polling_rate_hz is None
    assert profile.sensor.lod_eeprom_state is None
    assert profile.lighting.main_mode_code is None
    assert profile.dpi_effect.selected is False


def test_profile_loader_accepts_legacy_four_section_profiles() -> None:
    payload = make_profile().to_dict()
    del payload["sections"]["dpi_effect"]

    restored = LocalConfigurationProfile.from_dict(payload)

    assert restored.dpi_effect == DpiEffectSettingsDraft.unknown()
