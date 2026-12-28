from __future__ import annotations

from dataclasses import replace

import pytest

from phantom_control.protocol.eeprom import EepromReadRequest
from phantom_control.protocol.eeprom_transaction import (
    EepromTransactionPreflightError,
    EepromTransactionService,
)
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft
from phantom_control.protocol.dpi_effect_codes import (
    DPI_EFFECT_LIGHT_CODES,
    dpi_effect_light_code,
    dpi_effect_light_index,
    dpi_effect_mode_label,
)
from phantom_control.protocol.sensor_draft import SensorSettingsDraft
from phantom_control.protocol.write_plans import (
    build_dpi_effect_write_plan,
    build_sensor_write_plan,
)


def _plan(draft: DpiEffectSettingsDraft):
    return build_dpi_effect_write_plan(
        draft,
        snapshot={"dpi_effect_profile": bytes.fromhex("01 54 02 53 00 55")},
    )


def test_dpi_effect_encodes_three_raw_complement_pairs() -> None:
    plan = _plan(DpiEffectSettingsDraft(0x10, 0x20, 0x30))

    assert plan.expected_regions[0].data == bytes.fromhex("10 45 20 35 30 25")
    assert len(plan.write_requests) == 1
    assert plan.write_requests[0].address == 0x4C
    assert plan.write_requests[0].data == bytes.fromhex("10 45 20 35 30 25")
    assert [(item.address, item.length) for item in plan.readback_requests] == [
        (0x0046, 10),
        (0x0050, 2),
    ]


def test_zero_first_value_uses_windows_two_byte_off_overlay() -> None:
    plan = _plan(DpiEffectSettingsDraft(value_0=0))

    assert plan.expected_regions[0].data == bytes.fromhex("00 55 02 53 00 55")
    assert plan.write_requests[0].address == 0x4C
    assert plan.write_requests[0].data == bytes.fromhex("00 55")


def test_nonzero_first_value_requires_other_raw_values() -> None:
    with pytest.raises(ValueError, match="value_1 and value_2"):
        DpiEffectSettingsDraft(value_0=1)
    with pytest.raises(ValueError, match="value_0 must be selected"):
        DpiEffectSettingsDraft(value_1=1, value_2=2)


def test_dpi_effect_draft_json_round_trip(tmp_path) -> None:
    path = tmp_path / "dpi-effect.json"
    draft = DpiEffectSettingsDraft(1, 2, 3, source="test")
    draft.save_json(path)

    assert DpiEffectSettingsDraft.load_json(path) == draft


def test_dpi_effect_mode_codes_match_the_original_cadvdlg_combo() -> None:
    assert dpi_effect_mode_label(1) == "Стабильная"
    assert dpi_effect_mode_label(2) == "Дыхание"
    assert dpi_effect_mode_label(0) == "Выкл."
    assert dpi_effect_mode_label(3) == "Неизвестный режим · 0x03"


def test_dpi_effect_light_table_matches_the_original_binary() -> None:
    assert DPI_EFFECT_LIGHT_CODES == (
        0x10, 0x1E, 0x3C, 0x5A, 0x80,
        0x96, 0xB4, 0xD2, 0xE6, 0xFF,
    )
    for index, raw_code in enumerate(DPI_EFFECT_LIGHT_CODES, start=1):
        assert dpi_effect_light_code(index) == raw_code
        assert dpi_effect_light_index(raw_code) == index
    assert dpi_effect_light_index(0x20) is None
    with pytest.raises(ValueError, match="1..10"):
        dpi_effect_light_code(0)


def test_sensor_rmw_plan_uses_canonical_chunks_for_advanced_pairs() -> None:
    snapshot = {
        key: bytes.fromhex("01 54")
        for key in (
            "polling_rate",
            "lod",
            "fix_line",
            "ripple",
            "motion_sync",
            "debounce",
            "sleep_time",
            "light_off_on_move",
        )
    }

    plan = build_sensor_write_plan(
        SensorSettingsDraft(debounce_ms=10, motion_sync_enabled=True),
        snapshot=snapshot,
    )

    assert [(item.address, item.length) for item in plan.readback_requests] == [
        (0x0000, 6),
        (0x000A, 10),
        (0x00A9, 10),
        (0x00B3, 2),
    ]


def test_generic_service_rejects_an_ad_hoc_readback_before_transport_io() -> None:
    plan = _plan(DpiEffectSettingsDraft(1, 2, 3))
    unsafe = replace(
        plan,
        readback_requests=(EepromReadRequest(0x004C, 6),),
    )

    with pytest.raises(
        EepromTransactionPreflightError,
        match="canonical EEPROM chunks",
    ):
        EepromTransactionService(object()).execute(unsafe)


def test_dpi_effect_page_uses_semantic_controls_and_preserves_unknown_codes() -> None:
    import os

    os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
    pytest.importorskip("PySide6")
    from PySide6.QtWidgets import QApplication

    from phantom_control.ui.dpi_effect_page import DpiEffectSettingsPage

    app = QApplication.instance() or QApplication([])
    page = DpiEffectSettingsPage()

    assert not page.effect_combo.isEnabled()
    assert not page.light_combo.isEnabled()
    assert not page.speed_spin.isEnabled()
    page.enable_check.setChecked(True)
    assert page.effect_combo.isEnabled()
    assert page.light_combo.isEnabled()
    assert page.speed_spin.isEnabled()
    assert page.current_draft().value_0 == 1
    assert page.current_draft().value_1 == DPI_EFFECT_LIGHT_CODES[0]
    page.effect_combo.setCurrentIndex(page.effect_combo.findData(2))
    page.light_combo.setCurrentIndex(page.light_combo.findData(0x80))
    page.speed_spin.setValue(0x23)
    assert page.current_draft().value_0 == 2
    assert page.current_draft().value_1 == 0x80
    assert page.current_draft().value_2 == 0x23

    # Unknown mode and light bytes are represented as explicit preserve-code
    # choices rather than silently coerced to a known option.
    page.set_draft(DpiEffectSettingsDraft(0x77, 0x66, 0x44, source="capture"))
    assert page.effect_combo.currentData() == 0x77
    assert page.light_combo.currentData() == 0x66
    assert page.current_draft().value_0 == 0x77
    assert page.current_draft().value_1 == 0x66
    assert page.current_draft().value_2 == 0x44

    page.effect_combo.setCurrentIndex(page.effect_combo.findData(0))
    assert not page.light_combo.isEnabled()
    assert not page.speed_spin.isEnabled()
    assert page.current_draft().value_0 == 0
    # OEM OFF writes only the first pair and retains the previously captured
    # light and speed bytes in the JSON/profile draft.
    assert page.current_draft().value_1 == 0x66
    assert page.current_draft().value_2 == 0x44

    page.enable_check.setChecked(False)
    assert not page.current_draft().selected
    page.deleteLater()
    app.processEvents()
