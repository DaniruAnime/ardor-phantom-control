from __future__ import annotations

import os

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

import pytest

pytest.importorskip("PySide6")

from PySide6.QtWidgets import QApplication, QMessageBox

from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.profiles import MainRgbMode
from phantom_control.theme.qtct import parse_qtct_palette
from phantom_control.ui.main_window import MainWindow
from phantom_control.ui.theme import MatugenPaletteWatcher


@pytest.fixture(scope="session")
def qapp():
    app = QApplication.instance() or QApplication([])
    yield app


def _palette_text(accent: str = "#123456") -> str:
    colors = ["#FF010203"] * 21
    colors[12] = accent  # Highlight
    colors[0] = "#FFDDEEFF"
    colors[10] = "#FF101010"
    row = ", ".join(colors)
    return (
        "[ColorScheme]\n"
        f"active_colors={row}\n"
        f"inactive_colors={row}\n"
        f"disabled_colors={row}\n"
    )


class _SignalStub:
    def __init__(self):
        self.slots = []

    def connect(self, slot):
        self.slots.append(slot)


class _FakeWorker:
    instances = []

    def __init__(self, draft, parent=None):
        self.draft = draft
        self.started = False
        self.deleted = False
        self.progress = _SignalStub()
        self.succeeded = _SignalStub()
        self.failed = _SignalStub()
        self.finished = _SignalStub()
        self.__class__.instances.append(self)

    def isRunning(self):
        return self.started

    def start(self):
        self.started = True

    def deleteLater(self):
        self.deleted = True


def test_palette_change_offers_accent_colour_to_lighting_page(qapp):
    watcher = MatugenPaletteWatcher(qapp)
    window = MainWindow(watcher)
    scheme = parse_qtct_palette(_palette_text("#FF123456"))
    window._on_palette_changed(scheme, "test-palette")

    page = window.lighting_page
    assert page._matugen_color == "#123456"
    assert page.matugen_color_button.isEnabled()
    assert "#123456" in page.matugen_color_button.text()

    page.main_mode_combo.setCurrentIndex(
        page.main_mode_combo.findData(int(MainRgbMode.MODE_3))
    )
    page.matugen_color_button.click()
    assert page.current_draft().main_color_hex == "#123456"

    window.close()
    watcher.deleteLater()


def test_apply_main_rgb_requires_selected_mode(qapp, monkeypatch):
    watcher = MatugenPaletteWatcher(qapp)
    window = MainWindow(watcher)
    page = window.lighting_page
    captured = []
    monkeypatch.setattr(
        QMessageBox,
        "information",
        lambda *args, **kwargs: captured.append(args),
    )
    monkeypatch.setattr(
        "phantom_control.ui.main_window.MainRgbApplyWorker",
        _FakeWorker,
    )
    assert not page.apply_main_button.isEnabled()
    window._start_main_rgb_apply()
    assert len(captured) == 1
    assert window._apply_worker is None

    window.close()
    watcher.deleteLater()


def test_apply_main_rgb_off_sanitizes_controls_and_starts_worker(qapp, monkeypatch):
    watcher = MatugenPaletteWatcher(qapp)
    window = MainWindow(watcher)
    page = window.lighting_page
    page.main_mode_combo.setCurrentIndex(
        page.main_mode_combo.findData(int(MainRgbMode.MODE_3))
    )
    page.set_main_color("#123456")
    page.main_animation_speed_combo.setCurrentIndex(
        page.main_animation_speed_combo.findData(8)
    )
    page.main_brightness_combo.setCurrentIndex(
        page.main_brightness_combo.findData(7)
    )
    page.main_mode_combo.setCurrentIndex(
        page.main_mode_combo.findData(int(MainRgbMode.OFF))
    )
    assert not page.main_color_button.isEnabled()

    _FakeWorker.instances = []
    monkeypatch.setattr(
        "phantom_control.ui.main_window.MainRgbApplyWorker",
        _FakeWorker,
    )
    monkeypatch.setattr(
        QMessageBox,
        "question",
        lambda *args, **kwargs: QMessageBox.StandardButton.Yes,
    )
    window._start_main_rgb_apply()

    assert len(_FakeWorker.instances) == 1
    worker = _FakeWorker.instances[0]
    assert worker.started is True
    assert worker.draft.main_mode_code == int(MainRgbMode.OFF)
    assert worker.draft.main_color_hex is None
    assert worker.draft.main_brightness_index is None
    assert worker.draft.main_speed_index is None
    assert page.apply_main_button.isEnabled() is False
    assert "Применение" in page.apply_main_button.text()

    window._on_main_rgb_apply_finished()
    assert window._apply_worker is None
    assert page.apply_main_button.isEnabled()

    window.close()
    watcher.deleteLater()


def test_apply_main_rgb_cancel_does_not_start_worker(qapp, monkeypatch):
    watcher = MatugenPaletteWatcher(qapp)
    window = MainWindow(watcher)
    page = window.lighting_page
    page.main_mode_combo.setCurrentIndex(
        page.main_mode_combo.findData(int(MainRgbMode.MODE_3))
    )
    monkeypatch.setattr(
        QMessageBox,
        "question",
        lambda *args, **kwargs: QMessageBox.StandardButton.Cancel,
    )
    monkeypatch.setattr(
        "phantom_control.ui.main_window.MainRgbApplyWorker",
        _FakeWorker,
    )
    _FakeWorker.instances = []
    window._start_main_rgb_apply()
    assert _FakeWorker.instances == []
    assert window._apply_worker is None

    window.close()
    watcher.deleteLater()


def test_successful_apply_updates_status_and_message(qapp, monkeypatch):
    watcher = MatugenPaletteWatcher(qapp)
    window = MainWindow(watcher)
    page = window.lighting_page
    page.main_mode_combo.setCurrentIndex(
        page.main_mode_combo.findData(int(MainRgbMode.MODE_3))
    )
    draft = page.current_draft()
    plan = type(
        "Plan",
        (),
        {"expected_profile": bytes.fromhex("00 88 39 EF 03 FC A6 00")},
    )()
    result = type(
        "Result",
        (),
        {
            "verified": True,
            "state": type("State", (), {"value": "verified"})(),
            "coordinator": type(
                "Coordinator",
                (),
                {
                    "feature_set_attempts": 1,
                    "ack_outcome": type("Ack", (), {"value": "acknowledged"})(),
                    "readback_assessment": type(
                        "Assessment",
                        (),
                        {"actual_profile": bytes.fromhex("00 88 39 EF 03 FC A6 00")},
                    )(),
                    "error": None,
                },
            )(),
        },
    )()
    outcome = type(
        "Outcome",
        (),
        {"plan": plan, "result": result, "verified": True, "already_current": False},
    )()
    messages = []
    monkeypatch.setattr(
        QMessageBox,
        "information",
        lambda *args, **kwargs: messages.append(args),
    )
    window._on_main_rgb_apply_succeeded(outcome)
    assert "Main RGB применён" in page.apply_status_label.text()
    assert len(messages) == 1
    assert "read-back" in messages[0][2]

    # Already-matching profile: result None => no Feature SET was sent.
    already = type(
        "Outcome",
        (),
        {"plan": plan, "result": None, "verified": True, "already_current": True},
    )()
    window._on_main_rgb_apply_succeeded(already)
    assert "уже совпадает" in page.apply_status_label.text()

    window.close()
    watcher.deleteLater()
