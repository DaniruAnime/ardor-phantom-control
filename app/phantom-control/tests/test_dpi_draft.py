from __future__ import annotations

import json

import pytest

from phantom_control.protocol.dpi_draft import (
    DPI_DRAFT_SCHEMA,
    DPI_DRAFT_VERSION,
    DPI_MAX_CPI,
    DpiSettingsDraft,
    DpiStageDraft,
)


def test_factory_template_matches_original_cfg_ini_defaults() -> None:
    draft = DpiSettingsDraft.factory_template()
    assert tuple(stage.x_cpi for stage in draft.stages) == (400, 800, 1600, 2400, 3200, 6400)
    assert tuple(stage.y_cpi for stage in draft.stages) == (400, 800, 1600, 2400, 3200, 6400)
    assert tuple(stage.normalized_color for stage in draft.stages) == (
        "#FF0000", "#0000FF", "#00FF00", "#FFFF00", "#00FFFF", "#FF00FF"
    )
    assert draft.active_stage_index is None
    assert draft.source == "factory-cfg-template"


def test_stage_accepts_documented_cpi_range_and_steps() -> None:
    assert DpiStageDraft(50, DPI_MAX_CPI, "#aabbcc").normalized_color == "#AABBCC"


@pytest.mark.parametrize("value", [0, 49, 26050, 401, True, 400.0])
def test_stage_rejects_invalid_cpi(value) -> None:
    with pytest.raises((ValueError, TypeError)):
        DpiStageDraft(value, 400, "#FF0000")


def test_stage_rejects_invalid_color() -> None:
    for color in ("FF0000", "#FFF", "#GG0000", "red", None):
        with pytest.raises((ValueError, TypeError)):
            DpiStageDraft(400, 400, color)


def test_draft_rejects_zero_or_more_than_eight_stages() -> None:
    with pytest.raises(ValueError, match="between 1 and 8"):
        DpiSettingsDraft(stages=())
    with pytest.raises(ValueError, match="between 1 and 8"):
        DpiSettingsDraft(stages=(DpiStageDraft(400, 400, "#FF0000"),) * 9)


def test_draft_rejects_active_stage_outside_stage_range() -> None:
    with pytest.raises(ValueError, match="outside"):
        DpiSettingsDraft(
            stages=(DpiStageDraft(400, 400, "#FF0000"),),
            active_stage_index=1,
        )


def test_driver_ini_import_uses_matching_phantom_pro_section() -> None:
    text = """[OPT]\nVID=0x25A7\nPID=0xFA7B\nSensor3395Max=26000\n[DEV_1]\nSensor=0x3395\nCID=0x2C\nMID=0x04\nDM=2\nDPI=800,1600\nDC=255,0,0,0,255,0\nDPIH=25\n"""
    draft = DpiSettingsDraft.from_driver_ini_text(text)
    assert len(draft.stages) == 2
    assert draft.stages[0] == DpiStageDraft(800, 800, "#FF0000")
    assert draft.stages[1] == DpiStageDraft(1600, 1600, "#00FF00")
    assert draft.source == "driver-config-import"
    assert draft.active_stage_index is None


def test_driver_ini_import_rejects_different_sensor_identity() -> None:
    text = """[DEV_1]\nSensor=0x3335\nCID=0x2C\nMID=0x04\nDM=1\nDPI=800\nDC=255,0,0\n"""
    with pytest.raises(ValueError, match="found 0"):
        DpiSettingsDraft.from_driver_ini_text(text)


def test_json_round_trip_is_lossless_and_marks_local_draft() -> None:
    original = DpiSettingsDraft(
        stages=(
            DpiStageDraft(400, 800, "#112233"),
            DpiStageDraft(1600, 1600, "#ABCDEF"),
        ),
        active_stage_index=1,
        source="manual-draft",
    )
    payload = json.loads(original.to_json())
    assert payload["schema"] == DPI_DRAFT_SCHEMA
    assert payload["version"] == DPI_DRAFT_VERSION
    assert payload["state"] == "local-draft-not-read-from-device"
    assert DpiSettingsDraft.from_json(original.to_json()) == original


def test_json_file_save_and_load(tmp_path) -> None:
    draft = DpiSettingsDraft.factory_template()
    path = tmp_path / "nested" / "dpi.json"
    assert draft.save_json(path) == path.resolve()
    assert DpiSettingsDraft.load_json(path) == draft


def test_json_rejects_unknown_schema_and_unknown_stage_fields() -> None:
    draft = DpiSettingsDraft.factory_template().to_dict()
    draft["schema"] = "other"
    with pytest.raises(ValueError, match="schema"):
        DpiSettingsDraft.from_dict(draft)

    draft = DpiSettingsDraft.factory_template().to_dict()
    draft["stages"][0]["rgb"] = "#FFFFFF"
    with pytest.raises(ValueError, match="unknown fields"):
        DpiSettingsDraft.from_dict(draft)
