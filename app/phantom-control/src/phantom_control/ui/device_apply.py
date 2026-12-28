"""Background Qt workers for explicitly confirmed device writes."""

from __future__ import annotations

from PySide6.QtCore import QThread, Signal

from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.live_main_rgb import apply_main_rgb_draft
from phantom_control.protocol.live_device import (
    apply_button_draft,
    apply_dpi_draft,
    apply_dpi_effect_draft,
    apply_dpi_indicator_color,
    apply_logo_rgb_draft,
    apply_sensor_draft,
)
from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
from phantom_control.protocol.dpi_draft import DpiSettingsDraft
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft
from phantom_control.protocol.sensor_draft import SensorSettingsDraft


class MainRgbApplyWorker(QThread):
    """Apply one Main RGB draft with live snapshot and read-back verification."""

    progress = Signal(str)
    succeeded = Signal(object)
    failed = Signal(str)

    def __init__(
        self,
        draft: LightingSettingsDraft,
        *,
        ack_timeout: float = 1.0,
        readback_timeout: float = 1.0,
        parent=None,
    ) -> None:
        super().__init__(parent)
        if not isinstance(draft, LightingSettingsDraft):
            raise TypeError("draft must be a LightingSettingsDraft")
        self.draft = draft
        self.ack_timeout = ack_timeout
        self.readback_timeout = readback_timeout

    def run(self) -> None:
        try:
            outcome = apply_main_rgb_draft(
                self.draft,
                ack_timeout=self.ack_timeout,
                readback_timeout=self.readback_timeout,
                progress=self.progress.emit,
            )
        except Exception as exc:
            self.failed.emit(f"{type(exc).__name__}: {exc}")
        else:
            self.succeeded.emit(outcome)


class DeviceSettingsApplyWorker(QThread):
    """Apply one confirmed non-Main-RGB draft off the Qt GUI thread."""

    progress = Signal(str)
    succeeded = Signal(object)
    failed = Signal(str)

    _APPLIERS = {
        "dpi": (DpiSettingsDraft, apply_dpi_draft),
        "dpi-effect": (DpiEffectSettingsDraft, apply_dpi_effect_draft),
        "dpi-indicator-color": (str, apply_dpi_indicator_color),
        "logo": (LightingSettingsDraft, apply_logo_rgb_draft),
        "sensor": (SensorSettingsDraft, apply_sensor_draft),
        "buttons": (ButtonSettingsDraft, apply_button_draft),
    }

    def __init__(self, kind: str, draft, *, ack_timeout: float = 1.0,
                 readback_timeout: float = 1.0, parent=None) -> None:
        super().__init__(parent)
        if kind not in self._APPLIERS:
            raise ValueError(f"unsupported device settings kind: {kind}")
        expected, _ = self._APPLIERS[kind]
        if not isinstance(draft, expected):
            raise TypeError(f"{kind} draft has an unexpected type")
        self.kind = kind
        self.draft = draft
        self.ack_timeout = ack_timeout
        self.readback_timeout = readback_timeout

    def run(self) -> None:
        try:
            _, applier = self._APPLIERS[self.kind]
            outcome = applier(
                self.draft,
                ack_timeout=self.ack_timeout,
                readback_timeout=self.readback_timeout,
                progress=self.progress.emit,
            )
        except Exception as exc:
            self.failed.emit(f"{type(exc).__name__}: {exc}")
        else:
            self.succeeded.emit(outcome)


__all__ = ["DeviceSettingsApplyWorker", "MainRgbApplyWorker"]
