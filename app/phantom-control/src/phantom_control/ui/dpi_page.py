from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import Qt, Signal
from PySide6.QtGui import QColor
from PySide6.QtWidgets import (
    QColorDialog,
    QComboBox,
    QFileDialog,
    QFormLayout,
    QFrame,
    QHBoxLayout,
    QHeaderView,
    QLabel,
    QMessageBox,
    QPushButton,
    QScrollArea,
    QSpinBox,
    QTableWidget,
    QTableWidgetItem,
    QVBoxLayout,
    QWidget,
)

from phantom_control.driver_config import DriverConfigError, load_driver_ini
from phantom_control.protocol.dpi_draft import (
    DPI_CPI_STEP,
    DPI_MAX_CPI,
    DPI_MIN_CPI,
    DPI_STAGE_LIMIT,
    DpiSettingsDraft,
    DpiStageDraft,
)


class DpiSettingsPage(QWidget):
    """Editable DPI template/draft. It never reads or writes the mouse."""

    draft_changed = Signal(object)
    apply_requested = Signal()
    apply_matugen_color_requested = Signal(str)

    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self._building = True
        self._draft = DpiSettingsDraft.factory_template()
        self._device_read_status = "Состояние мыши не считано"
        self._matugen_color: str | None = None
        self._build_ui()
        self._connect_changes()
        self.set_draft(self._draft)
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
        scroll.setObjectName("DpiScrollArea")
        scroll.setWidgetResizable(True)
        scroll.setFrameShape(QFrame.Shape.NoFrame)

        content = QWidget()
        content.setObjectName("DpiPageContent")
        layout = QVBoxLayout(content)
        layout.setContentsMargins(0, 0, 6, 0)
        layout.setSpacing(14)

        header, header_layout = self._card(
            "Профиль DPI",
            "Значения ниже — редактируемый локальный черновик. Они не считываются "
            "автоматически и сами по себе не применяются к мыши; отдельная кнопка "
            "записи требует подтверждения. Можно загрузить Cfg.ini оригинального "
            "драйвера или открыть ранее сохранённый JSON.",
        )
        status_row = QHBoxLayout()
        self.status_label = QLabel("Значения устройства неизвестны")
        self.status_label.setObjectName("StatusPill")
        self.source_label = QLabel("Заводской шаблон Cfg.ini")
        self.source_label.setObjectName("ModePill")
        status_row.addWidget(self.status_label)
        status_row.addWidget(self.source_label)
        status_row.addStretch(1)
        header_layout.addLayout(status_row)
        layout.addWidget(header)

        stages_card, stages_layout = self._card(
            "DPI-ступени",
            "PAW3395: настройки хранятся отдельно для X и Y. Интерфейс поддерживает до восьми ступеней; "
            "цвет используется как индикатор выбранной ступени.",
        )
        controls = QHBoxLayout()
        self.stage_count_spin = QSpinBox()
        self.stage_count_spin.setObjectName("DpiStageCountSpin")
        self.stage_count_spin.setRange(1, DPI_STAGE_LIMIT)
        self.stage_count_spin.setValue(6)
        self.stage_count_spin.setSuffix(" ступ.")
        controls.addWidget(QLabel("Количество ступеней"))
        controls.addWidget(self.stage_count_spin)
        controls.addSpacing(18)

        self.active_stage_combo = QComboBox()
        self.active_stage_combo.setObjectName("DpiActiveStageCombo")
        self.active_stage_combo.addItem("Не задано / неизвестно", None)
        controls.addWidget(QLabel("Активная ступень в черновике"))
        controls.addWidget(self.active_stage_combo, 1)
        stages_layout.addLayout(controls)

        self.stage_table = QTableWidget(0, 4)
        self.stage_table.setObjectName("DpiStageTable")
        self.stage_table.setHorizontalHeaderLabels(
            ("Ступень", "Ось X · CPI", "Ось Y · CPI", "Цвет индикатора")
        )
        self.stage_table.verticalHeader().setVisible(False)
        self.stage_table.setAlternatingRowColors(False)
        self.stage_table.setShowGrid(False)
        self.stage_table.setSelectionMode(QTableWidget.SelectionMode.NoSelection)
        self.stage_table.setEditTriggers(QTableWidget.EditTrigger.NoEditTriggers)
        self.stage_table.horizontalHeader().setSectionResizeMode(
            0, QHeaderView.ResizeMode.ResizeToContents
        )
        self.stage_table.horizontalHeader().setSectionResizeMode(
            1, QHeaderView.ResizeMode.Stretch
        )
        self.stage_table.horizontalHeader().setSectionResizeMode(
            2, QHeaderView.ResizeMode.Stretch
        )
        self.stage_table.horizontalHeader().setSectionResizeMode(
            3, QHeaderView.ResizeMode.Stretch
        )
        self.stage_table.setMinimumHeight(300)
        stages_layout.addWidget(self.stage_table)

        stage_note = QLabel(
            "CPI ограничен 50–26000 с шагом 50 согласно преобразованию DPI PAW3395 и Sensor3395Max "
            "из Cfg.ini. Это предел интерфейса драйвера, а не утверждение о максимуме сенсора. "
            "При увеличении количества ступеней новая строка копирует предыдущую как стартовый шаблон."
        )
        stage_note.setObjectName("InlineNote")
        stage_note.setWordWrap(True)
        stages_layout.addWidget(stage_note)
        layout.addWidget(stages_card)

        action_card, action_layout = self._card(
            "Импорт и экспорт",
            "Cfg.ini содержит заводские/драйверные значения, а не обязательно текущую конфигурацию мыши. "
            "JSON хранит только локальный черновик и явно указывает его источник.",
        )
        actions = QHBoxLayout()
        self.import_ini_button = QPushButton("Загрузить Cfg.ini…")
        self.import_ini_button.setObjectName("SecondaryButton")
        self.import_json_button = QPushButton("Открыть JSON…")
        self.import_json_button.setObjectName("SecondaryButton")
        self.export_button = QPushButton("Экспортировать JSON…")
        self.export_button.setObjectName("PrimaryButton")
        self.reset_button = QPushButton("Сбросить шаблон")
        self.reset_button.setObjectName("SecondaryButton")
        self.apply_button = QPushButton("Применить DPI к мыши…")
        self.apply_button.setObjectName("PrimaryButton")
        self.matugen_color_button = QPushButton("Применить цвет Matugen ко всем DPI-индикаторам…")
        self.matugen_color_button.setObjectName("SecondaryButton")
        self.matugen_color_button.setEnabled(False)
        self.matugen_color_button.setToolTip(
            "Записать цвет Accent из Matugen во все настроенные DPI-индикаторы. "
            "Числа DPI, выбранная ступень и неиспользуемые слоты останутся без изменений."
        )
        for button in (
            self.import_ini_button,
            self.import_json_button,
            self.export_button,
            self.reset_button,
        ):
            actions.addWidget(button)
        actions.addWidget(self.matugen_color_button)
        actions.addWidget(self.apply_button)
        action_layout.addLayout(actions)
        layout.addWidget(action_card)

        notice = QLabel(
            "Безопасный режим: редактирование, импорт и экспорт работают только с локальными данными. "
            "Запись DPI выполняется только после явного подтверждения, свежего preflight и независимого read-back. "
            "Активная ступень в этом окне — желаемое значение черновика, а не подтверждённое состояние устройства. "
            "Отдельная операция Matugen меняет только цвета настроенных DPI-индикаторов."
        )
        notice.setObjectName("ReadOnlyNotice")
        notice.setWordWrap(True)
        layout.addWidget(notice)
        layout.addStretch(1)

        scroll.setWidget(content)
        outer.addWidget(scroll)

    def _connect_changes(self) -> None:
        self.stage_count_spin.valueChanged.connect(self._on_stage_count_changed)
        self.active_stage_combo.currentIndexChanged.connect(self._on_controls_changed)
        self.import_ini_button.clicked.connect(self._choose_ini_path)
        self.import_json_button.clicked.connect(self._choose_json_path)
        self.export_button.clicked.connect(self._choose_export_path)
        self.reset_button.clicked.connect(self.reset_template)
        self.apply_button.clicked.connect(self.apply_requested)
        self.matugen_color_button.clicked.connect(self._request_matugen_color_apply)

    @staticmethod
    def _make_cpi_spin(value: int, name: str) -> QSpinBox:
        spin = QSpinBox()
        spin.setObjectName(name)
        spin.setRange(DPI_MIN_CPI, DPI_MAX_CPI)
        spin.setSingleStep(DPI_CPI_STEP)
        spin.setSuffix(" CPI")
        spin.setValue(value)
        spin.setAlignment(Qt.AlignmentFlag.AlignRight)
        return spin

    @staticmethod
    def _color_text(hex_color: str) -> str:
        color = QColor(hex_color)
        luminance = (0.299 * color.red() + 0.587 * color.green() + 0.114 * color.blue())
        return "#111111" if luminance > 150 else "#FFFFFF"

    def _make_color_button(self, row: int, hex_color: str) -> QPushButton:
        button = QPushButton(hex_color.upper())
        button.setObjectName("DpiColorButton")
        button.setMinimumHeight(34)
        button.setCursor(Qt.CursorShape.PointingHandCursor)
        button.setStyleSheet(
            "QPushButton {"
            f" background-color: {hex_color}; color: {self._color_text(hex_color)};"
            " border: 1px solid palette(midlight); border-radius: 7px; padding: 5px 9px;"
            "} QPushButton:hover { border: 2px solid palette(highlight); }"
        )
        button.clicked.connect(lambda _checked=False, index=row: self._choose_stage_color(index))
        return button

    def _rebuild_table(self, draft: DpiSettingsDraft) -> None:
        self.stage_table.setRowCount(len(draft.stages))
        for index, stage in enumerate(draft.stages):
            number = QTableWidgetItem(f"DPI {index + 1}")
            number.setFlags(number.flags() & ~Qt.ItemFlag.ItemIsEditable)
            number.setTextAlignment(Qt.AlignmentFlag.AlignCenter)
            self.stage_table.setItem(index, 0, number)

            x_spin = self._make_cpi_spin(stage.x_cpi, f"DpiStage{index + 1}X")
            y_spin = self._make_cpi_spin(stage.y_cpi, f"DpiStage{index + 1}Y")
            x_spin.valueChanged.connect(self._on_controls_changed)
            y_spin.valueChanged.connect(self._on_controls_changed)
            self.stage_table.setCellWidget(index, 1, x_spin)
            self.stage_table.setCellWidget(index, 2, y_spin)
            self.stage_table.setCellWidget(index, 3, self._make_color_button(index, stage.normalized_color))
            self.stage_table.setRowHeight(index, 52)

        self._rebuild_active_combo(draft.active_stage_index)

    def _rebuild_active_combo(self, active_stage_index: int | None) -> None:
        self.active_stage_combo.blockSignals(True)
        self.active_stage_combo.clear()
        self.active_stage_combo.addItem("Не задано / неизвестно", None)
        for index in range(self.stage_table.rowCount()):
            self.active_stage_combo.addItem(f"DPI {index + 1}", index)
        selected = self.active_stage_combo.findData(active_stage_index)
        self.active_stage_combo.setCurrentIndex(max(0, selected))
        self.active_stage_combo.blockSignals(False)

    def current_draft(self) -> DpiSettingsDraft:
        stages: list[DpiStageDraft] = []
        for index in range(self.stage_table.rowCount()):
            x_spin = self.stage_table.cellWidget(index, 1)
            y_spin = self.stage_table.cellWidget(index, 2)
            color_button = self.stage_table.cellWidget(index, 3)
            if not isinstance(x_spin, QSpinBox) or not isinstance(y_spin, QSpinBox):
                raise RuntimeError(f"DPI stage {index + 1} controls are incomplete")
            color = color_button.text() if isinstance(color_button, QPushButton) else "#000000"
            stages.append(DpiStageDraft(x_spin.value(), y_spin.value(), color))
        return DpiSettingsDraft(
            stages=tuple(stages),
            active_stage_index=self.active_stage_combo.currentData(),
            source=self._draft.source,
        )

    def _on_controls_changed(self, *_args) -> None:
        if self._building:
            return
        self._draft = self.current_draft()
        if self._draft.source == "factory-cfg-template":
            self._draft = DpiSettingsDraft(
                stages=self._draft.stages,
                active_stage_index=self._draft.active_stage_index,
                source="manual-draft-from-factory-template",
            )
        self._update_status()
        self.draft_changed.emit(self._draft)

    def _on_stage_count_changed(self, count: int) -> None:
        if self._building:
            return
        old = self.current_draft()
        stages = list(old.stages[:count])
        while len(stages) < count:
            # Adding a stage duplicates the previous row as an editable starting point.
            stages.append(stages[-1])
        active = old.active_stage_index if old.active_stage_index is not None and old.active_stage_index < count else None
        self._draft = DpiSettingsDraft(
            stages=tuple(stages),
            active_stage_index=active,
            source="manual-draft",
        )
        self._building = True
        self._rebuild_table(self._draft)
        self._building = False
        self._update_status()
        self.draft_changed.emit(self._draft)

    def set_stage_color(self, index: int, color: str) -> None:
        if not 0 <= index < self.stage_table.rowCount():
            raise IndexError("DPI stage index is out of range")
        if not isinstance(color, str) or not QColor(color).isValid() or not color.startswith("#"):
            raise ValueError("color must be a valid #RRGGBB value")
        normalized = QColor(color).name(QColor.NameFormat.HexRgb).upper()
        button = self.stage_table.cellWidget(index, 3)
        if not isinstance(button, QPushButton):
            raise RuntimeError(f"DPI stage {index + 1} color control is missing")
        button.setText(normalized)
        button.setStyleSheet(
            "QPushButton {"
            f" background-color: {normalized}; color: {self._color_text(normalized)};"
            " border: 1px solid palette(midlight); border-radius: 7px; padding: 5px 9px;"
            "} QPushButton:hover { border: 2px solid palette(highlight); }"
        )
        self._on_controls_changed()

    def _choose_stage_color(self, index: int) -> None:
        button = self.stage_table.cellWidget(index, 3)
        if not isinstance(button, QPushButton):
            return
        selected = QColorDialog.getColor(QColor(button.text()), self, f"Цвет DPI {index + 1}")
        if selected.isValid():
            self.set_stage_color(index, selected.name(QColor.NameFormat.HexRgb))

    def set_draft(self, draft: DpiSettingsDraft) -> None:
        if not isinstance(draft, DpiSettingsDraft):
            raise TypeError("draft must be DpiSettingsDraft")
        self._building = True
        self.stage_count_spin.setValue(len(draft.stages))
        self._draft = draft
        self._rebuild_table(draft)
        self._building = False
        self._update_status()

    def reset_template(self) -> None:
        self.set_draft(DpiSettingsDraft.factory_template())
        self.draft_changed.emit(self._draft)

    def import_driver_ini(self, path: str | Path) -> DpiSettingsDraft:
        configuration = load_driver_ini(path)
        device = configuration.find_device(sensor_id=0x3395, cid=0x2C, mid=0x04)
        draft = DpiSettingsDraft.from_driver_device_config(device)
        self.set_draft(draft)
        self.status_label.setText(f"Загружен шаблон из {device.section_name}")
        self.draft_changed.emit(draft)
        return draft

    def import_json(self, path: str | Path) -> DpiSettingsDraft:
        draft = DpiSettingsDraft.load_json(path)
        self.set_draft(draft)
        self.draft_changed.emit(draft)
        return draft

    def export_json(self, path: str | Path) -> Path:
        return self.current_draft().save_json(path)

    def set_matugen_color(self, color: str | None) -> None:
        """Store the latest Matugen accent for an explicit DPI-indicator apply."""
        normalized: str | None = None
        if color is not None:
            parsed = QColor(color)
            if not parsed.isValid():
                raise ValueError("Matugen color must be a valid QColor")
            normalized = parsed.name(QColor.NameFormat.HexRgb).upper()
        self._matugen_color = normalized
        if normalized is None:
            self.matugen_color_button.setText("Цвет Matugen не найден")
            self.matugen_color_button.setEnabled(False)
            self.matugen_color_button.setToolTip("Сначала обновите палитру Matugen на странице «Обзор».")
            return
        self.matugen_color_button.setText(f"Matugen {normalized} → DPI-индикаторы…")
        self.matugen_color_button.setEnabled(True)
        self.matugen_color_button.setToolTip(
            f"После подтверждения установить {normalized} для всех настроенных DPI-ступеней. "
            "DPI, активная ступень и неиспользуемые слоты не изменятся."
        )

    def _request_matugen_color_apply(self) -> None:
        if self._matugen_color is not None:
            self.apply_matugen_color_requested.emit(self._matugen_color)

    def set_device_read_status(self, status: str) -> None:
        """Update the latest explicit EEPROM read, independently from local draft data."""
        if not isinstance(status, str) or not status.strip():
            raise ValueError("status must be a non-empty string")
        self._device_read_status = status.strip()
        self.status_label.setText(self._device_read_status)

    def _update_status(self) -> None:
        source = self._draft.source
        labels = {
            "factory-cfg-template": "Заводской шаблон Cfg.ini",
            "driver-config-import": "Импортировано из Cfg.ini",
            "manual-draft-from-factory-template": "Изменённый заводской шаблон",
            "manual-draft": "Локальный черновик",
            "json-import": "Импортированный JSON",
        }
        self.source_label.setText(labels.get(source, source))
        self.status_label.setText(self._device_read_status)

    def _choose_ini_path(self) -> None:
        path, _ = QFileDialog.getOpenFileName(
            self,
            "Загрузить Cfg.ini оригинального драйвера",
            str(Path.home() / "Downloads"),
            "INI files (Cfg.ini *.ini);;All files (*)",
        )
        if not path:
            return
        try:
            self.import_driver_ini(path)
        except (OSError, UnicodeError, DriverConfigError, ValueError, TypeError) as exc:
            QMessageBox.critical(self, "Ошибка импорта Cfg.ini", str(exc))
            return
        QMessageBox.information(
            self,
            "Шаблон загружен",
            "Параметры DPI импортированы из Cfg.ini. Это настройки драйвера, "
            "а не считанное состояние мыши.",
        )

    def _choose_json_path(self) -> None:
        path, _ = QFileDialog.getOpenFileName(
            self, "Открыть DPI-черновик", str(Path.home()), "JSON files (*.json)"
        )
        if not path:
            return
        try:
            self.import_json(path)
        except (OSError, ValueError, TypeError) as exc:
            QMessageBox.critical(self, "Ошибка импорта JSON", str(exc))
            return
        QMessageBox.information(self, "Черновик загружен", "Локальный DPI-черновик загружен. К мыши он не применён.")

    def _choose_export_path(self) -> None:
        path, _ = QFileDialog.getSaveFileName(
            self,
            "Экспорт DPI-черновика",
            str(Path.home() / "phantom-dpi-draft.json"),
            "JSON files (*.json)",
        )
        if not path:
            return
        try:
            destination = self.export_json(path)
        except (OSError, ValueError, TypeError) as exc:
            QMessageBox.critical(self, "Ошибка экспорта JSON", str(exc))
            return
        QMessageBox.information(
            self,
            "Черновик сохранён",
            f"Сохранено в:\n{destination}\n\nЭто локальный черновик, не применённый к мыши.",
        )


__all__ = ["DpiSettingsPage"]
