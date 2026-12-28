from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import Qt
from PySide6.QtGui import QFont
from PySide6.QtWidgets import (
    QFileDialog,
    QFrame,
    QHBoxLayout,
    QLabel,
    QMainWindow,
    QPushButton,
    QMessageBox,
    QSizePolicy,
    QStackedWidget,
    QVBoxLayout,
    QWidget,
)

from phantom_control.theme.qtct import QtColorScheme
from phantom_control.ui.theme import MatugenPaletteWatcher, apply_color_scheme
from phantom_control.ui.sensor_page import SensorSettingsPage
from phantom_control.ui.dpi_effect_page import DpiEffectSettingsPage
from phantom_control.ui.dpi_page import DpiSettingsPage
from phantom_control.ui.lighting_page import LightingSettingsPage
from phantom_control.ui.buttons_page import ButtonSettingsPage
from phantom_control.ui.profile_page import ProfileManagerPage
from phantom_control.protocol.local_profile import LocalConfigurationProfile
from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.profile_import import drafts_from_device_profile
from phantom_control.protocol.profiles import MainRgbMode
from phantom_control.ui.device_apply import DeviceSettingsApplyWorker, MainRgbApplyWorker
from phantom_control.ui.device_capture import DeviceCaptureWorker


_PAGE_METADATA: tuple[tuple[str, str], ...] = (
    ("Обзор", "Управление ARDOR GAMING Phantom PRO"),
    ("DPI", "DPI-ступени и цветовые индикаторы"),
    ("Подсветка", "Основная подсветка и логотип"),
    ("Кнопки", "Назначение кнопок и макросы"),
    ("Сенсор", "Параметры сенсора PAW3395"),
    ("DPI Effect", "Raw-параметры эффекта DPI"),
    ("Профили", "Локальные профили устройства"),
)


class ColorSwatch(QFrame):
    def __init__(self, title: str, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self.setObjectName("ColorSwatch")
        self.setMinimumWidth(64)
        self.setSizePolicy(QSizePolicy.Policy.Expanding, QSizePolicy.Policy.Fixed)
        self.setFixedHeight(108)
        layout = QVBoxLayout(self)
        layout.setContentsMargins(0, 0, 0, 0)
        layout.setSpacing(10)
        self.preview = QFrame()
        self.preview.setObjectName("SwatchPreview")
        self.preview.setFixedHeight(48)
        self.preview.setStyleSheet("QFrame#SwatchPreview { border-radius: 9px; border: 1px solid palette(mid); }")
        self.name_label = QLabel(title)
        self.name_label.setObjectName("SwatchName")
        self.name_label.setWordWrap(True)
        self.name_label.setContentsMargins(0, 3, 0, 0)
        self.hex_label = QLabel("—")
        self.hex_label.setObjectName("SwatchHex")
        layout.addWidget(self.preview)
        layout.addWidget(self.name_label)
        layout.addWidget(self.hex_label)

    def set_color(self, color: str) -> None:
        self.preview.setStyleSheet(
            "QFrame#SwatchPreview {"
            f" background-color: {color};"
            " border-radius: 9px; border: 1px solid palette(mid); }"
        )
        self.hex_label.setText(color[-6:])


class MainWindow(QMainWindow):
    def __init__(self, watcher: MatugenPaletteWatcher) -> None:
        super().__init__()
        self.watcher = watcher
        self._nav_buttons: list[QPushButton] = []
        self._sidebar: QFrame | None = None
        self._content_layout: QVBoxLayout | None = None
        self._swatches: dict[str, ColorSwatch] = {}
        self._source_label: QLabel | None = None
        self._theme_status: QLabel | None = None
        self._mode_label: QLabel | None = None
        self._capture_worker: DeviceCaptureWorker | None = None
        self._apply_worker: MainRgbApplyWorker | None = None
        self._generic_apply_worker: DeviceSettingsApplyWorker | None = None
        self._last_main_rgb_outcome = None
        self._latest_device_profile = None
        self._device_status_value: QLabel | None = None
        self._device_status_caption: QLabel | None = None

        self.setWindowTitle("Phantom Control")
        # Compact laptop displays and fractional desktop scaling are supported;
        # individual pages own vertical scrolling.
        self.setMinimumSize(760, 560)
        self.resize(1160, 760)
        self._build_ui()

        self.watcher.palette_changed.connect(self._on_palette_changed)
        self.watcher.status_changed.connect(self._on_theme_status)
        self._on_theme_status(self.watcher.status)
        if self.watcher.scheme is not None:
            self._on_palette_changed(self.watcher.scheme, str(self.watcher.scheme.source or ""))

    def _build_ui(self) -> None:
        central = QWidget()
        central.setObjectName("Root")
        root = QHBoxLayout(central)
        root.setContentsMargins(0, 0, 0, 0)
        root.setSpacing(0)

        sidebar = QFrame()
        sidebar.setObjectName("Sidebar")
        self._sidebar = sidebar
        sidebar.setFixedWidth(224)
        side = QVBoxLayout(sidebar)
        side.setContentsMargins(18, 22, 18, 18)
        side.setSpacing(10)

        brand = QLabel("PHANTOM\nCONTROL")
        brand.setObjectName("Brand")
        brand.setFont(QFont("Sans Serif", 16, QFont.Weight.Bold))
        side.addWidget(brand)

        subtitle = QLabel("ARDOR GAMING · PHANTOM PRO")
        subtitle.setObjectName("SidebarSubtitle")
        side.addWidget(subtitle)
        side.addSpacing(22)

        nav_items = [
            (title, index) for index, (title, _subtitle) in enumerate(_PAGE_METADATA)
        ]
        for title, index in nav_items:
            button = QPushButton(title)
            button.setProperty("navItem", True)
            button.setProperty("navActive", index == 0)
            button.setCursor(Qt.CursorShape.PointingHandCursor)
            button.clicked.connect(lambda _checked=False, page=index: self._select_page(page))
            self._nav_buttons.append(button)
            side.addWidget(button)

        side.addStretch(1)
        device_tag = QLabel("PAW3395  ·  25A7:FA7B / FA7C")
        device_tag.setObjectName("DeviceTag")
        side.addWidget(device_tag)

        content = QWidget()
        content.setObjectName("Content")
        content_layout = QVBoxLayout(content)
        self._content_layout = content_layout
        content_layout.setContentsMargins(28, 22, 28, 24)
        content_layout.setSpacing(18)

        top = QHBoxLayout()
        title_col = QVBoxLayout()
        self._page_title = QLabel("Обзор")
        self._page_title.setObjectName("PageTitle")
        self._page_subtitle = QLabel("Управление ARDOR GAMING Phantom PRO")
        self._page_subtitle.setObjectName("PageSubtitle")
        title_col.addWidget(self._page_title)
        title_col.addWidget(self._page_subtitle)
        top.addLayout(title_col)
        top.addStretch(1)
        self._theme_status = QLabel("Поиск палитры Matugen…")
        self._theme_status.setObjectName("StatusPill")
        top.addWidget(self._theme_status, 0, Qt.AlignmentFlag.AlignVCenter)
        content_layout.addLayout(top)

        self.pages = QStackedWidget()
        self.pages.addWidget(self._build_overview_page())
        self.dpi_page = DpiSettingsPage()
        self.pages.addWidget(self.dpi_page)
        self.lighting_page = LightingSettingsPage()
        self.pages.addWidget(self.lighting_page)
        self.buttons_page = ButtonSettingsPage()
        self.pages.addWidget(self.buttons_page)
        self.sensor_page = SensorSettingsPage()
        self.pages.addWidget(self.sensor_page)
        self.dpi_effect_page = DpiEffectSettingsPage()
        self.pages.addWidget(self.dpi_effect_page)
        self.profile_page = ProfileManagerPage()
        self.pages.addWidget(self.profile_page)
        if self.pages.count() != len(_PAGE_METADATA):
            raise RuntimeError("navigation metadata does not match the page stack")

        self.profile_page.save_requested.connect(self._save_local_profile)
        self.profile_page.load_requested.connect(self._load_local_profile)
        self.profile_page.metadata_changed.connect(self._on_editor_draft_changed)
        self.profile_page.device_capture_requested.connect(self._start_device_capture)
        self.profile_page.import_device_snapshot_requested.connect(self._import_device_snapshot)
        self.lighting_page.apply_main_rgb_requested.connect(self._start_main_rgb_apply)
        self.lighting_page.apply_logo_rgb_requested.connect(
            lambda: self._start_generic_apply("logo")
        )
        self.dpi_page.apply_requested.connect(lambda: self._start_generic_apply("dpi"))
        self.dpi_page.apply_matugen_color_requested.connect(self._start_matugen_dpi_indicator_apply)
        self.buttons_page.apply_requested.connect(
            lambda: self._start_generic_apply("buttons")
        )
        self.sensor_page.apply_requested.connect(
            lambda: self._start_generic_apply("sensor")
        )
        self.dpi_effect_page.apply_requested.connect(
            lambda: self._start_generic_apply("dpi-effect")
        )
        for editor in (self.dpi_page, self.lighting_page, self.buttons_page, self.sensor_page):
            editor.draft_changed.connect(self._on_editor_draft_changed)
        self.dpi_effect_page.draft_changed.connect(self._on_editor_draft_changed)
        self._refresh_profile_summary()
        content_layout.addWidget(self.pages, 1)

        root.addWidget(sidebar)
        root.addWidget(content, 1)
        self.setCentralWidget(central)
        self.setStyleSheet(self._style_sheet())

    def resizeEvent(self, event) -> None:
        super().resizeEvent(event)
        width = event.size().width()
        if self._sidebar is not None:
            self._sidebar.setFixedWidth(176 if width < 900 else 224)
        if self._content_layout is not None:
            if width < 900:
                self._content_layout.setContentsMargins(16, 14, 16, 16)
            else:
                self._content_layout.setContentsMargins(28, 22, 28, 24)
        if self._theme_status is not None:
            self._theme_status.setVisible(width >= 900)

    def _current_local_profile(self, name: str, description: str) -> LocalConfigurationProfile:
        return LocalConfigurationProfile(
            name=name,
            description=description,
            dpi=self.dpi_page.current_draft(),
            lighting=self.lighting_page.current_draft(),
            buttons=self.buttons_page.current_draft(),
            sensor=self.sensor_page.current_draft(),
            dpi_effect=self.dpi_effect_page.current_draft(),
        )

    def _save_local_profile(self, name: str, description: str, path: str) -> None:
        try:
            profile = self._current_local_profile(name, description)
            destination = profile.save_json(path)
        except (OSError, ValueError, TypeError) as exc:
            QMessageBox.critical(self, "Не удалось сохранить профиль", str(exc))
            self.profile_page.set_status("Ошибка сохранения профиля")
            return
        self.profile_page.set_profile_info(profile.name, profile.description, destination)
        self.profile_page.set_status("Профиль сохранён · локальный JSON")
        self._refresh_profile_summary()
        QMessageBox.information(
            self,
            "Профиль сохранён",
            f"Профиль сохранён в файл:\n{destination}\n\nНастройки не отправлялись мыши.",
        )

    def _load_local_profile(self, path: str) -> None:
        try:
            profile = LocalConfigurationProfile.load_json(path)
        except (OSError, ValueError, TypeError) as exc:
            QMessageBox.critical(self, "Не удалось открыть профиль", str(exc))
            self.profile_page.set_status("Ошибка загрузки профиля")
            return

        answer = QMessageBox.question(
            self,
            "Загрузить локальный профиль?",
            "Текущие черновики DPI, подсветки, кнопок и сенсора будут заменены содержимым файла.\n\n"
            "Это не изменит настройки мыши. Продолжить?",
            QMessageBox.StandardButton.Yes | QMessageBox.StandardButton.Cancel,
            QMessageBox.StandardButton.Cancel,
        )
        if answer != QMessageBox.StandardButton.Yes:
            return
        self.apply_local_profile(profile, path=path)

    def apply_local_profile(
        self, profile: LocalConfigurationProfile, *, path: str | None = None
    ) -> None:
        """Load profile sections into editors; this is strictly local UI state."""
        if not isinstance(profile, LocalConfigurationProfile):
            raise TypeError("profile must be LocalConfigurationProfile")
        self.dpi_page.set_draft(profile.dpi)
        self.lighting_page.set_draft(profile.lighting)
        self.buttons_page.set_draft(profile.buttons)
        self.sensor_page.set_draft(profile.sensor)
        self.dpi_effect_page.set_draft(profile.dpi_effect)
        self.profile_page.set_profile_info(profile.name, profile.description, path)
        self.profile_page.set_status("Профиль загружен · изменения только локальные")
        self._refresh_profile_summary()

    def _start_device_capture(self) -> None:
        if self._capture_worker is not None and self._capture_worker.isRunning():
            return

        answer = QMessageBox.question(
            self,
            "Считать настройки мыши?",
            "Будет открыт только HID-интерфейс управления IF01.\n\n"
            "Программа отправит до 20 Feature Report запросов EEPROM Read (команда 0x08), "
            "прочитает не более 172 байт и проверит ответы, адреса, длины и контрольные суммы.\n\n"
            "Команды записи EEPROM, CheckPsd (0x01) и ранее ошибочно использованная команда 0x09 "
            "не отправляются. Локальные черновики не будут заменены автоматически.\n\n"
            "Начать чтение?",
            QMessageBox.StandardButton.Yes | QMessageBox.StandardButton.Cancel,
            QMessageBox.StandardButton.Cancel,
        )
        if answer != QMessageBox.StandardButton.Yes:
            return

        self._latest_device_profile = None
        self.dpi_page.set_device_read_status("Чтение EEPROM…")
        self._set_device_overview_status("Проверка…", "Ожидание ответа HID IF01")
        self.profile_page.set_device_capture_running(True)
        self.profile_page.set_device_capture_progress(0, 20, "Поиск единственного интерфейса IF01…")
        worker = DeviceCaptureWorker(parent=self)
        worker.progress.connect(self.profile_page.set_device_capture_progress)
        worker.succeeded.connect(self._on_device_capture_succeeded)
        worker.failed.connect(self._on_device_capture_failed)
        worker.finished.connect(self._on_device_capture_finished)
        self._capture_worker = worker
        worker.start()

    def _on_device_capture_succeeded(self, profile, path: str) -> None:
        self._latest_device_profile = profile
        imported = drafts_from_device_profile(profile)
        if imported.dpi is not None:
            self.dpi_page.set_device_read_status(
                "EEPROM прочитана · DPI готово к переносу в редактор"
            )
        else:
            self.dpi_page.set_device_read_status(
                "EEPROM прочитана · DPI-блок не удалось декодировать"
            )
        identity = profile.identity
        product_id = getattr(identity, "product_id", 0)
        self._set_device_overview_status(
            "Ответ получен",
            f"HID IF01 · EEPROM read OK · {identity.vendor_id:04X}:{product_id:04X}; автоопроса нет",
        )
        self.profile_page.set_device_capture_result(profile, path)
        self.profile_page.set_status("Снимок устройства получен · редакторы пока не изменены")
        self._refresh_profile_summary()
        decoded, errors = profile.decode()
        save_line = (
            f"Снимок сохранён: {path}"
            if path
            else "Автосохранение не удалось; снимок доступен в памяти до закрытия приложения."
        )
        message = (
            f"EEPROM прочитана: {sum(len(data) for data in profile.raw_regions.values())} байт.\n"
            f"Распознано блоков: {len(decoded)}; ошибок декодирования: {len(errors)}.\n\n"
            f"{save_line}\n\n"
            "Локальные редакторы не изменены. Перенос значений выполняется отдельной кнопкой."
        )
        QMessageBox.information(self, "Чтение завершено", message)

    def _on_device_capture_failed(self, message: str) -> None:
        self.dpi_page.set_device_read_status("Ошибка чтения EEPROM")
        self._set_device_overview_status("Ошибка чтения", message)
        self.profile_page.set_device_capture_error(message)
        self.profile_page.set_status("Не удалось считать EEPROM")
        QMessageBox.critical(
            self,
            "Ошибка чтения EEPROM",
            message + "\n\nНастройки мыши не записывались.",
        )

    def _on_device_capture_finished(self) -> None:
        self.profile_page.set_device_capture_running(False)
        self._capture_worker = None

    def _import_device_snapshot(self) -> None:
        profile = self._latest_device_profile
        if profile is None:
            QMessageBox.information(self, "Нет снимка", "Сначала считай настройки мыши.")
            return

        imported = drafts_from_device_profile(profile)
        sections = imported.available_sections
        if not sections:
            QMessageBox.warning(
                self,
                "Нет распознанных настроек",
                "Снимок сохранён, но ни один блок нельзя безопасно перенести в редакторы. "
                "Исходные EEPROM-байты остаются в JSON-снимке.",
            )
            return

        warning_text = "\n".join(f"• {warning}" for warning in imported.warnings[:6])
        if len(imported.warnings) > 6:
            warning_text += f"\n• И ещё предупреждений: {len(imported.warnings) - 6}"
        answer = QMessageBox.question(
            self,
            "Перенести реальные значения в редакторы?",
            "Будут заменены только редакторы, для которых удалось проверить данные: "
            + ", ".join(sections)
            + ".\n\nОстальные редакторы останутся без изменений. Это копирование в локальные черновики, "
            "а не запись в мышь.\n\n"
            + warning_text
            + "\n\nПродолжить?",
            QMessageBox.StandardButton.Yes | QMessageBox.StandardButton.Cancel,
            QMessageBox.StandardButton.Cancel,
        )
        if answer != QMessageBox.StandardButton.Yes:
            return

        if imported.dpi is not None:
            self.dpi_page.set_draft(imported.dpi)
        if imported.dpi_effect is not None:
            self.dpi_effect_page.set_draft(imported.dpi_effect)
        if imported.lighting is not None:
            self.lighting_page.set_draft(imported.lighting)
        if imported.buttons is not None:
            self.buttons_page.set_draft(imported.buttons)
        if imported.sensor is not None:
            self.sensor_page.set_draft(imported.sensor)
        self.profile_page.set_status(
            "Считанные значения скопированы в локальные редакторы · мышь не изменена"
        )
        self._refresh_profile_summary()

    def _start_main_rgb_apply(self) -> None:
        if self._apply_worker is not None and self._apply_worker.isRunning():
            return

        draft = self.lighting_page.current_draft()
        if draft.main_mode is None:
            QMessageBox.information(
                self,
                "Main RGB не выбран",
                "Сначала выберите режим Main RGB. Можно также считать текущие настройки "
                "мыши на странице «Профили» и перенести их в редакторы.",
            )
            return
        if draft.main_mode is MainRgbMode.OFF:
            # OFF preserves the existing RGB/brightness/speed bytes; do not send
            # stale color or selector edits from the disabled controls.
            draft = LightingSettingsDraft(
                main_mode_code=int(MainRgbMode.OFF),
                source=draft.source,
            )

        mode_label = draft.main_mode.localized_label("ru") if draft.main_mode is not None else "—"
        answer = QMessageBox.question(
            self,
            "Применить Main RGB к мыши?",
            "Будет открыт только HID-интерфейс управления IF01.\n\n"
            "Программа сначала прочитает текущий блок Main RGB (2 EEPROM Read запроса), "
            "проверит свежий preflight и выполнит не более одной команды EEPROM Write (0x07) "
            "на 0x00A0..0x00A6 (7 байт). Результат подтверждается независимым read-back; "
            "при расхождении или ошибке запись не повторяется.\n\n"
            f"Целевой режим Main RGB: {mode_label}.\n"
            "Logo RGB, DPI, кнопки и сенсор не изменяются. Команда 0x09 не используется.\n\n"
            "Применить Main RGB?",
            QMessageBox.StandardButton.Yes | QMessageBox.StandardButton.Cancel,
            QMessageBox.StandardButton.Cancel,
        )
        if answer != QMessageBox.StandardButton.Yes:
            return

        self.lighting_page.set_apply_running(True)
        self.lighting_page.set_apply_status("Подготовка Main RGB…")
        worker = MainRgbApplyWorker(draft, parent=self)
        worker.progress.connect(self.lighting_page.set_apply_status)
        worker.succeeded.connect(self._on_main_rgb_apply_succeeded)
        worker.failed.connect(self._on_main_rgb_apply_failed)
        worker.finished.connect(self._on_main_rgb_apply_finished)
        self._apply_worker = worker
        worker.start()

    def _start_matugen_dpi_indicator_apply(self, color: str) -> None:
        if self._generic_apply_worker is not None and self._generic_apply_worker.isRunning():
            QMessageBox.information(
                self,
                "Запись уже выполняется",
                "Дождитесь завершения текущей операции с EEPROM.",
            )
            return
        answer = QMessageBox.question(
            self,
            "Применить цвет Matugen к DPI-индикаторам?",
            "Будет открыт только HID-интерфейс управления IF01. "
            "Программа прочитает количество настроенных DPI-ступеней и таблицу их цветов.\n\n"
            f"Цвет Matugen: {color}.\n"
            "Он будет установлен для всех настроенных ступеней, чтобы индикатор сохранял "
            "цвет темы при переключении DPI. Числа DPI, выбранная ступень и неиспользуемые "
            "слоты EEPROM останутся без изменений.\n\n"
            "Перед каждой записью будет выполнен свежий preflight, каждая команда EEPROM "
            "Write (0x07) отправляется не более одного раза, результат проверяется "
            "независимым read-back. Продолжить?",
            QMessageBox.StandardButton.Yes | QMessageBox.StandardButton.Cancel,
            QMessageBox.StandardButton.Cancel,
        )
        if answer != QMessageBox.StandardButton.Yes:
            return

        worker = DeviceSettingsApplyWorker("dpi-indicator-color", color, parent=self)
        worker.progress.connect(self._on_generic_progress)
        worker.succeeded.connect(
            lambda outcome: self._on_generic_succeeded("dpi-indicator-color", outcome)
        )
        worker.failed.connect(
            lambda message: self._on_generic_failed("dpi-indicator-color", message)
        )
        worker.finished.connect(self._on_generic_finished)
        self._generic_apply_worker = worker
        worker.start()

    def _start_generic_apply(self, kind: str) -> None:
        if self._generic_apply_worker is not None and self._generic_apply_worker.isRunning():
            return
        drafts = {
            "dpi": self.dpi_page.current_draft,
            "logo": self.lighting_page.current_draft,
            "buttons": self.buttons_page.current_draft,
            "sensor": self.sensor_page.current_draft,
            "dpi-effect": self.dpi_effect_page.current_draft,
        }
        draft = drafts[kind]()
        if kind == "logo" and draft.logo_mode_code is None:
            QMessageBox.information(self, "Logo RGB не выбран", "Сначала выберите подтверждённый режим Logo RGB.")
            return
        if kind == "buttons" and draft.modified_count == 0:
            QMessageBox.information(self, "Нет изменений", "В KeyMatrix нет локальных изменений для записи.")
            return
        if kind == "sensor" and not any(
            value is not None for value in draft.to_dict()["settings"].values()
        ):
            QMessageBox.information(self, "Нет изменений", "Выберите хотя бы один параметр сенсора.")
            return
        if kind == "dpi-effect" and not draft.selected:
            QMessageBox.information(
                self,
                "Нет изменений",
                "Выберите хотя бы одно raw value DPI Effect.",
            )
            return

        labels = {
            "dpi": "DPI",
            "logo": "Logo RGB",
            "buttons": "KeyMatrix",
            "sensor": "сенсорные настройки",
            "dpi-effect": "DPI Effect",
        }
        answer = QMessageBox.question(
            self,
            f"Применить {labels[kind]} к мыши?",
            "Будет использован только HID IF01. Операция выполнит свежий preflight, "
            "отправит каждый EEPROM Write (0x07) не более одного раза и подтвердит результат "
            "независимым read-back. При неопределённом результате запись не повторяется.\n\n"
            f"Целевая группа: {labels[kind]}.\n\nПродолжить?",
            QMessageBox.StandardButton.Yes | QMessageBox.StandardButton.Cancel,
            QMessageBox.StandardButton.Cancel,
        )
        if answer != QMessageBox.StandardButton.Yes:
            return
        worker = DeviceSettingsApplyWorker(kind, draft, parent=self)
        worker.progress.connect(self._on_generic_progress)
        worker.succeeded.connect(lambda outcome, section=kind: self._on_generic_succeeded(section, outcome))
        worker.failed.connect(lambda message, section=kind: self._on_generic_failed(section, message))
        worker.finished.connect(self._on_generic_finished)
        self._generic_apply_worker = worker
        worker.start()

    def _on_generic_progress(self, message: str) -> None:
        self.profile_page.set_status(message)

    def _on_generic_succeeded(self, kind: str, outcome) -> None:
        if kind == "dpi-indicator-color":
            if outcome.already_current:
                QMessageBox.information(
                    self,
                    "Цвета уже синхронизированы",
                    "Все настроенные DPI-индикаторы уже используют текущий цвет Matugen. "
                    "Запись EEPROM не требовалась.",
                )
                return
            result = outcome.result
            if result is not None and result.verified:
                QMessageBox.information(
                    self,
                    "DPI-индикаторы обновлены",
                    "Цвет Matugen установлен для всех настроенных DPI-ступеней. "
                    "Независимый read-back подтвердил запись. Числа DPI и выбранная ступень не менялись.",
                )
                return
            detail = result.error if result is not None else "неизвестный результат"
            QMessageBox.critical(
                self,
                "Цвет DPI не подтверждён",
                f"{detail}\n\nНе повторяйте запись до отдельного read-only чтения EEPROM.",
            )
            return

        if outcome.already_current:
            QMessageBox.information(
                self, "Запись не требовалась",
                f"{kind}: текущие значения уже совпадают с EEPROM; Feature SET не отправлялся.",
            )
            return
        result = outcome.result
        if result is not None and result.verified:
            QMessageBox.information(
                self, "Настройки применены",
                f"{kind}: EEPROM Write выполнены одноразово и подтверждены независимым read-back.",
            )
            return
        detail = result.error if result is not None else "неизвестный результат"
        QMessageBox.critical(
            self, "Запись не подтверждена",
            f"{kind}: {detail}\n\nНе повторяйте запись до отдельного read-only чтения EEPROM.",
        )

    def _on_generic_failed(self, kind: str, message: str) -> None:
        label = "цвета DPI из Matugen" if kind == "dpi-indicator-color" else kind
        QMessageBox.critical(
            self, f"Ошибка применения {label}",
            message + "\n\nЕсли запись уже началась, сначала выполните отдельное read-only чтение EEPROM.",
        )

    def _on_generic_finished(self) -> None:
        worker = self._generic_apply_worker
        self._generic_apply_worker = None
        if worker is not None:
            worker.deleteLater()

    @staticmethod
    def _main_rgb_transaction_details(result, *, include_preflight: bool = True) -> str:
        lines = [
            f"State: {result.state.value}",
            f"Feature SET attempts: {result.coordinator.feature_set_attempts}",
            f"ACK outcome: {result.coordinator.ack_outcome.value}",
        ]
        if include_preflight and getattr(result, "preflight_error", None):
            lines.append(f"Preflight error: {result.preflight_error}")
        if getattr(result, "feature_set_error", None):
            lines.append(f"Feature SET error: {result.feature_set_error}")
        if getattr(result, "ack_error", None):
            lines.append(f"ACK error: {result.ack_error}")
        if result.coordinator.error:
            lines.append(f"Transaction detail: {result.coordinator.error}")
        return "\n".join(lines)

    def _on_main_rgb_apply_succeeded(self, outcome) -> None:
        self._last_main_rgb_outcome = outcome
        plan = outcome.plan
        result = outcome.result
        expected_hex = plan.expected_profile.hex(" ").upper()

        if result is None:
            self.lighting_page.set_apply_status(
                "Main RGB уже совпадает с EEPROM · запись не требовалась"
            )
            QMessageBox.information(
                self,
                "Запись не требовалась",
                "Текущий блок Main RGB в EEPROM уже совпадает с выбранным профилем.\n"
                f"EEPROM 0x00A0..0x00A7: {expected_hex}\n\n"
                "Feature SET (0x07) не отправлялся.",
            )
            return

        if result.verified:
            assessment = result.coordinator.readback_assessment
            actual_hex = (
                assessment.actual_profile.hex(" ").upper()
                if assessment is not None
                else expected_hex
            )
            self.lighting_page.set_apply_status(
                "Main RGB применён · read-back подтверждён"
            )
            QMessageBox.information(
                self,
                "Main RGB применён",
                "EEPROM Write (0x07) выполнен один раз и подтверждён независимым read-back.\n"
                f"EEPROM 0x00A0..0x00A7: {actual_hex}\n"
                f"ACK outcome: {result.coordinator.ack_outcome.value}\n\n"
                "Logo RGB, DPI, кнопки и сенсор не изменялись.",
            )
            return

        attempts = result.coordinator.feature_set_attempts
        details = self._main_rgb_transaction_details(result)
        if attempts == 0:
            self.lighting_page.set_apply_status(
                "Main RGB не применён · preflight отклонил запись"
            )
            QMessageBox.warning(
                self,
                "Запись не выполнялась",
                "Свежая проверка перед записью отклонила операцию; Feature SET не отправлялся.\n\n"
                + details,
            )
            return

        self.lighting_page.set_apply_status(
            "Main RGB не подтверждён · не повторяй запись"
        )
        QMessageBox.critical(
            self,
            "Запись не подтверждена",
            "Запись была предпринята, но итоговый профиль не подтверждён.\n\n"
            + details
            + "\n\nНЕ повторяйте запись до отдельного read-only чтения EEPROM (страница «Профили»).",
        )

    def _on_main_rgb_apply_failed(self, message: str) -> None:
        self._last_main_rgb_outcome = None
        self.lighting_page.set_apply_status("Ошибка Main RGB · запись не подтверждена")
        QMessageBox.critical(
            self,
            "Ошибка применения Main RGB",
            message
            + "\n\nЕсли ошибка возникла после отправки Feature SET, не повторяйте запись "
            "до отдельного read-only чтения EEPROM на странице «Профили».",
        )

    def _on_main_rgb_apply_finished(self) -> None:
        self.lighting_page.set_apply_running(False)
        worker = self._apply_worker
        self._apply_worker = None
        if worker is not None:
            worker.deleteLater()

    def _on_editor_draft_changed(self, *_args) -> None:
        self.profile_page.set_status("Есть несохранённые изменения · локальный черновик")
        self._refresh_profile_summary()

    def _refresh_profile_summary(self, *_args) -> None:
        if not hasattr(self, "profile_page"):
            return
        dpi = self.dpi_page.current_draft()
        lighting = self.lighting_page.current_draft()
        buttons = self.buttons_page.current_draft()
        sensor_settings = self.sensor_page.current_draft().to_dict()["settings"]
        selected_sensor = sum(value is not None for value in sensor_settings.values())
        dpi_effect = self.dpi_effect_page.current_draft()
        effect = (
            "не задан"
            if not dpi_effect.selected
            else "raw "
            + ", ".join(
                "—" if value is None else f"0x{value:02X}"
                for value in (
                    dpi_effect.value_0,
                    dpi_effect.value_1,
                    dpi_effect.value_2,
                )
            )
        )
        main_rgb = "не задан" if lighting.main_mode_code is None else f"режим {lighting.main_mode_code}"
        logo_rgb = "не задан" if lighting.logo_mode_code is None else f"режим {lighting.logo_mode_code}"
        summary = (
            f"DPI: {len(dpi.stages)} ступеней; активная: "
            f"{dpi.active_stage_index + 1 if dpi.active_stage_index is not None else 'не задана'}\n"
            f"Подсветка: Main RGB — {main_rgb}; Logo RGB — {logo_rgb}\n"
            f"DPI Effect: {effect}\n"
            f"Кнопки: {buttons.modified_count} изменений; исходная матрица "
            f"{'не считана' if buttons.has_unknown_original_values else 'доступна'}\n"
            f"Сенсор: выбрано параметров {selected_sensor} из {len(sensor_settings)}"
        )
        self.profile_page.set_summary(summary)

    def _set_device_overview_status(self, value: str, caption: str) -> None:
        """Show the last explicit HID result; this is not automatic polling."""
        if self._device_status_value is not None:
            self._device_status_value.setText(value)
        if self._device_status_caption is not None:
            self._device_status_caption.setText(caption)

    def _build_overview_page(self) -> QWidget:
        page = QWidget()
        layout = QVBoxLayout(page)
        layout.setContentsMargins(0, 0, 0, 0)
        layout.setSpacing(16)

        cards = QHBoxLayout()
        cards.setSpacing(12)
        device_card = self._metric_card(
            "Устройство",
            "Не проверено",
            "Состояние HID ещё не проверялось",
        )
        self._device_status_value = device_card.findChild(QLabel, "MetricValue")
        self._device_status_caption = device_card.findChild(QLabel, "MutedText")
        cards.addWidget(device_card)
        cards.addWidget(self._metric_card("Сенсор", "PAW3395", "Идентификатор из Cfg.ini"))
        cards.addWidget(
            self._metric_card(
                "Интерфейс",
                "IF01",
                "Чтение EEPROM и подтверждённые записи по действию пользователя",
            )
        )
        layout.addLayout(cards)

        theme_card = QFrame()
        theme_card.setObjectName("Card")
        theme_layout = QVBoxLayout(theme_card)
        theme_layout.setContentsMargins(20, 18, 20, 18)
        theme_layout.setSpacing(12)

        heading = QHBoxLayout()
        heading_title = QLabel("Палитра Qt · Dux Shell / Matugen")
        heading_title.setObjectName("CardTitle")
        heading.addWidget(heading_title)
        heading.addStretch(1)
        self._mode_label = QLabel("—")
        self._mode_label.setObjectName("ModePill")
        heading.addWidget(self._mode_label)
        theme_layout.addLayout(heading)

        description = QLabel(
            "Phantom Control читает цветовую схему qt6ct/qt5ct напрямую. "
            "Когда Matugen обновляет файл после смены обоев, оформление окна обновляется автоматически."
        )
        description.setObjectName("MutedText")
        description.setWordWrap(True)
        theme_layout.addWidget(description)

        swatches = QHBoxLayout()
        swatches.setSpacing(10)
        for role, title in (
            ("Window", "Window"),
            ("Base", "Base"),
            ("Button", "Button"),
            ("Highlight", "Highlight"),
            ("HighlightedText", "On highlight"),
            ("Accent", "Accent"),
        ):
            swatch = ColorSwatch(title)
            self._swatches[role] = swatch
            swatches.addWidget(swatch)
        theme_layout.addLayout(swatches)

        path_row = QHBoxLayout()
        path_label_title = QLabel("Источник")
        path_label_title.setObjectName("FieldLabel")
        path_row.addWidget(path_label_title)
        self._source_label = QLabel("Файл Matugen пока не найден")
        self._source_label.setObjectName("SourcePath")
        self._source_label.setTextInteractionFlags(Qt.TextInteractionFlag.TextSelectableByMouse)
        path_row.addWidget(self._source_label, 1)
        theme_layout.addLayout(path_row)

        actions = QHBoxLayout()
        self._reload_button = QPushButton("Обновить палитру")
        self._reload_button.setObjectName("PrimaryButton")
        self._reload_button.clicked.connect(self.watcher.reload)
        self._choose_button = QPushButton("Выбрать файл…")
        self._choose_button.clicked.connect(self._choose_palette_file)
        actions.addWidget(self._reload_button)
        actions.addWidget(self._choose_button)
        actions.addStretch(1)
        theme_layout.addLayout(actions)
        layout.addWidget(theme_card)

        info_card = QFrame()
        info_card.setObjectName("Card")
        info_layout = QVBoxLayout(info_card)
        info_layout.setContentsMargins(20, 18, 20, 18)
        info_layout.setSpacing(8)
        info_title = QLabel("Состояние интеграции")
        info_title.setObjectName("CardTitle")
        info_layout.addWidget(info_title)
        info_text = QLabel(
            "• Используется файл ~/.config/qt6ct/colors/matugen.conf (или qt5ct).\n"
            "• Отслеживаются изменения файла и каталога; атомарная замена Matugen тоже учитывается.\n"
            "• Если новый файл временно неполный, приложение сохраняет последнюю корректную палитру.\n"
            "• Настройки DMS, qt6ct и matugen не изменяются."
        )
        info_text.setObjectName("MutedText")
        info_text.setWordWrap(True)
        info_layout.addWidget(info_text)
        layout.addWidget(info_card)

        warning = QLabel(
            "Режим устройства: чтение EEPROM и каждая запись выполняются только "
            "по явному подтверждению. Загрузка профиля и редактирование остаются "
            "локальными, пока отдельная операция не подтверждена."
        )
        warning.setObjectName("ReadOnlyNotice")
        warning.setWordWrap(True)
        layout.addWidget(warning)
        layout.addStretch(1)
        return page

    def _metric_card(self, title: str, value: str, caption: str) -> QFrame:
        card = QFrame()
        card.setObjectName("MetricCard")
        box = QVBoxLayout(card)
        box.setContentsMargins(16, 14, 16, 14)
        box.setSpacing(6)
        title_label = QLabel(title)
        title_label.setObjectName("MetricTitle")
        value_label = QLabel(value)
        value_label.setObjectName("MetricValue")
        caption_label = QLabel(caption)
        caption_label.setObjectName("MutedText")
        caption_label.setWordWrap(True)
        box.addWidget(title_label)
        box.addWidget(value_label)
        box.addWidget(caption_label)
        return card

    def _build_placeholder_page(self, title: str, description: str) -> QWidget:
        page = QWidget()
        layout = QVBoxLayout(page)
        layout.setContentsMargins(0, 0, 0, 0)
        card = QFrame()
        card.setObjectName("Card")
        card_layout = QVBoxLayout(card)
        card_layout.setContentsMargins(22, 22, 22, 22)
        heading = QLabel(title)
        heading.setObjectName("CardTitle")
        message = QLabel(description + "\n\nРаздел будет подключён после завершения безопасного HID read/write слоя.")
        message.setObjectName("MutedText")
        message.setWordWrap(True)
        card_layout.addWidget(heading)
        card_layout.addWidget(message)
        card_layout.addStretch(1)
        layout.addWidget(card, 1)
        return page

    def _select_page(self, index: int) -> None:
        if not 0 <= index < self.pages.count() or index >= len(_PAGE_METADATA):
            raise IndexError(f"page index out of range: {index}")
        self.pages.setCurrentIndex(index)
        title, subtitle = _PAGE_METADATA[index]
        self._page_title.setText(title)
        self._page_subtitle.setText(subtitle)
        for button_index, button in enumerate(self._nav_buttons):
            button.setProperty("navActive", button_index == index)
            button.style().unpolish(button)
            button.style().polish(button)

    def _choose_palette_file(self) -> None:
        path, _ = QFileDialog.getOpenFileName(
            self,
            "Выбрать Qt color scheme",
            str(Path.home() / ".config"),
            "Qt color schemes (*.conf);;All files (*)",
        )
        if path:
            self.watcher.choose_file(path)

    def _on_palette_changed(self, scheme: QtColorScheme, source: str) -> None:
        from PySide6.QtWidgets import QApplication

        application = QApplication.instance()
        if application is not None:
            apply_color_scheme(application, scheme)

        if self._source_label is not None:
            self._source_label.setText(source or "Источник неизвестен")
        if self._mode_label is not None:
            self._mode_label.setText("Dark" if scheme.is_dark else "Light")
        for role, swatch in self._swatches.items():
            swatch.set_color(scheme.color(role))
        try:
            accent = scheme.color("Accent")
        except KeyError:
            accent = scheme.color("Highlight")
        self.lighting_page.set_matugen_color(accent)
        self.dpi_page.set_matugen_color(accent)

    def _on_theme_status(self, status: str) -> None:
        if self._theme_status is not None:
            self._theme_status.setText("Matugen активен" if status.startswith("Matugen:") else status)
            self._theme_status.setToolTip(status)

    @staticmethod
    def _style_sheet() -> str:
        return """
        QWidget#Root, QWidget#Content {
            background: palette(window);
            color: palette(window-text);
        }
        QFrame#Sidebar {
            background: palette(alternate-base);
            border-right: 1px solid palette(midlight);
        }
        QLabel#Brand { color: palette(window-text); letter-spacing: 1px; }
        QLabel#SidebarSubtitle, QLabel#PageSubtitle, QLabel#MutedText,
        QLabel#MetricTitle, QLabel#SwatchName, QLabel#FieldLabel {
            color: palette(mid);
        }
        QLabel#PageTitle { font-size: 25px; font-weight: 700; }
        QLabel#CardTitle { font-size: 17px; font-weight: 650; }
        QLabel#MetricValue { font-size: 20px; font-weight: 650; }
        QLabel#SourcePath { color: palette(link); }
        QLabel#InlineNote {
            color: palette(mid);
            background: palette(alternate-base);
            border-left: 3px solid palette(highlight);
            border-radius: 6px;
            padding: 9px 11px;
        }
        QScrollArea#SensorScrollArea, QWidget#SensorPageContent,
        QScrollArea#ProfileScrollArea, QWidget#ProfilePageContent,
        QScrollArea#DpiScrollArea, QWidget#DpiPageContent,
        QScrollArea#LightingScrollArea, QWidget#LightingPageContent,
        QScrollArea#ButtonsScrollArea, QWidget#ButtonsPageContent,
        QScrollArea#DpiEffectScrollArea, QWidget#DpiEffectPageContent {
            background: transparent;
            border: 0;
        }
        QTableWidget#DpiStageTable, QTableWidget#ButtonSlotTable {
            background: palette(base);
            alternate-background-color: palette(alternate-base);
            color: palette(window-text);
            border: 1px solid palette(midlight);
            border-radius: 9px;
            gridline-color: palette(midlight);
        }
        QTableWidget#DpiStageTable::item, QTableWidget#ButtonSlotTable::item { padding: 5px 8px; }
        QHeaderView::section {
            background: palette(alternate-base);
            color: palette(window-text);
            border: 0;
            border-bottom: 1px solid palette(midlight);
            padding: 9px 8px;
            font-weight: 600;
        }
        QComboBox, QSpinBox, QLineEdit, QTextEdit {
            background: palette(base);
            color: palette(window-text);
            border: 1px solid palette(midlight);
            border-radius: 8px;
            padding: 7px 9px;
            min-height: 20px;
        }
        QComboBox:hover, QSpinBox:hover { border-color: palette(highlight); }
        QCheckBox { spacing: 9px; color: palette(window-text); }
        QCheckBox::indicator { width: 17px; height: 17px; }
        QLabel#StatusPill, QLabel#ModePill, QLabel#DeviceTag {
            background: palette(button);
            color: palette(button-text);
            border: 1px solid palette(midlight);
            border-radius: 9px;
            padding: 7px 10px;
        }
        QLabel#ReadOnlyNotice {
            color: palette(bright-text);
            background: palette(alternate-base);
            border-left: 3px solid palette(highlight);
            padding: 10px 12px;
        }
        QFrame#Card, QFrame#MetricCard {
            background: palette(base);
            border: 1px solid palette(midlight);
            border-radius: 14px;
        }
        QPushButton {
            background: palette(button);
            color: palette(button-text);
            border: 1px solid palette(midlight);
            border-radius: 9px;
            padding: 9px 13px;
        }
        QPushButton:hover { border-color: palette(highlight); }
        QPushButton:pressed { background: palette(midlight); }
        QPushButton#PrimaryButton {
            background: palette(highlight);
            color: palette(highlighted-text);
            border-color: palette(highlight);
            font-weight: 650;
        }
        QPushButton[navItem="true"] {
            text-align: left;
            border: 0;
            padding: 11px 12px;
            background: transparent;
        }
        QPushButton[navItem="true"]:hover { background: palette(midlight); }
        QPushButton[navActive="true"] {
            background: palette(highlight);
            color: palette(highlighted-text);
            font-weight: 650;
        }
        """


__all__ = ["MainWindow"]
