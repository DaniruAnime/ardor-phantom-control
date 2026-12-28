from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import Qt, Signal
from PySide6.QtWidgets import (
    QComboBox,
    QFileDialog,
    QFrame,
    QHBoxLayout,
    QHeaderView,
    QLabel,
    QMessageBox,
    QPushButton,
    QScrollArea,
    QTableWidget,
    QTableWidgetItem,
    QVBoxLayout,
    QWidget,
)

from phantom_control.protocol.buttons_draft import (
    BUTTON_SLOT_COUNT,
    ButtonSettingsDraft,
    available_static_actions,
)


class ButtonSettingsPage(QWidget):
    """Local-only KeyMatrix editor for statically reversible button actions."""

    draft_changed = Signal(object)
    apply_requested = Signal()

    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self._building = True
        self._draft = ButtonSettingsDraft.unknown()
        self._combos: list[QComboBox] = []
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
        scroll.setObjectName("ButtonsScrollArea")
        scroll.setWidgetResizable(True)
        scroll.setFrameShape(QFrame.Shape.NoFrame)

        content = QWidget()
        content.setObjectName("ButtonsPageContent")
        layout = QVBoxLayout(content)
        layout.setContentsMargins(0, 0, 6, 0)
        layout.setSpacing(14)

        header, header_layout = self._card(
            "Назначения кнопок · KeyMatrix",
            "Выбирайте понятное действие для каждого из 16 слотов. Служебный DWORD показан отдельно "
            "только для диагностики и сохраняется автоматически; понимать его формат не требуется. "
            "Штатный драйвер связывает записи профиля со слотами EEPROM по таблице из Cfg.ini "
            "(запись K4 пишется в 5-й слот, K5 — в 4-й, остальные из K1–K10 — по порядку); "
            "соответствие слотов физическим кнопкам корпуса пока не установлено.",
        )
        status_row = QHBoxLayout()
        self.status_label = QLabel("Назначения устройства неизвестны")
        self.status_label.setObjectName("StatusPill")
        self.source_label = QLabel("Пустой локальный черновик")
        self.source_label.setObjectName("ModePill")
        status_row.addWidget(self.status_label)
        status_row.addWidget(self.source_label)
        status_row.addStretch(1)
        header_layout.addLayout(status_row)
        layout.addWidget(header)

        slots_card, slots_layout = self._card(
            "Слоты KeyMatrix",
            "Доступны только действия, для которых прямое и обратное преобразования драйвера подтверждены и дают "
            "одинаковый major/minor. Контекстные комбинации, тройной клик с параметрами и макросы пока нельзя назначить безопасно.",
        )
        self.slot_table = QTableWidget(BUTTON_SLOT_COUNT, 3)
        self.slot_table.setObjectName("ButtonSlotTable")
        self.slot_table.setHorizontalHeaderLabels(
            ("Слот EEPROM", "Служебное значение", "Действие")
        )
        self.slot_table.verticalHeader().setVisible(False)
        self.slot_table.setShowGrid(False)
        self.slot_table.setAlternatingRowColors(False)
        self.slot_table.setSelectionMode(QTableWidget.SelectionMode.NoSelection)
        self.slot_table.setEditTriggers(QTableWidget.EditTrigger.NoEditTriggers)
        header_view = self.slot_table.horizontalHeader()
        header_view.setSectionResizeMode(0, QHeaderView.ResizeMode.ResizeToContents)
        header_view.setSectionResizeMode(1, QHeaderView.ResizeMode.Stretch)
        header_view.setSectionResizeMode(2, QHeaderView.ResizeMode.Stretch)
        self.slot_table.setMinimumHeight(520)
        self.slot_table.setRowCount(BUTTON_SLOT_COUNT)
        slots_layout.addWidget(self.slot_table)
        layout.addWidget(slots_card)

        actions_card, actions_layout = self._card(
            "Импорт и экспорт",
            "Можно открыть 64-байтовый бинарный дамп KeyMatrix или JSON-черновик. Экспорт JSON сохраняет как исходные "
            "DWORD, так и предложенные изменения. Никаких EEPROM-запросов не выполняется.",
        )
        buttons = QHBoxLayout()
        self.import_binary_button = QPushButton("Импортировать KeyMatrix.bin…")
        self.import_binary_button.setObjectName("SecondaryButton")
        self.import_json_button = QPushButton("Открыть JSON…")
        self.import_json_button.setObjectName("SecondaryButton")
        self.export_json_button = QPushButton("Экспорт JSON…")
        self.export_json_button.setObjectName("PrimaryButton")
        self.restore_button = QPushButton("Отменить изменения")
        self.restore_button.setObjectName("SecondaryButton")
        self.apply_button = QPushButton("Применить KeyMatrix к мыши…")
        self.apply_button.setObjectName("PrimaryButton")
        for button in (
            self.import_binary_button,
            self.import_json_button,
            self.export_json_button,
            self.restore_button,
        ):
            buttons.addWidget(button)
        buttons.addStretch(1)
        buttons.addWidget(self.apply_button)
        actions_layout.addLayout(buttons)
        layout.addWidget(actions_card)

        notice = QLabel(
            "Безопасный режим: изменения сохраняются в локальный черновик. запись EEPROM "
            "KeyMatrix выполняется только после явного подтверждения и read-back. "
            "Неизвестные аппаратные коды сохраняются без изменения; назначение физических слотов ещё проверяется."
        )
        notice.setObjectName("ReadOnlyNotice")
        notice.setWordWrap(True)
        layout.addWidget(notice)
        layout.addStretch(1)

        scroll.setWidget(content)
        outer.addWidget(scroll)

    def _connect_changes(self) -> None:
        self.import_binary_button.clicked.connect(self._choose_binary_path)
        self.import_json_button.clicked.connect(self._choose_json_path)
        self.export_json_button.clicked.connect(self._choose_export_path)
        self.restore_button.clicked.connect(self.restore_changes)
        self.apply_button.clicked.connect(self.apply_requested)

    def _populate_slot_combo(self, combo: QComboBox, slot_index: int) -> None:
        slot = self._draft.slots[slot_index]
        effective = slot.effective_hardware_code
        combo.blockSignals(True)
        combo.clear()
        if slot.original_hardware_code is None:
            combo.addItem("Не считано / сохранить исходное", None)
        else:
            combo.addItem(
                f"Исходное значение · 0x{slot.original_hardware_code:08X}",
                None,
            )

        for option in available_static_actions("ru"):
            combo.addItem(option.label.display_name("ru"), option.hardware_code)
            combo.setItemData(
                combo.count() - 1,
                (
                    f"{option.label.display_name('ru')}\n"
                    f"Служебный код: 0x{option.hardware_code:08X}"
                ),
                Qt.ItemDataRole.ToolTipRole,
            )

        # Unknown existing values remain visible and are preserved as the
        # first (no-change) choice; never coerce them into a guessed action.
        selected = combo.findData(effective) if effective is not None else 0
        if selected < 0 and slot.original_hardware_code is not None:
            label = slot.action_label
            decoded = slot.decoded_action
            if label is not None:
                description = label.display_name("ru")
                if decoded is not None and decoded.parameter is not None:
                    description += f" · параметр 0x{decoded.parameter:04X}"
                combo.setItemText(
                    0,
                    f"{description} · сохранить исходное значение",
                )
            else:
                combo.setItemText(0, "Неизвестный исходный код · сохранить")
            selected = 0
        combo.setCurrentIndex(max(0, selected))
        combo.blockSignals(False)
        combo.setToolTip(
            "Выбор меняет только локальный черновик. Служебный код виден в соседнем столбце; "
            "слот EEPROM не сопоставлен с физической кнопкой."
        )

    def _ensure_table_rows(self) -> None:
        self._combos.clear()
        self.slot_table.setRowCount(BUTTON_SLOT_COUNT)
        for index in range(BUTTON_SLOT_COUNT):
            number = QTableWidgetItem(f"KeyMatrix {index + 1:02d}")
            number.setFlags(number.flags() & ~Qt.ItemFlag.ItemIsEditable)
            number.setToolTip(f"EEPROM address: 0x{0x60 + index * 4:04X}..0x{0x63 + index * 4:04X}")
            self.slot_table.setItem(index, 0, number)

            original = self._draft.slots[index].original_hardware_code
            if original is None:
                original_text = "Не считано"
            else:
                original_text = f"0x{original:08X}"
            original_item = QTableWidgetItem(original_text)
            original_item.setFlags(original_item.flags() & ~Qt.ItemFlag.ItemIsEditable)
            self.slot_table.setItem(index, 1, original_item)

            combo = QComboBox()
            combo.setObjectName(f"ButtonActionSlot{index + 1}")
            combo.setMinimumHeight(34)
            self._populate_slot_combo(combo, index)
            combo.currentIndexChanged.connect(
                lambda _value, slot_index=index, control=combo: self._on_action_changed(slot_index, control)
            )
            self.slot_table.setCellWidget(index, 2, combo)
            self._combos.append(combo)
            self.slot_table.setRowHeight(index, 42)

    def _on_action_changed(self, slot_index: int, combo: QComboBox) -> None:
        if self._building:
            return
        value = combo.currentData()
        if value is None:
            updated = self._draft.restore_slot(slot_index)
        else:
            updated = self._draft.assign(slot_index, int(value))
        self._draft = updated
        self._update_status()
        self.draft_changed.emit(self._draft)

    def set_draft(self, draft: ButtonSettingsDraft) -> None:
        if not isinstance(draft, ButtonSettingsDraft):
            raise TypeError("draft must be a ButtonSettingsDraft")
        self._building = True
        self._draft = draft
        self._ensure_table_rows()
        self._building = False
        self._update_status()

    def current_draft(self) -> ButtonSettingsDraft:
        return self._draft

    def _update_status(self) -> None:
        count = self._draft.modified_count
        unknown = self._draft.has_unknown_original_values
        if unknown and count:
            self.status_label.setText(
                f"Исходные значения не считаны · черновик: {count} назначений"
            )
        elif unknown:
            self.status_label.setText("Исходные значения не считаны")
        elif count:
            self.status_label.setText(f"Локально изменено: {count} из {BUTTON_SLOT_COUNT}")
        else:
            self.status_label.setText("Исходная матрица загружена · без изменений")
        self.source_label.setText(self._draft.source)
        self.restore_button.setEnabled(count > 0)

    def assign_action(self, slot_index: int, hardware_code: int) -> None:
        if not 0 <= slot_index < BUTTON_SLOT_COUNT:
            raise ValueError("slot_index must be in range 0..15")
        self._draft = self._draft.assign(slot_index, hardware_code)
        self._building = True
        self._populate_slot_combo(self._combos[slot_index], slot_index)
        original = self._draft.slots[slot_index].original_hardware_code
        self.slot_table.item(slot_index, 1).setText(
            "Не считано" if original is None else f"0x{original:08X}"
        )
        self._building = False
        self._update_status()
        self.draft_changed.emit(self._draft)

    def restore_changes(self) -> None:
        self.set_draft(self._draft.restore_all())
        self.draft_changed.emit(self._draft)

    def import_binary(self, path: str | Path) -> ButtonSettingsDraft:
        data = Path(path).expanduser().read_bytes()
        draft = ButtonSettingsDraft.from_bytes(data, source=f"binary:{Path(path).name}")
        self.set_draft(draft)
        self.draft_changed.emit(draft)
        return draft

    def import_json(self, path: str | Path) -> ButtonSettingsDraft:
        draft = ButtonSettingsDraft.load_json(path)
        self.set_draft(draft)
        self.draft_changed.emit(draft)
        return draft

    def export_json(self, path: str | Path) -> Path:
        return self._draft.save_json(path)

    def _show_error(self, title: str, error: Exception) -> None:
        QMessageBox.warning(self, title, str(error))

    def _choose_binary_path(self) -> None:
        path, _ = QFileDialog.getOpenFileName(
            self,
            "Открыть бинарный KeyMatrix",
            str(Path.home()),
            "KeyMatrix binary (*.bin *.dat);;All files (*)",
        )
        if not path:
            return
        try:
            self.import_binary(path)
        except (OSError, ValueError, TypeError) as exc:
            self._show_error("Не удалось импортировать KeyMatrix", exc)

    def _choose_json_path(self) -> None:
        path, _ = QFileDialog.getOpenFileName(
            self,
            "Открыть черновик кнопок",
            str(Path.home()),
            "JSON files (*.json);;All files (*)",
        )
        if not path:
            return
        try:
            self.import_json(path)
        except (OSError, ValueError, TypeError) as exc:
            self._show_error("Не удалось открыть JSON", exc)

    def _choose_export_path(self) -> None:
        path, _ = QFileDialog.getSaveFileName(
            self,
            "Экспортировать назначения кнопок",
            str(Path.home() / "phantom-buttons.json"),
            "JSON files (*.json)",
        )
        if not path:
            return
        try:
            self.export_json(path)
        except OSError as exc:
            self._show_error("Не удалось сохранить JSON", exc)


__all__ = ["ButtonSettingsPage"]
