from __future__ import annotations

import os
os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest
pytest.importorskip("PySide6")

from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication, QComboBox, QFormLayout, QPushButton

from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.profiles import MainRgbMode
from phantom_control.ui.lighting_page import LightingSettingsPage


@pytest.fixture(scope="session")
def qapp():
    app = QApplication.instance() or QApplication([])
    yield app


def test_lighting_page_starts_unknown(qapp):
    page = LightingSettingsPage()
    draft = page.current_draft()
    assert draft.main_mode_code is None
    assert draft.main_color_hex is None
    assert draft.logo_mode_code is None
    assert draft.logo_color_hex is None
    assert "не считаны" in page.status_label.text().lower()


def test_main_rgb_controls_change_local_draft(qapp):
    page = LightingSettingsPage()
    page.main_mode_combo.setCurrentIndex(page.main_mode_combo.findData(int(MainRgbMode.MODE_3)))
    page.main_animation_speed_combo.setCurrentIndex(
        page.main_animation_speed_combo.findData(8)
    )
    page.main_brightness_combo.setCurrentIndex(
        page.main_brightness_combo.findData(6)
    )
    page.set_main_color("#123456")
    draft = page.current_draft()
    assert draft.main_mode_code == int(MainRgbMode.MODE_3)
    assert draft.main_brightness_index == 8
    assert draft.main_speed_index == 6
    assert draft.main_color_hex == "#123456"


def test_main_rgb_ui_labels_match_physical_control_behaviour(qapp):
    page = LightingSettingsPage()
    assert page.main_animation_speed_combo.count() == 11
    assert page.main_brightness_combo.count() == 11
    assert page.main_animation_speed_combo.itemText(1).startswith("Скорость 1")
    assert page.main_brightness_combo.itemText(1).startswith("Яркость 1")

    main_form = next(
        form
        for form in page.findChildren(QFormLayout)
        if form.getWidgetPosition(page.main_animation_speed_combo)[0] >= 0
    )
    speed_row, _ = main_form.getWidgetPosition(page.main_animation_speed_combo)
    brightness_row, _ = main_form.getWidgetPosition(page.main_brightness_combo)
    speed_label = main_form.itemAt(
        speed_row, QFormLayout.ItemRole.LabelRole
    ).widget()
    brightness_label = main_form.itemAt(
        brightness_row, QFormLayout.ItemRole.LabelRole
    ).widget()
    assert speed_label.text() == "Скорость"
    assert brightness_label.text() == "Яркость"


def test_main_rgb_ui_controls_preserve_existing_profile_field_mapping(qapp):
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_3),
        main_color_hex="#123456",
        main_brightness_index=2,
        main_speed_index=9,
    )
    page = LightingSettingsPage()
    page.set_draft(draft)

    # The user-facing animation-speed control keeps the existing
    # main_brightness_index value; the brightness control keeps main_speed_index.
    assert page.main_animation_speed_combo.currentData() == 2
    assert page.main_brightness_combo.currentData() == 9
    assert page.current_draft() == draft


def test_main_steady_mode_disables_animation_speed_and_keeps_brightness(qapp):
    page = LightingSettingsPage()
    page.main_mode_combo.setCurrentIndex(page.main_mode_combo.findData(int(MainRgbMode.MODE_1)))
    assert not page.main_animation_speed_combo.isEnabled()
    assert page.main_brightness_combo.isEnabled()
    assert page.current_draft().main_brightness_index == 1


def test_main_off_disables_speed_and_brightness(qapp):
    page = LightingSettingsPage()
    page.main_mode_combo.setCurrentIndex(page.main_mode_combo.findData(int(MainRgbMode.OFF)))
    assert not page.main_brightness_combo.isEnabled()
    assert not page.main_animation_speed_combo.isEnabled()


def test_logo_generic_mode_and_speed_support(qapp):
    page = LightingSettingsPage()
    page.logo_mode_combo.setCurrentIndex(page.logo_mode_combo.findData(2))
    page.logo_light_combo.setCurrentIndex(page.logo_light_combo.findData(7))
    page.logo_speed_combo.setCurrentIndex(page.logo_speed_combo.findData(4))
    page.set_logo_color("#8839EF")
    draft = page.current_draft()
    assert draft.logo_mode_code == 2
    assert draft.logo_light_index == 7
    assert draft.logo_speed_index == 4
    assert draft.logo_color_hex == "#8839EF"

    page.logo_mode_combo.setCurrentIndex(page.logo_mode_combo.findData(4))
    assert page.logo_light_combo.isEnabled()
    assert page.logo_speed_combo.isEnabled()
    assert page.current_draft().logo_light_index == 7
    assert page.current_draft().logo_speed_index == 4


def test_logo_mode_names_are_explicitly_generic(qapp):
    page = LightingSettingsPage()
    item_text = [page.logo_mode_combo.itemText(i) for i in range(page.logo_mode_combo.count())]
    assert any("название неизвестно" in value for value in item_text)


def test_set_draft_restores_controls_and_reset_returns_unknown(qapp):
    draft = LightingSettingsDraft(
        main_mode_code=int(MainRgbMode.MODE_2),
        main_color_hex="#FFB3B1",
        main_brightness_index=7,
        main_speed_index=3,
        logo_mode_code=1,
        logo_color_hex="#8839EF",
        logo_light_index=9,
        logo_speed_index=5,
    )
    page = LightingSettingsPage()
    page.set_draft(draft)
    assert page.current_draft() == draft
    page.reset_draft()
    assert page.current_draft() == LightingSettingsDraft.unknown()


def test_export_import_json_and_cfg_defaults(qapp, tmp_path):
    page = LightingSettingsPage()
    page.set_main_color("#FF00FF")
    json_path = tmp_path / "lighting.json"
    page.export_json(json_path)
    other = LightingSettingsPage()
    other.import_json(json_path)
    assert other.current_draft() == page.current_draft()

    ini = tmp_path / "Cfg.ini"
    ini.write_text(
        "[OPT]\nLEDParam=3,10,8,255,0,255\n"
        "[DEV_1]\nSensor=0x3395\nCID=0x2C\nMID=0x04\nDM=1\nDPI=800\nDC=255,0,0\n",
        encoding="utf-8",
    )
    imported = page.import_driver_ini(ini)
    assert imported.main_mode_code == int(MainRgbMode.MODE_3)
    assert imported.main_color_hex == "#FF00FF"
    assert imported.logo_mode_code is None


def test_page_displays_read_only_safety_notice(qapp):
    from PySide6.QtWidgets import QLabel
    page = LightingSettingsPage()
    labels = page.findChildren(QLabel)
    assert any("HID-команды" in label.text() for label in labels)


def test_apply_main_rgb_requires_selected_mode_and_emits_signal(qapp):
    page = LightingSettingsPage()
    emitted = []
    page.apply_main_rgb_requested.connect(lambda: emitted.append(True))
    assert not page.apply_main_button.isEnabled()
    page.main_mode_combo.setCurrentIndex(
        page.main_mode_combo.findData(int(MainRgbMode.MODE_3))
    )
    assert page.apply_main_button.isEnabled()
    page.apply_main_button.click()
    assert emitted == [True]
    page.set_apply_running(True)
    assert not page.apply_main_button.isEnabled()
    assert "Применение" in page.apply_main_button.text()
    page.set_apply_running(False)
    assert page.apply_main_button.isEnabled()


def test_matugen_colour_button_uses_offered_palette_colour(qapp):
    page = LightingSettingsPage()
    assert not page.matugen_color_button.isEnabled()
    page.set_matugen_color("#FF123456")
    assert page.matugen_color_button.isEnabled()
    assert "#123456" in page.matugen_color_button.text()
    page.matugen_color_button.click()
    assert page.current_draft().main_color_hex == "#123456"

    page.set_matugen_color(None)
    assert not page.matugen_color_button.isEnabled()


def test_main_off_disables_colour_and_apply_remains_available(qapp):
    page = LightingSettingsPage()
    page.main_mode_combo.setCurrentIndex(
        page.main_mode_combo.findData(int(MainRgbMode.OFF))
    )
    assert not page.main_color_button.isEnabled()
    assert page.apply_main_button.isEnabled()
