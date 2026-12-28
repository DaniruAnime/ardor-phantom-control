from __future__ import annotations

import os

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest

pytest.importorskip("PySide6")

from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication

from phantom_control.protocol.sensor_draft import SensorSettingsDraft
from phantom_control.ui.sensor_page import SensorSettingsPage


@pytest.fixture(scope="session")
def qapp():
    app = QApplication.instance() or QApplication([])
    yield app


def test_sensor_page_starts_with_unknown_values(qapp) -> None:
    page = SensorSettingsPage()
    assert page.polling_combo.currentData() is None
    assert page.lod_combo.currentData() is None
    assert page.current_draft() == SensorSettingsDraft()


def test_sensor_page_captures_polling_and_lod_draft(qapp) -> None:
    page = SensorSettingsPage()
    page.polling_combo.setCurrentIndex(page.polling_combo.findData(1000))
    page.lod_combo.setCurrentIndex(page.lod_combo.findData(2))
    draft = page.current_draft()
    assert draft.polling_rate_hz == 1000
    assert draft.lod_eeprom_state == 2


def test_tristate_checkbox_preserves_unknown_state(qapp) -> None:
    page = SensorSettingsPage()
    assert page.current_draft().ripple_control_enabled is None
    page.ripple_check.setCheckState(Qt.CheckState.Checked)
    assert page.current_draft().ripple_control_enabled is True
    page.ripple_check.setCheckState(Qt.CheckState.Unchecked)
    assert page.current_draft().ripple_control_enabled is False


def test_optional_spin_is_omitted_until_enabled(qapp) -> None:
    page = SensorSettingsPage()
    assert page.current_draft().debounce_ms is None
    page.debounce_setting.include.setChecked(True)
    page.debounce_setting.value.setValue(8)
    assert page.current_draft().debounce_ms == 8


def test_set_draft_restores_controls(qapp) -> None:
    page = SensorSettingsPage()
    draft = SensorSettingsDraft(
        polling_rate_hz=500,
        lod_eeprom_state=1,
        angle_snap_enabled=True,
        ripple_control_enabled=False,
        motion_sync_enabled=True,
        debounce_ms=4,
        sleep_seconds=300,
        light_off_on_move=False,
    )
    page.set_draft(draft)
    assert page.current_draft() == draft


def test_reset_draft_returns_to_unknown(qapp) -> None:
    page = SensorSettingsPage()
    page.polling_combo.setCurrentIndex(page.polling_combo.findData(250))
    page.ripple_check.setCheckState(Qt.CheckState.Checked)
    page.reset_draft()
    assert page.current_draft() == SensorSettingsDraft()


def test_export_draft_writes_local_json_only(qapp, tmp_path) -> None:
    page = SensorSettingsPage()
    page.polling_combo.setCurrentIndex(page.polling_combo.findData(1000))
    path = tmp_path / "sensor.json"
    saved = page.export_draft(path)
    assert saved == path.resolve()
    assert SensorSettingsDraft.load_json(path).polling_rate_hz == 1000
    assert "не применён к мыши" not in path.read_text(encoding="utf-8")


def test_page_exposes_safe_mode_notice(qapp) -> None:
    page = SensorSettingsPage()
    labels = page.findChildren(__import__("PySide6.QtWidgets", fromlist=["QLabel"]).QLabel)
    assert any("не отправляются устройству" in label.text() for label in labels)


def test_color_swatch_labels_are_below_preview(qapp) -> None:
    from phantom_control.ui.main_window import ColorSwatch

    swatch = ColorSwatch("Window")
    layout = swatch.layout()
    assert swatch.height() == 108
    assert layout.spacing() == 10
    assert swatch.name_label.contentsMargins().top() == 3
