from __future__ import annotations

import os
os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest
pytest.importorskip("PySide6")

from PySide6.QtWidgets import QApplication, QSpinBox

from phantom_control.protocol.dpi_draft import DpiSettingsDraft
from phantom_control.ui.dpi_page import DpiSettingsPage


@pytest.fixture(scope="session")
def qapp():
    app = QApplication.instance() or QApplication([])
    yield app


def test_dpi_page_starts_with_factory_template_not_live_device_state(qapp):
    page = DpiSettingsPage()
    assert page.stage_table.rowCount() == 6
    assert page.current_draft() == DpiSettingsDraft.factory_template()
    assert "не считано" in page.status_label.text().lower()


def test_dpi_page_edits_x_y_and_active_stage(qapp):
    page = DpiSettingsPage()
    x_spin = page.stage_table.cellWidget(0, 1)
    y_spin = page.stage_table.cellWidget(0, 2)
    assert isinstance(x_spin, QSpinBox)
    assert isinstance(y_spin, QSpinBox)
    x_spin.setValue(800)
    y_spin.setValue(1600)
    page.active_stage_combo.setCurrentIndex(page.active_stage_combo.findData(0))
    draft = page.current_draft()
    assert draft.stages[0].x_cpi == 800
    assert draft.stages[0].y_cpi == 1600
    assert draft.active_stage_index == 0


def test_dpi_page_edits_stage_color(qapp):
    page = DpiSettingsPage()
    page.set_stage_color(1, "#123456")
    assert page.current_draft().stages[1].color_hex == "#123456"


def test_dpi_page_stage_count_adds_copy_and_truncates(qapp):
    page = DpiSettingsPage()
    page.stage_count_spin.setValue(7)
    assert page.stage_table.rowCount() == 7
    assert page.current_draft().stages[-1] == page.current_draft().stages[-2]
    page.stage_count_spin.setValue(3)
    assert page.stage_table.rowCount() == 3


def test_dpi_page_imports_driver_cfg_and_exports_json(qapp, tmp_path):
    page = DpiSettingsPage()
    ini = tmp_path / "Cfg.ini"
    ini.write_text(
        "[OPT]\nVID=0x25A7\nPID=0xFA7B\n"
        "[DEV_1]\nSensor=0x3395\nCID=0x2C\nMID=0x04\n"
        "DM=2\nDPI=800,1600\nDC=255,0,0,0,255,0\nDPIH=25\n",
        encoding="utf-8",
    )
    imported = page.import_driver_ini(ini)
    assert len(imported.stages) == 2
    assert imported.stages[0].x_cpi == 800
    assert page.stage_table.rowCount() == 2

    export_path = tmp_path / "dpi.json"
    page.export_json(export_path)
    page.reset_template()
    page.import_json(export_path)
    assert page.current_draft() == imported


def test_dpi_page_reset_restores_factory_template(qapp):
    page = DpiSettingsPage()
    page.stage_count_spin.setValue(3)
    page.reset_template()
    assert page.current_draft() == DpiSettingsDraft.factory_template()



def test_dpi_page_matugen_button_requires_a_palette_color(qapp):
    page = DpiSettingsPage()
    assert not page.matugen_color_button.isEnabled()

    page.set_matugen_color("#123456")
    assert page.matugen_color_button.isEnabled()
    assert "#123456" in page.matugen_color_button.text()

    emitted = []
    page.apply_matugen_color_requested.connect(emitted.append)
    page.matugen_color_button.click()
    assert emitted == ["#123456"]

    page.set_matugen_color(None)
    assert not page.matugen_color_button.isEnabled()
