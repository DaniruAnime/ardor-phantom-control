from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import Signal
from PySide6.QtWidgets import (
    QBoxLayout,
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

from phantom_control.protocol.dpi_effect_codes import (
    DPI_EFFECT_LIGHT_CODES,
    DPI_EFFECT_MODE_LABELS,
    dpi_effect_light_index,
    dpi_effect_mode_label,
)
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft


class DpiEffectSettingsPage(QWidget):
    """Editor for the statically recovered DPI Effect controls."""

    draft_changed = Signal(object)
    apply_requested = Signal()

    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self._building = True
        self._draft = DpiEffectSettingsDraft.unknown()
        self._build_ui()
        self._connect_changes()
        self.set_draft(self._draft)
        self._building = False

    def _build_ui(self) -> None:
        outer = QVBoxLayout(self)
        outer.setContentsMargins(0, 0, 0, 0)
        scroll = QScrollArea()
        scroll.setObjectName("DpiEffectScrollArea")
        scroll.setWidgetResizable(True)
        scroll.setFrameShape(QFrame.Shape.NoFrame)

        content = QWidget()
        content.setObjectName("DpiEffectPageContent")
        content_layout = QVBoxLayout(content)
        content_layout.setContentsMargins(0, 0, 6, 0)
        content_layout.setSpacing(14)

        card = QFrame()
        card.setObjectName("Card")
        layout = QVBoxLayout(card)

        title = QLabel("DPI Effect · подсветка DPI")
        title.setObjectName("CardTitle")
        layout.addWidget(title)
        description = QLabel(
            "По дизассемблированию CAdvDlg подтверждены три поля: режим, "
            "яркость и скорость. Режимы и десять кодов яркости восстановлены "
            "по OEM-комбобоксу и таблице EEPROM. Скорость хранится как сырой "
            "байт: диапазон и единицы оригинального регулятора пока не установлены."
        )
        description.setWordWrap(True)
        description.setObjectName("MutedText")
        layout.addWidget(description)

        self.enable_check = QCheckBox("Изменить DPI Effect")
        self.enable_check.setObjectName("DpiEffectEnable")
        layout.addWidget(self.enable_check)

        form = QFormLayout()
        self.effect_combo = QComboBox()
        self.effect_combo.setObjectName("DpiEffectMode")
        for code in (1, 2, 0):
            self.effect_combo.addItem(DPI_EFFECT_MODE_LABELS[code], code)
        self.effect_combo.setToolTip(
            "Оригинальный CAdvDlg содержит только три пункта: "
            "1 — Стабильная, 2 — Дыхание, 0 — Выкл."
        )
        form.addRow("Режим", self.effect_combo)

        self.light_combo = QComboBox()
        self.light_combo.setObjectName("DpiEffectLight")
        for index, raw_code in enumerate(DPI_EFFECT_LIGHT_CODES, start=1):
            self.light_combo.addItem(f"Уровень {index}", raw_code)
        self.light_combo.setToolTip(
            "OEM-поле ptDpiLight: UI-индекс 1..10 кодируется таблицей "
            "0x005DB560. В EEPROM хранится соответствующий байт."
        )
        form.addRow("Яркость", self.light_combo)

        self.speed_spin = QSpinBox()
        self.speed_spin.setRange(0, 0xFF)
        self.speed_spin.setPrefix("0x")
        self.speed_spin.setDisplayIntegerBase(16)
        self.speed_spin.setObjectName("DpiEffectSpeed")
        self.speed_spin.setToolTip(
            "OEM-контрол ptDpiSpeed напрямую копирует байт EEPROM. "
            "Допустимый рабочий диапазон и единицы не восстановлены; "
            "значение отображается как код 0x00..0xFF."
        )
        form.addRow("Скорость · код", self.speed_spin)
        layout.addLayout(form)

        self.status_label = QLabel("Значения не считаны")
        self.status_label.setObjectName("StatusPill")
        layout.addWidget(self.status_label)

        actions = QBoxLayout(QBoxLayout.Direction.LeftToRight)
        self._responsive_layouts = [actions]
        self.import_button = QPushButton("Открыть JSON…")
        self.export_button = QPushButton("Экспортировать JSON…")
        self.reset_button = QPushButton("Сбросить")
        self.apply_button = QPushButton("Применить DPI Effect к мыши…")
        self.apply_button.setObjectName("PrimaryButton")
        actions.addWidget(self.import_button)
        actions.addWidget(self.export_button)
        actions.addWidget(self.reset_button)
        actions.addStretch(1)
        actions.addWidget(self.apply_button)
        layout.addLayout(actions)

        notice = QLabel(
            "При режиме «Выкл.» оригинальный драйвер записывает только пару "
            "00 55 по адресу 0x4C и сохраняет яркость/скорость. Для активных "
            "режимов записываются режим, код яркости из таблицы и сырой байт "
            "скорости, каждый со своим дополнением. Запись проходит через "
            "preflight, подтверждение и независимый read-back."
        )
        notice.setWordWrap(True)
        notice.setObjectName("ReadOnlyNotice")
        layout.addWidget(notice)
        content_layout.addWidget(card)
        content_layout.addStretch(1)
        scroll.setWidget(content)
        outer.addWidget(scroll)

    def resizeEvent(self, event) -> None:
        super().resizeEvent(event)
        if hasattr(self, "_responsive_layouts"):
            direction = (
                QBoxLayout.Direction.LeftToRight
                if event.size().width() >= 900
                else QBoxLayout.Direction.TopToBottom
            )
            for responsive_layout in self._responsive_layouts:
                if responsive_layout.direction() != direction:
                    responsive_layout.setDirection(direction)

    def _connect_changes(self) -> None:
        self.enable_check.toggled.connect(self._on_controls_changed)
        self.effect_combo.currentIndexChanged.connect(self._on_controls_changed)
        self.light_combo.currentIndexChanged.connect(self._on_controls_changed)
        self.speed_spin.valueChanged.connect(self._on_controls_changed)
        self.import_button.clicked.connect(self._choose_import)
        self.export_button.clicked.connect(self._choose_export)
        self.reset_button.clicked.connect(self.reset_draft)
        self.apply_button.clicked.connect(self.apply_requested)

    def _update_control_state(self) -> None:
        selected = self.enable_check.isChecked()
        active = selected and self.effect_combo.currentData() != 0
        self.effect_combo.setEnabled(selected)
        self.light_combo.setEnabled(active)
        self.speed_spin.setEnabled(active)

    def _on_controls_changed(self, *_args) -> None:
        if self._building:
            return
        self._update_control_state()
        self._draft = self.current_draft()
        self._update_status()
        self.draft_changed.emit(self._draft)

    def current_draft(self) -> DpiEffectSettingsDraft:
        if not self.enable_check.isChecked():
            return DpiEffectSettingsDraft.unknown()

        mode_code = self.effect_combo.currentData()
        if not isinstance(mode_code, int):
            raise ValueError("DPI Effect mode selection has no numeric code")

        if mode_code == 0:
            # The OEM OFF path writes only the first pair. Keep the other two
            # captured raw values (or None in an OFF-only draft) untouched.
            return DpiEffectSettingsDraft(
                value_0=0,
                value_1=self._draft.value_1,
                value_2=self._draft.value_2,
                source="manual-draft",
            )

        light_code = self.light_combo.currentData()
        if not isinstance(light_code, int):
            raise ValueError("DPI Effect light selection has no EEPROM code")
        return DpiEffectSettingsDraft(
            value_0=mode_code,
            value_1=light_code,
            value_2=self.speed_spin.value(),
            source="manual-draft",
        )

    @staticmethod
    def _select_or_add_raw(
        combo: QComboBox,
        raw_value: int,
        *,
        unknown_label: str,
    ) -> None:
        index = combo.findData(raw_value)
        if index < 0:
            combo.addItem(unknown_label, raw_value)
            index = combo.findData(raw_value)
        combo.setCurrentIndex(index)

    def set_draft(self, draft: DpiEffectSettingsDraft) -> None:
        if not isinstance(draft, DpiEffectSettingsDraft):
            raise TypeError("draft must be DpiEffectSettingsDraft")
        self._building = True
        self._draft = draft
        selected = draft.value_0 is not None
        self.enable_check.setChecked(selected)

        # Rebuild the known option lists so a previous unknown-value entry does
        # not remain visible after another profile is loaded.
        self.effect_combo.clear()
        for code in (1, 2, 0):
            self.effect_combo.addItem(DPI_EFFECT_MODE_LABELS[code], code)
        self.light_combo.clear()
        for index, raw_code in enumerate(DPI_EFFECT_LIGHT_CODES, start=1):
            self.light_combo.addItem(f"Уровень {index}", raw_code)

        if draft.value_0 is not None:
            mode_label = dpi_effect_mode_label(draft.value_0)
            self._select_or_add_raw(
                self.effect_combo,
                draft.value_0,
                unknown_label=f"{mode_label} · сохранить код",
            )
        else:
            self.effect_combo.setCurrentIndex(0)

        if draft.value_1 is not None:
            light_index = dpi_effect_light_index(draft.value_1)
            light_label = (
                f"Уровень {light_index}"
                if light_index is not None
                else f"Неизвестный код яркости · 0x{draft.value_1:02X}"
            )
            self._select_or_add_raw(
                self.light_combo,
                draft.value_1,
                unknown_label=f"{light_label} · сохранить код",
            )
        else:
            self.light_combo.setCurrentIndex(0)

        self.speed_spin.setValue(draft.value_2 or 0)
        self._update_control_state()
        self._building = False
        self._update_status()

    def reset_draft(self) -> None:
        self.set_draft(DpiEffectSettingsDraft.unknown())
        self.draft_changed.emit(self._draft)

    def _update_status(self) -> None:
        if not self.enable_check.isChecked():
            self.status_label.setText("Значения не считаны / не выбраны")
            return
        mode_code = self.effect_combo.currentData()
        if mode_code == 0:
            self.status_label.setText("DPI Effect выключен · сохраняются остальные поля")
            return
        mode_label = dpi_effect_mode_label(mode_code)
        light_raw = self.light_combo.currentData()
        light_index = dpi_effect_light_index(light_raw) if isinstance(light_raw, int) else None
        light_text = f"яркость {light_index}/10" if light_index is not None else f"яркость 0x{light_raw:02X}"
        self.status_label.setText(
            f"{mode_label} · {light_text} · скорость 0x{self.speed_spin.value():02X}"
        )

    def export_draft(self, path: str | Path) -> Path:
        return self.current_draft().save_json(path)

    def _choose_import(self) -> None:
        path, _ = QFileDialog.getOpenFileName(
            self, "Открыть DPI Effect JSON", str(Path.home()), "JSON files (*.json)"
        )
        if not path:
            return
        try:
            self.set_draft(DpiEffectSettingsDraft.load_json(path))
            self.draft_changed.emit(self._draft)
        except (OSError, ValueError, TypeError) as error:
            QMessageBox.critical(self, "Ошибка импорта DPI Effect", str(error))

    def _choose_export(self) -> None:
        path, _ = QFileDialog.getSaveFileName(
            self,
            "Экспортировать DPI Effect JSON",
            str(Path.home() / "phantom-dpi-effect.json"),
            "JSON files (*.json)",
        )
        if not path:
            return
        try:
            self.export_draft(path)
        except (OSError, ValueError, TypeError) as error:
            QMessageBox.critical(self, "Ошибка экспорта DPI Effect", str(error))


__all__ = ["DpiEffectSettingsPage"]
