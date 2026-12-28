from __future__ import annotations

import os
os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest
pytest.importorskip("PySide6")

from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication, QComboBox

from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
from phantom_control.ui.buttons_page import ButtonSettingsPage


@pytest.fixture(scope="session")
def qapp():
    app = QApplication.instance() or QApplication([])
    yield app


def test_page_starts_with_unknown_matrix(qapp):
    page = ButtonSettingsPage()
    draft = page.current_draft()
    assert len(draft.slots) == 16
    assert draft.has_unknown_original_values
    assert "не считаны" in page.status_label.text().lower()
    assert page.slot_table.rowCount() == 16


def test_assign_action_changes_local_draft_only(qapp):
    page = ButtonSettingsPage()
    page.assign_action(0, 0x00000101)
    assert page.current_draft().slots[0].effective_hardware_code == 0x00000101
    assert page.current_draft().modified_count == 1
    assert page.status_label.text().startswith("Исходные значения")


def test_unknown_hardware_code_is_preserved_in_first_choice(qapp):
    raw = b"".join((0xDEADBEEF if i == 4 else 0).to_bytes(4, "little") for i in range(16))
    page = ButtonSettingsPage()
    page.set_draft(ButtonSettingsDraft.from_bytes(raw))
    combo = page.slot_table.cellWidget(4, 2)
    assert isinstance(combo, QComboBox)
    assert "Неизвестный исходный код" in combo.itemText(0)
    assert combo.currentData() is None
    assert page.current_draft().slots[4].effective_hardware_code == 0xDEADBEEF


def test_selecting_disable_is_distinct_from_unknown(qapp):
    page = ButtonSettingsPage()
    page.assign_action(0, 0x00000101)
    page.assign_action(0, 0x00000000)
    assert page.current_draft().slots[0].effective_hardware_code == 0
    assert page.current_draft().slots[0].is_modified


def test_import_export_json_round_trip(qapp, tmp_path):
    page = ButtonSettingsPage()
    page.assign_action(3, 0x00000202)
    path = tmp_path / "buttons.json"
    page.export_json(path)
    other = ButtonSettingsPage()
    other.import_json(path)
    assert other.current_draft() == page.current_draft()


def test_import_binary_matrix(qapp, tmp_path):
    raw = b"".join((i * 17).to_bytes(4, "little") for i in range(16))
    path = tmp_path / "KeyMatrix.bin"
    path.write_bytes(raw)
    page = ButtonSettingsPage()
    draft = page.import_binary(path)
    assert draft.to_bytes() == raw
    assert draft.slots[5].original_hardware_code == 5 * 17


def test_live_keymatrix_import_selects_known_action_in_gui(qapp):
    raw = bytes.fromhex("0101005301020052010400500108004C0110004402010052040A03440800004D0700004E02020051020300500000005500000055000000550000005500000055")
    page = ButtonSettingsPage()
    page.set_draft(ButtonSettingsDraft.from_bytes(raw))

    combo = page.slot_table.cellWidget(0, 2)
    assert isinstance(combo, QComboBox)
    assert combo.currentData() == 0x00000101
    assert "Левая клавиша" in combo.currentText()
    assert page.current_draft().slots[0].original_hardware_code == 0x53000101
    assert page.current_draft().modified_count == 0

    parameterized = page.slot_table.cellWidget(6, 2)
    assert isinstance(parameterized, QComboBox)
    assert parameterized.currentData() is None
    assert "Тройной клик" in parameterized.currentText()
    assert "0x0A03" in parameterized.currentText()
    assert "0x" not in combo.currentText()
    assert "Служебный код: 0x00000101" in combo.itemData(
        combo.currentIndex(), Qt.ItemDataRole.ToolTipRole
    )


def test_restore_changes_returns_to_original_matrix(qapp):
    raw = b"".join((0x101 if i == 0 else 0).to_bytes(4, "little") for i in range(16))
    page = ButtonSettingsPage()
    page.set_draft(ButtonSettingsDraft.from_bytes(raw))
    page.assign_action(0, 0x201)
    assert page.current_draft().modified_count == 1
    page.restore_changes()
    assert page.current_draft().modified_count == 0
    assert page.current_draft().slots[0].effective_hardware_code == 0x101


def test_safety_notice_is_visible(qapp):
    from PySide6.QtWidgets import QLabel
    page = ButtonSettingsPage()
    assert any("запись EEPROM" in label.text() for label in page.findChildren(QLabel))
