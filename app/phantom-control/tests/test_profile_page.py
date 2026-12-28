from __future__ import annotations

import os
os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest
pytest.importorskip("PySide6")

from PySide6.QtWidgets import QApplication, QLineEdit, QTextEdit

from phantom_control.ui.profile_page import ProfileManagerPage


@pytest.fixture(scope="session")
def qapp():
    app = QApplication.instance() or QApplication([])
    yield app


def test_profile_page_has_save_and_open_actions(qapp):
    page = ProfileManagerPage()
    assert page.save_button.text() == "Сохранить профиль…"
    assert page.open_button.text() == "Открыть профиль…"
    assert isinstance(page.name_edit, QLineEdit)
    assert isinstance(page.description_edit, QTextEdit)


def test_profile_page_updates_metadata_and_summary(qapp, tmp_path):
    page = ProfileManagerPage()
    profile_path = tmp_path / "work.phantom.json"
    page.set_profile_info("Рабочий", "Описание", profile_path)
    page.set_status("Профиль сохранён")
    page.set_summary("DPI: 6 ступеней")
    assert page.name_edit.text() == "Рабочий"
    assert page.description_edit.toPlainText() == "Описание"
    assert page.path_label.text() == str(profile_path)
    assert page.status_label.text() == "Профиль сохранён"
    assert page.summary_label.text() == "DPI: 6 ступеней"


def test_profile_page_save_signal_contains_metadata_and_path(qapp, monkeypatch, tmp_path):
    page = ProfileManagerPage()
    page.name_edit.setText("Desk")
    page.description_edit.setPlainText("Daily use")
    selected = tmp_path / "desk.phantom.json"
    monkeypatch.setattr(
        "phantom_control.ui.profile_page.QFileDialog.getSaveFileName",
        lambda *args, **kwargs: (str(selected), "Phantom Control profile (*.json)"),
    )
    captured = []
    page.save_requested.connect(lambda *args: captured.append(args))
    page._choose_save_path()
    assert captured == [("Desk", "Daily use", str(selected))]


def test_profile_page_load_signal_contains_path(qapp, monkeypatch, tmp_path):
    page = ProfileManagerPage()
    selected = tmp_path / "desk.phantom.json"
    monkeypatch.setattr(
        "phantom_control.ui.profile_page.QFileDialog.getOpenFileName",
        lambda *args, **kwargs: (str(selected), "Phantom Control profile (*.json)"),
    )
    captured = []
    page.load_requested.connect(captured.append)
    page._choose_open_path()
    assert captured == [str(selected)]


def test_main_window_applies_combined_profile_to_all_editors(qapp):
    from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
    from phantom_control.protocol.dpi_draft import DpiSettingsDraft
    from phantom_control.protocol.lighting_draft import LightingSettingsDraft
    from phantom_control.protocol.local_profile import LocalConfigurationProfile
    from phantom_control.protocol.sensor_draft import SensorSettingsDraft
    from phantom_control.ui.main_window import MainWindow
    from phantom_control.ui.theme import MatugenPaletteWatcher

    watcher = MatugenPaletteWatcher(qapp)
    window = MainWindow(watcher)
    profile = LocalConfigurationProfile(
        name="Integration",
        description="All editor sections",
        dpi=DpiSettingsDraft.factory_template(),
        lighting=LightingSettingsDraft.unknown(),
        buttons=ButtonSettingsDraft.unknown().assign(2, 0x00000101),
        sensor=SensorSettingsDraft(polling_rate_hz=500, ripple_control_enabled=True),
    )
    window.apply_local_profile(profile, path="/tmp/integration.phantom.json")
    assert window.profile_page.status_label.text() == "Профиль загружен · изменения только локальные"
    window.buttons_page.assign_action(3, 0x00000201)
    assert "несохранённые изменения" in window.profile_page.status_label.text().lower()

    # Re-apply to ensure a complete load replaces the local editor state again.
    window.apply_local_profile(profile, path="/tmp/integration.phantom.json")
    assert window.dpi_page.current_draft() == profile.dpi
    assert window.lighting_page.current_draft() == profile.lighting
    assert window.buttons_page.current_draft() == profile.buttons
    assert window.sensor_page.current_draft() == profile.sensor
    assert window.profile_page.name_edit.text() == "Integration"
    assert "профиль загружен" in window.profile_page.status_label.text().lower()

    window.close()
    watcher.deleteLater()


def test_device_capture_controls_start_disabled_and_enable_after_snapshot(qapp):
    from phantom_control.protocol.device_profile import DeviceProfile

    page = ProfileManagerPage()
    assert page.capture_device_button.isEnabled()
    assert not page.import_device_button.isEnabled()

    page.set_device_capture_running(True)
    assert not page.capture_device_button.isEnabled()
    assert not page.import_device_button.isEnabled()

    profile = DeviceProfile.from_region_bytes({"polling_rate": bytes.fromhex("02 53")})
    page.set_device_capture_result(profile, "/tmp/device-snapshot.phantom-device.json")
    assert page.capture_device_button.isEnabled() is False
    assert page.import_device_button.isEnabled()
    assert "Снимок EEPROM получен" in page.device_capture_status.text()
    assert page.device_capture_path.text().endswith("device-snapshot.phantom-device.json")

    page.set_device_capture_running(False)
    assert page.capture_device_button.isEnabled()
    assert page.import_device_button.isEnabled()


def test_failed_device_capture_does_not_enable_snapshot_import(qapp):
    page = ProfileManagerPage()
    page.set_device_capture_running(True)
    page.set_device_capture_error("timeout")
    page.set_device_capture_running(False)
    assert page.capture_device_button.isEnabled()
    assert not page.import_device_button.isEnabled()
    assert "timeout" in page.device_capture_summary.text()


def test_main_window_never_starts_device_capture_automatically(qapp, monkeypatch):
    from PySide6.QtWidgets import QMessageBox
    from phantom_control.ui.main_window import MainWindow
    from phantom_control.ui.theme import MatugenPaletteWatcher

    watcher = MatugenPaletteWatcher(qapp)
    window = MainWindow(watcher)
    assert window._capture_worker is None
    assert window.profile_page.capture_device_button.isEnabled()
    assert not window.profile_page.import_device_button.isEnabled()

    monkeypatch.setattr(
        QMessageBox,
        "question",
        lambda *args, **kwargs: QMessageBox.StandardButton.Cancel,
    )
    window._start_device_capture()
    assert window._capture_worker is None

    window.close()
    watcher.deleteLater()


def test_main_window_navigation_reaches_all_seven_pages(qapp):
    from phantom_control.ui.main_window import MainWindow
    from phantom_control.ui.theme import MatugenPaletteWatcher

    watcher = MatugenPaletteWatcher(qapp)
    window = MainWindow(watcher)

    assert window.pages.count() == 7
    assert len(window._nav_buttons) == 7
    for index, button in enumerate(window._nav_buttons):
        button.click()
        qapp.processEvents()
        assert window.pages.currentIndex() == index
        assert window._page_title.text() == button.text()

    window.close()
    watcher.deleteLater()
