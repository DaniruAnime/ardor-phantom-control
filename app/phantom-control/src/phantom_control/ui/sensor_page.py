from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import Qt, Signal
from PySide6.QtWidgets import (
    QCheckBox,
    QComboBox,
    QFileDialog,
    QFormLayout,
    QFrame,
    QHBoxLayout,
    QLabel,
    QMessageBox,
    QPushButton,
    QScrollArea,
    QSpinBox,
    QVBoxLayout,
    QWidget,
)

from phantom_control.protocol.sensor_draft import SensorSettingsDraft


class OptionalSpinSetting(QWidget):
    """A numeric field with an explicit 'include in draft' checkbox."""

    def __init__(
        self,
        title: str,
        *,
        minimum: int,
        maximum: int,
        step: int = 1,
        suffix: str = "",
        parent: QWidget | None = None,
    ) -> None:
        super().__init__(parent)
        layout = QHBoxLayout(self)
        layout.setContentsMargins(0, 0, 0, 0)
        layout.setSpacing(10)
        self.include = QCheckBox(title)
        self.include.setObjectName("SensorOptionalCheck")
        self.value = QSpinBox()
        self.value.setObjectName("SensorSpinBox")
        self.value.setRange(minimum, maximum)
        self.value.setSingleStep(step)
        self.value.setSuffix(suffix)
        self.value.setEnabled(False)
        self.include.toggled.connect(self.value.setEnabled)
        layout.addWidget(self.include)
        layout.addStretch(1)
        layout.addWidget(self.value)

    def draft_value(self) -> int | None:
        return self.value.value() if self.include.isChecked() else None

    def reset(self) -> None:
        self.include.setChecked(False)
        self.value.setValue(self.value.minimum())


class SensorSettingsPage(QWidget):
    """Sensor/settings page backed by a local draft, never by device I/O."""

    draft_changed = Signal(object)
    apply_requested = Signal()

    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self._building = True
        self._draft = SensorSettingsDraft()
        self._build_ui()
        self._connect_changes()
        self._building = False
        self._update_status()

    @staticmethod
    def _card(title: str, description: str | None = None) -> tuple[QFrame, QVBoxLayout]:
        card = QFrame()
        card.setObjectName("Card")
        layout = QVBoxLayout(card)
        layout.setContentsMargins(20, 17, 20, 17)
        layout.setSpacing(11)
        heading = QLabel(title)
        heading.setObjectName("CardTitle")
        layout.addWidget(heading)
        if description:
            detail = QLabel(description)
            detail.setObjectName("MutedText")
            detail.setWordWrap(True)
            layout.addWidget(detail)
        return card, layout

    def _build_ui(self) -> None:
        outer = QVBoxLayout(self)
        outer.setContentsMargins(0, 0, 0, 0)

        scroll = QScrollArea()
        scroll.setObjectName("SensorScrollArea")
        scroll.setWidgetResizable(True)
        scroll.setFrameShape(QFrame.Shape.NoFrame)
        content = QWidget()
        content.setObjectName("SensorPageContent")
        layout = QVBoxLayout(content)
        layout.setContentsMargins(0, 0, 6, 0)
        layout.setSpacing(14)

        header, header_layout = self._card(
            "Параметры сенсора PAW3395",
            "Настройки ниже формируют локальный черновик. Текущие значения "
            "не считываются автоматически; без отдельного подтверждения "
            "не отправляются устройству. Применение выполняется отдельной "
            "подтверждаемой транзакцией.",
        )
        status_row = QHBoxLayout()
        self.status_label = QLabel("Значения не считаны")
        self.status_label.setObjectName("StatusPill")
        self.dirty_label = QLabel("Локальный черновик")
        self.dirty_label.setObjectName("ModePill")
        status_row.addWidget(self.status_label)
        status_row.addWidget(self.dirty_label)
        status_row.addStretch(1)
        header_layout.addLayout(status_row)
        layout.addWidget(header)

        tracking, tracking_layout = self._card(
            "Отслеживание и отрыв",
            "Частота опроса и режим LOD. LOD хранится в EEPROM как состояние 1 или 2; "
            "точное соответствие этих кодов регистру LIFT_CONFIG сенсора пока не восстановлено.",
        )
        form = QFormLayout()
        form.setHorizontalSpacing(18)
        form.setVerticalSpacing(12)
        self.polling_combo = QComboBox()
        self.polling_combo.setObjectName("PollingRateCombo")
        self.polling_combo.addItem("Не задано / не считано", None)
        for rate in (125, 250, 500, 1000):
            self.polling_combo.addItem(f"{rate} Гц", rate)
        form.addRow("Частота опроса", self.polling_combo)

        self.lod_combo = QComboBox()
        self.lod_combo.setObjectName("LodModeCombo")
        self.lod_combo.addItem("Не задано / не считано", None)
        self.lod_combo.addItem("Режим 1 · EEPROM code 1", 1)
        self.lod_combo.addItem("Режим 2 · EEPROM code 2", 2)
        form.addRow("Высота отрыва (LOD)", self.lod_combo)
        tracking_layout.addLayout(form)
        lod_note = QLabel(
            "PAW3395 поддерживает Universal Lift Cut Off 1 мм и 2 мм. "
            "Какой код контроллера выбирает каждый режим, ещё проверяется."
        )
        lod_note.setObjectName("InlineNote")
        lod_note.setWordWrap(True)
        tracking_layout.addWidget(lod_note)
        layout.addWidget(tracking)

        signal_card, signal_layout = self._card(
            "Обработка сигнала",
            "Состояния остаются неизвестными, пока не считаны с EEPROM. Поля можно подготовить в черновике.",
        )
        self.angle_snap_check = self._tri_state_checkbox(
            "Angle Snapping / FixLine", "EEPROM 0xAF · PAW3395 ANGLE_SNAP register mapping not verified"
        )
        self.ripple_check = self._tri_state_checkbox(
            "Ripple Control", "EEPROM 0xB1 · PAW3395 RIPPLE_CONTROL register mapping not verified"
        )
        self.motion_sync_check = self._tri_state_checkbox(
            "Motion Sync", "EEPROM 0xAB · функция контроллера подтверждена по Windows-драйверу"
        )
        for checkbox in (self.angle_snap_check, self.ripple_check, self.motion_sync_check):
            signal_layout.addWidget(checkbox)
        layout.addWidget(signal_card)

        extras, extras_layout = self._card(
            "Дополнительные параметры",
            "Значения из этих полей также не считываются и не применяются автоматически.",
        )
        self.debounce_setting = OptionalSpinSetting(
            "Debounce", minimum=0, maximum=255, suffix=" мс"
        )
        self.sleep_setting = OptionalSpinSetting(
            "Таймер сна", minimum=0, maximum=2550, step=10, suffix=" с"
        )
        self.light_off_check = self._tri_state_checkbox(
            "Выключать подсветку при движении", "EEPROM 0xB3"
        )
        extras_layout.addWidget(self.debounce_setting)
        extras_layout.addWidget(self.sleep_setting)
        extras_layout.addWidget(self.light_off_check)
        layout.addWidget(extras)

        notice = QLabel(
            "Безопасный режим: кнопки меняют локальный черновик. Запись выполняется "
            "только после явного подтверждения, свежего preflight и read-back; "
            "невыбранные поля не меняются."
        )
        notice.setObjectName("ReadOnlyNotice")
        notice.setWordWrap(True)
        layout.addWidget(notice)

        actions = QHBoxLayout()
        self.reset_button = QPushButton("Сбросить черновик")
        self.reset_button.setObjectName("SecondaryButton")
        self.export_button = QPushButton("Экспортировать черновик…")
        self.export_button.setObjectName("PrimaryButton")
        self.apply_button = QPushButton("Применить к мыши…")
        self.apply_button.setObjectName("PrimaryButton")
        actions.addWidget(self.reset_button)
        actions.addStretch(1)
        actions.addWidget(self.export_button)
        actions.addWidget(self.apply_button)
        layout.addLayout(actions)
        layout.addStretch(1)

        scroll.setWidget(content)
        outer.addWidget(scroll)

        self.reset_button.clicked.connect(self.reset_draft)
        self.export_button.clicked.connect(self._choose_export_path)
        self.apply_button.clicked.connect(self.apply_requested)

    @staticmethod
    def _tri_state_checkbox(title: str, tooltip: str = "") -> QCheckBox:
        checkbox = QCheckBox(title)
        checkbox.setTristate(True)
        checkbox.setCheckState(Qt.CheckState.PartiallyChecked)
        checkbox.setToolTip(tooltip)
        checkbox.setObjectName("SensorTriStateCheck")
        return checkbox

    def _connect_changes(self) -> None:
        self.polling_combo.currentIndexChanged.connect(self._on_controls_changed)
        self.lod_combo.currentIndexChanged.connect(self._on_controls_changed)
        for checkbox in (
            self.angle_snap_check,
            self.ripple_check,
            self.motion_sync_check,
            self.light_off_check,
        ):
            checkbox.stateChanged.connect(self._on_controls_changed)
        self.debounce_setting.include.toggled.connect(self._on_controls_changed)
        self.debounce_setting.value.valueChanged.connect(self._on_controls_changed)
        self.sleep_setting.include.toggled.connect(self._on_controls_changed)
        self.sleep_setting.value.valueChanged.connect(self._on_controls_changed)

    @staticmethod
    def _optional_checkbox_value(checkbox: QCheckBox) -> bool | None:
        state = checkbox.checkState()
        if state == Qt.CheckState.PartiallyChecked:
            return None
        return state == Qt.CheckState.Checked

    def current_draft(self) -> SensorSettingsDraft:
        return SensorSettingsDraft(
            polling_rate_hz=self.polling_combo.currentData(),
            lod_eeprom_state=self.lod_combo.currentData(),
            angle_snap_enabled=self._optional_checkbox_value(self.angle_snap_check),
            ripple_control_enabled=self._optional_checkbox_value(self.ripple_check),
            motion_sync_enabled=self._optional_checkbox_value(self.motion_sync_check),
            debounce_ms=self.debounce_setting.draft_value(),
            sleep_seconds=self.sleep_setting.draft_value(),
            light_off_on_move=self._optional_checkbox_value(self.light_off_check),
        )

    def _on_controls_changed(self, *_args) -> None:
        if self._building:
            return
        self._draft = self.current_draft()
        self._update_status()
        self.draft_changed.emit(self._draft)

    def _update_status(self) -> None:
        selected = any(value is not None for value in self._draft.to_dict()["settings"].values())
        self.dirty_label.setText("Есть локальные значения" if selected else "Локальный черновик пуст")

    def reset_draft(self) -> None:
        self.polling_combo.setCurrentIndex(0)
        self.lod_combo.setCurrentIndex(0)
        for checkbox in (
            self.angle_snap_check,
            self.ripple_check,
            self.motion_sync_check,
            self.light_off_check,
        ):
            checkbox.setCheckState(Qt.CheckState.PartiallyChecked)
        self.debounce_setting.reset()
        self.sleep_setting.reset()
        self._on_controls_changed()

    def set_draft(self, draft: SensorSettingsDraft) -> None:
        if not isinstance(draft, SensorSettingsDraft):
            raise TypeError("draft must be SensorSettingsDraft")
        self._building = True
        self.polling_combo.setCurrentIndex(
            max(0, self.polling_combo.findData(draft.polling_rate_hz))
        )
        self.lod_combo.setCurrentIndex(max(0, self.lod_combo.findData(draft.lod_eeprom_state)))
        self._set_checkbox(self.angle_snap_check, draft.angle_snap_enabled)
        self._set_checkbox(self.ripple_check, draft.ripple_control_enabled)
        self._set_checkbox(self.motion_sync_check, draft.motion_sync_enabled)
        self._set_checkbox(self.light_off_check, draft.light_off_on_move)
        self._set_optional_spin(self.debounce_setting, draft.debounce_ms)
        self._set_optional_spin(self.sleep_setting, draft.sleep_seconds)
        self._draft = draft
        self._building = False
        self._update_status()

    @staticmethod
    def _set_checkbox(checkbox: QCheckBox, value: bool | None) -> None:
        state = Qt.CheckState.PartiallyChecked if value is None else (
            Qt.CheckState.Checked if value else Qt.CheckState.Unchecked
        )
        checkbox.setCheckState(state)

    @staticmethod
    def _set_optional_spin(setting: OptionalSpinSetting, value: int | None) -> None:
        setting.include.setChecked(value is not None)
        if value is not None:
            setting.value.setValue(value)

    def export_draft(self, path: str | Path) -> Path:
        destination = self.current_draft().save_json(path)
        self.status_label.setText(f"Черновик экспортирован: {destination.name}")
        return destination

    def _choose_export_path(self) -> None:
        path, _ = QFileDialog.getSaveFileName(
            self,
            "Экспорт локального черновика сенсора",
            str(Path.home() / "phantom-sensor-draft.json"),
            "JSON files (*.json)",
        )
        if not path:
            return
        try:
            destination = self.export_draft(path)
        except (OSError, ValueError, TypeError) as exc:
            QMessageBox.critical(self, "Ошибка экспорта", str(exc))
            return
        QMessageBox.information(
            self,
            "Черновик сохранён",
            f"Локальный черновик сохранён в:\n{destination}\n\nОн не применён к мыши.",
        )


__all__ = ["OptionalSpinSetting", "SensorSettingsPage"]
