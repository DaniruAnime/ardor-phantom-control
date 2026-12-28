from __future__ import annotations

import json

import pytest

from phantom_control.protocol.sensor_draft import SensorSettingsDraft


def test_empty_draft_marks_every_setting_unknown() -> None:
    draft = SensorSettingsDraft()
    assert all(value is None for value in draft.to_dict()["settings"].values())


def test_draft_json_round_trip_preserves_values_and_unknowns() -> None:
    draft = SensorSettingsDraft(
        polling_rate_hz=1000,
        lod_eeprom_state=2,
        angle_snap_enabled=False,
        ripple_control_enabled=True,
        motion_sync_enabled=None,
        debounce_ms=8,
        sleep_seconds=600,
        light_off_on_move=False,
    )
    restored = SensorSettingsDraft.from_json(draft.to_json())
    assert restored == draft


def test_draft_json_has_explicit_local_only_source() -> None:
    payload = json.loads(SensorSettingsDraft().to_json())
    assert payload["schema"] == "phantom-control-sensor-draft"
    assert payload["source"] == "local-draft-not-read-from-device"
    assert payload["device"]["vid"] == "25A7"
    assert payload["device"]["pid"] == "FA7B"


@pytest.mark.parametrize("rate", [125, 250, 500, 1000])
def test_supported_polling_rates(rate: int) -> None:
    assert SensorSettingsDraft(polling_rate_hz=rate).polling_rate_hz == rate


@pytest.mark.parametrize("rate", [0, 100, 2000, True, "1000"])
def test_invalid_polling_rate_is_rejected(rate) -> None:
    with pytest.raises((TypeError, ValueError)):
        SensorSettingsDraft(polling_rate_hz=rate)


@pytest.mark.parametrize("state", [1, 2])
def test_lod_state_codes_are_preserved(state: int) -> None:
    assert SensorSettingsDraft(lod_eeprom_state=state).lod_eeprom_state == state


def test_invalid_lod_state_is_rejected() -> None:
    with pytest.raises(ValueError):
        SensorSettingsDraft(lod_eeprom_state=0)


def test_debounce_limits_are_validated() -> None:
    assert SensorSettingsDraft(debounce_ms=255).debounce_ms == 255
    with pytest.raises(ValueError):
        SensorSettingsDraft(debounce_ms=256)


def test_sleep_uses_ten_second_steps() -> None:
    assert SensorSettingsDraft(sleep_seconds=600).sleep_seconds == 600
    with pytest.raises(ValueError, match="10-second"):
        SensorSettingsDraft(sleep_seconds=605)


def test_unknown_properties_are_rejected() -> None:
    payload = SensorSettingsDraft().to_dict()
    payload["settings"]["sensor_magic"] = 1
    with pytest.raises(ValueError, match="unknown sensor settings"):
        SensorSettingsDraft.from_dict(payload)


def test_unsupported_schema_is_rejected() -> None:
    payload = SensorSettingsDraft().to_dict()
    payload["schema"] = "other"
    with pytest.raises(ValueError, match="schema"):
        SensorSettingsDraft.from_dict(payload)


def test_save_and_load_json(tmp_path) -> None:
    path = tmp_path / "nested" / "sensor-draft.json"
    draft = SensorSettingsDraft(polling_rate_hz=500, ripple_control_enabled=True)
    saved = draft.save_json(path)
    assert saved == path.resolve()
    assert SensorSettingsDraft.load_json(path) == draft
