from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import Qt, Signal
from PySide6.QtWidgets import (
    QFileDialog,
    QFormLayout,
    QFrame,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QMessageBox,
    QPushButton,
    QScrollArea,
    QTextEdit,
    QVBoxLayout,
    QWidget,
)


class ProfileManagerPage(QWidget):
    """UI for saving/loading complete local profiles as portable JSON files."""

    save_requested = Signal(str, str, str)
    load_requested = Signal(str)
    metadata_changed = Signal()
    device_capture_requested = Signal()
    import_device_snapshot_requested = Signal()

    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self._last_path: Path | None = None
        self._build_ui()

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
        scroll.setObjectName("ProfileScrollArea")
        scroll.setWidgetResizable(True)
        scroll.setFrameShape(QFrame.Shape.NoFrame)
        content = QWidget()
        content.setObjectName("ProfilePageContent")
        root = QVBoxLayout(content)
        root.setContentsMargins(0, 0, 6, 0)
        root.setSpacing(14)

        header, header_layout = self._card(
            "Профили Phantom PRO",
            "Один файл объединяет DPI, подсветку, назначения кнопок и параметры сенсора. "
            "Профиль переносим между установками Phantom Control и не зависит от текущей палитры Matugen.",
        )
        self.status_label = QLabel("Нет активного файла профиля")
        self.status_label.setObjectName("StatusPill")
        header_layout.addWidget(self.status_label)
        root.addWidget(header)

        details, details_layout = self._card(
            "Метаданные профиля",
            "Название и описание относятся к локальному файлу, а не к имени профиля внутри прошивки мыши.",
        )
        form = QFormLayout()
        form.setHorizontalSpacing(18)
        form.setVerticalSpacing(12)
        self.name_edit = QLineEdit("Мой профиль")
        self.name_edit.setObjectName("ProfileNameEdit")
        self.name_edit.setMaxLength(80)
        self.description_edit = QTextEdit()
        self.description_edit.setObjectName("ProfileDescriptionEdit")
        self.description_edit.setPlaceholderText("Например: повседневный профиль, низкий LOD…")
        self.description_edit.setMaximumHeight(88)
        form.addRow("Название", self.name_edit)
        form.addRow("Описание", self.description_edit)
        details_layout.addLayout(form)
        root.addWidget(details)

        summary, summary_layout = self._card(
            "Содержимое текущих черновиков",
            "Сводка обновляется при изменении любой страницы. Неизвестные значения сохраняются как неизвестные.",
        )
        self.summary_label = QLabel("DPI · Подсветка · Кнопки · Сенсор")
        self.summary_label.setObjectName("ProfileSummary")
        self.summary_label.setWordWrap(True)
        summary_layout.addWidget(self.summary_label)
        root.addWidget(summary)

        device_card, device_layout = self._card(
            "Состояние реальной мыши",
            "Чтение запускается только вручную. Программа использует HID-интерфейс IF01 и отправляет только "
            "EEPROM Read (0x08). Запись Main RGB (0x07) выполняется отдельно на странице «Подсветка» по явному "
            "подтверждению; остальные настройки и команда 0x09 не записываются. "
            "CheckPsd (0x01) запускается отдельно через CLI по явному подтверждению.",
        )
        self.device_capture_status = QLabel("Мышь ещё не считывалась")
        self.device_capture_status.setObjectName("StatusPill")
        self.device_capture_summary = QLabel(
            "Реальные настройки неизвестны. Локальные черновики не являются снимком устройства."
        )
        self.device_capture_summary.setObjectName("ProfileSummary")
        self.device_capture_summary.setWordWrap(True)
        self.device_capture_path = QLabel("Файл снимка ещё не создан")
        self.device_capture_path.setObjectName("SourcePath")
        self.device_capture_path.setWordWrap(True)
        self.device_capture_path.setTextInteractionFlags(Qt.TextInteractionFlag.TextSelectableByMouse)
        capture_actions = QHBoxLayout()
        self.capture_device_button = QPushButton("Считать настройки мыши…")
        self.capture_device_button.setObjectName("PrimaryButton")
        self.import_device_button = QPushButton("Перенести в редакторы")
        self.import_device_button.setObjectName("SecondaryButton")
        self.import_device_button.setEnabled(False)
        capture_actions.addWidget(self.capture_device_button)
        capture_actions.addWidget(self.import_device_button)
        capture_actions.addStretch(1)
        device_layout.addWidget(self.device_capture_status)
        device_layout.addWidget(self.device_capture_summary)
        device_layout.addLayout(capture_actions)
        device_layout.addWidget(self.device_capture_path)
        root.addWidget(device_card)

        actions, actions_layout = self._card(
            "Сохранение и загрузка",
            "Сохранение создаёт JSON-файл на диске. Загрузка заменяет локальные черновики во всех редакторах. "
            "Ни одна из этих операций не обращается к HID и не изменяет EEPROM.",
        )
        buttons = QHBoxLayout()
        self.save_button = QPushButton("Сохранить профиль…")
        self.save_button.setObjectName("PrimaryButton")
        self.open_button = QPushButton("Открыть профиль…")
        self.open_button.setObjectName("SecondaryButton")
        buttons.addWidget(self.save_button)
        buttons.addWidget(self.open_button)
        buttons.addStretch(1)
        actions_layout.addLayout(buttons)
        self.path_label = QLabel("Файл ещё не выбран")
        self.path_label.setObjectName("SourcePath")
        self.path_label.setWordWrap(True)
        self.path_label.setTextInteractionFlags(Qt.TextInteractionFlag.TextSelectableByMouse)
        actions_layout.addWidget(self.path_label)
        root.addWidget(actions)

        warning = QLabel(
            "Локальный профиль ≠ профиль в мыши. Чтение EEPROM доступно по отдельному подтверждению; "
            "запись в мышь выполняется отдельными подтверждаемыми операциями "
            "для Main RGB, Logo RGB, DPI, DPI Effect, KeyMatrix и сенсорных "
            "настроек. Сохранение и загрузка JSON не отправляют команды устройству."
        )
        warning.setObjectName("ReadOnlyNotice")
        warning.setWordWrap(True)
        root.addWidget(warning)
        root.addStretch(1)
        scroll.setWidget(content)
        outer.addWidget(scroll)

        self.save_button.clicked.connect(self._choose_save_path)
        self.open_button.clicked.connect(self._choose_open_path)
        self.capture_device_button.clicked.connect(self.device_capture_requested)
        self.import_device_button.clicked.connect(self.import_device_snapshot_requested)
        self.name_edit.textEdited.connect(self.metadata_changed)
        self.description_edit.textChanged.connect(self.metadata_changed)

    def _choose_save_path(self) -> None:
        suggested_name = self.name_edit.text().strip() or "phantom-profile"
        safe_name = "".join(char if char.isalnum() or char in "-_ " else "_" for char in suggested_name)
        safe_name = safe_name.strip().replace(" ", "-") or "phantom-profile"
        default_path = self._last_path or (Path.home() / f"{safe_name}.phantom.json")
        path, _ = QFileDialog.getSaveFileName(
            self,
            "Сохранить профиль Phantom Control",
            str(default_path),
            "Phantom Control profile (*.phantom.json *.json)",
        )
        if path:
            if not Path(path).suffix:
                path += ".phantom.json"
            self.save_requested.emit(
                self.name_edit.text().strip(),
                self.description_edit.toPlainText().strip(),
                path,
            )

    def _choose_open_path(self) -> None:
        start = self._last_path.parent if self._last_path else Path.home()
        path, _ = QFileDialog.getOpenFileName(
            self,
            "Открыть профиль Phantom Control",
            str(start),
            "Phantom Control profile (*.phantom.json *.json)",
        )
        if path:
            self.load_requested.emit(path)

    def set_profile_info(self, name: str, description: str, path: str | Path | None) -> None:
        name_blocked = self.name_edit.blockSignals(True)
        description_blocked = self.description_edit.blockSignals(True)
        try:
            self.name_edit.setText(name)
            self.description_edit.setPlainText(description)
        finally:
            self.name_edit.blockSignals(name_blocked)
            self.description_edit.blockSignals(description_blocked)
        self._last_path = Path(path).expanduser() if path else None
        self.path_label.setText(str(self._last_path) if self._last_path else "Файл ещё не выбран")

    def set_status(self, text: str) -> None:
        self.status_label.setText(text)

    def set_summary(self, text: str) -> None:
        self.summary_label.setText(text)

    def set_device_capture_running(self, running: bool) -> None:
        self.capture_device_button.setEnabled(not running)
        if running:
            self._device_capture_profile = None
            self.import_device_button.setEnabled(False)
            self.device_capture_status.setText("Подготовка чтения EEPROM…")
            self.device_capture_path.setText("")
        else:
            self.import_device_button.setEnabled(getattr(self, "_device_capture_profile", None) is not None)

    def set_device_capture_progress(self, current: int, total: int, detail: str) -> None:
        self.device_capture_status.setText(f"Чтение EEPROM · {current}/{total}")
        self.device_capture_summary.setText(detail)

    def set_device_capture_error(self, message: str) -> None:
        self.device_capture_status.setText("Не удалось считать настройки")
        self.device_capture_summary.setText(message)
        self.import_device_button.setEnabled(False)

    def set_device_capture_result(self, profile, path: str) -> None:
        self._device_capture_profile = profile
        decoded, errors = profile.decode()
        details = [
            f"Получено областей: {len(profile.available_regions)} из "
            f"{len(profile.available_regions) + len(profile.missing_regions)}",
            f"Прочитано EEPROM: {sum(len(value) for value in profile.raw_regions.values())} байт",
            f"Успешно распознано блоков: {len(decoded)}",
        ]
        if errors:
            details.append(f"Ошибки декодирования: {len(errors)} (raw-данные сохранены)")
        if profile.identity.cid is None or profile.identity.mid is None:
            details.append("CID/MID не запрашивались; идентификация выполнена по USB VID/PID")
        self.device_capture_status.setText("Снимок EEPROM получен · только чтение")
        self.device_capture_summary.setText("\n".join(details))
        self.device_capture_path.setText(path or "Снимок не сохранён в файл")
        self.import_device_button.setEnabled(True)

    def device_capture_profile(self):
        return getattr(self, "_device_capture_profile", None)


__all__ = ["ProfileManagerPage"]
