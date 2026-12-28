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
    QLabel,
    QMessageBox,
    QPushButton,
    QScrollArea,
    QVBoxLayout,
    QWidget,
)

from phantom_control.driver_config import DriverConfigError, load_driver_ini
from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.profiles import MainRgbMode


class LightingSettingsPage(QWidget):
    """Main RGB and Logo RGB editor with an explicit Main RGB apply action."""

    draft_changed = Signal(object)
    apply_main_rgb_requested = Signal()
    apply_logo_rgb_requested = Signal()

    def __init__(self, parent: QWidget | None = None) -> None:
        super().__init__(parent)
        self._building = True
        self._draft = LightingSettingsDraft.unknown()
        self._matugen_color: str | None = None
        self._apply_running = False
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
        layout.setSpacing(12)
        heading = QLabel(title)
        heading.setObjectName("CardTitle")
        layout.addWidget(heading)
        if description:
            detail = QLabel(description)
            detail.setObjectName("MutedText")
            detail.setWordWrap(True)
            layout.addWidget(detail)
        return card, layout

    @staticmethod
    def _add_index_options(
        combo: QComboBox, *, prefix: str = "Уровень", count: int = 10
    ) -> None:
        combo.addItem("Не задано / не считано", None)
        for index in range(1, count + 1):
            combo.addItem(f"{prefix} {index}", index)

    def _build_ui(self) -> None:
        outer = QVBoxLayout(self)
        outer.setContentsMargins(0, 0, 0, 0)

        scroll = QScrollArea()
        scroll.setObjectName("LightingScrollArea")
        scroll.setWidgetResizable(True)
        scroll.setFrameShape(QFrame.Shape.NoFrame)

        content = QWidget()
        content.setObjectName("LightingPageContent")
        layout = QVBoxLayout(content)
        layout.setContentsMargins(0, 0, 6, 0)
        layout.setSpacing(14)

        header, header_layout = self._card(
            "Профиль подсветки",
            "Main RGB и Logo RGB — независимые блоки. Значения можно подготовить локально, импортировать из Cfg.ini, "
            "считать из мыши на странице «Профили» или сохранить в JSON. Запись "
            "выполняется отдельной подтверждаемой операцией для Main RGB.",
        )
        status_row = QHBoxLayout()
        self.status_label = QLabel("Настройки подсветки не считаны")
        self.status_label.setObjectName("StatusPill")
        self.source_label = QLabel("Пустой локальный черновик")
        self.source_label.setObjectName("ModePill")
        status_row.addWidget(self.status_label)
        status_row.addWidget(self.source_label)
        status_row.addStretch(1)
        header_layout.addLayout(status_row)
        layout.addWidget(header)

        editors = QHBoxLayout()
        editors.setSpacing(14)

        main_card, main_layout = self._card(
            "Основная подсветка · Main RGB",
            "Семь известных режимов из ресурсов Windows-драйвера. Скорость и яркость задаются уровнями 1–10; "
            "фактические коды зависят от режима.",
        )
        main_form = QFormLayout()
        main_form.setHorizontalSpacing(16)
        main_form.setVerticalSpacing(12)

        self.main_mode_combo = QComboBox()
        self.main_mode_combo.setObjectName("MainRgbModeCombo")
        self.main_mode_combo.addItem("Не задано / не считано", None)
        for mode in (
            MainRgbMode.MODE_1,
            MainRgbMode.MODE_2,
            MainRgbMode.MODE_3,
            MainRgbMode.MODE_4,
            MainRgbMode.MODE_5,
            MainRgbMode.MODE_6,
            MainRgbMode.OFF,
        ):
            self.main_mode_combo.addItem(mode.localized_label("ru"), int(mode))
        main_form.addRow("Режим", self.main_mode_combo)

        main_color_row = QHBoxLayout()
        self.main_color_button = QPushButton("Цвет не задан")
        self.main_color_button.setObjectName("MainRgbColorButton")
        self.main_color_button.setMinimumHeight(38)
        main_color_row.addWidget(self.main_color_button, 1)
        self.main_color_preview = QFrame()
        self.main_color_preview.setObjectName("MainRgbColorPreview")
        self.main_color_preview.setFixedSize(38, 30)
        main_color_row.addWidget(self.main_color_preview)
        main_form.addRow("Цвет", main_color_row)

        # Physical-device testing showed that the control previously labelled
        # "Яркость" changes animation speed, while the control labelled
        # "Скорость" changes the actual light level. Keep the existing draft
        # fields/wire encoding unchanged; only expose the correct UI semantics.
        self.main_animation_speed_combo = QComboBox()
        self.main_animation_speed_combo.setObjectName("MainRgbAnimationSpeedCombo")
        self._add_index_options(self.main_animation_speed_combo, prefix="Скорость")
        self.main_animation_speed_combo.setToolTip(
            "Скорость анимации подсветки. Недоступна в режиме «Стабильная»."
        )
        main_form.addRow("Скорость", self.main_animation_speed_combo)

        self.main_brightness_combo = QComboBox()
        self.main_brightness_combo.setObjectName("MainRgbBrightnessCombo")
        self._add_index_options(self.main_brightness_combo, prefix="Яркость")
        self.main_brightness_combo.setToolTip("Уровень яркости подсветки.")
        main_form.addRow("Яркость", self.main_brightness_combo)

        main_layout.addLayout(main_form)
        self.main_mode_note = QLabel(
            "Поле «Яркость» задаёт уровень свечения. Поле «Скорость» управляет анимацией "
            "и недоступно в режиме «Стабильная». В режиме «Поток» используются отдельные "
            "таблицы кодирования значений."
        )
        self.main_mode_note.setObjectName("InlineNote")
        self.main_mode_note.setWordWrap(True)
        main_layout.addWidget(self.main_mode_note)
        editors.addWidget(main_card, 1)

        logo_card, logo_layout = self._card(
            "Подсветка логотипа · Logo RGB",
            "Для Logo RGB драйвер использует отдельные коды режимов 1–5. Названия эффектов ещё не восстановлены, "
            "поэтому они обозначены номерами. Этот блок независим от цветов DPI-индикаторов "
            "(адреса EEPROM 0x002C–0x004B).",
        )
        logo_form = QFormLayout()
        logo_form.setHorizontalSpacing(16)
        logo_form.setVerticalSpacing(12)

        self.logo_mode_combo = QComboBox()
        self.logo_mode_combo.setObjectName("LogoRgbModeCombo")
        self.logo_mode_combo.addItem("Не задано / не считано", None)
        self.logo_mode_combo.addItem("Выкл.", 0)
        for mode_code in range(1, 6):
            self.logo_mode_combo.addItem(f"Режим {mode_code} · название неизвестно", mode_code)
        logo_form.addRow("Режим", self.logo_mode_combo)

        logo_color_row = QHBoxLayout()
        self.logo_color_button = QPushButton("Цвет не задан")
        self.logo_color_button.setObjectName("LogoRgbColorButton")
        self.logo_color_button.setMinimumHeight(38)
        logo_color_row.addWidget(self.logo_color_button, 1)
        self.logo_color_preview = QFrame()
        self.logo_color_preview.setObjectName("LogoRgbColorPreview")
        self.logo_color_preview.setFixedSize(38, 30)
        logo_color_row.addWidget(self.logo_color_preview)
        logo_form.addRow("Цвет", logo_color_row)

        self.logo_light_combo = QComboBox()
        self.logo_light_combo.setObjectName("LogoRgbLightCombo")
        self._add_index_options(self.logo_light_combo, prefix="Яркость")
        logo_form.addRow("Яркость", self.logo_light_combo)

        self.logo_speed_combo = QComboBox()
        self.logo_speed_combo.setObjectName("LogoRgbSpeedCombo")
        self._add_index_options(self.logo_speed_combo, prefix="Скорость", count=5)
        logo_form.addRow("Скорость", self.logo_speed_combo)

        logo_layout.addLayout(logo_form)
        self.logo_speed_note = QLabel(
            "Драйвер записывает яркость в байт +6 блока Logo RGB по общей таблице яркостей, "
            "а скорость — напрямую в байт +8 (допустимые значения 1–5). "
            "Названия режимов 1–5 не восстановлены."
        )
        self.logo_speed_note.setObjectName("InlineNote")
        self.logo_speed_note.setWordWrap(True)
        logo_layout.addWidget(self.logo_speed_note)
        # Keep the Logo RGB editor alive because its controls are still used by
        # draft/profile import and export code. The card stays hidden until its
        # effect/apply behaviour is verified on the physical mouse. An unparented
        # QWidget is destroyed when this method returns, leaving stale Python
        # wrappers whose signals raise "Signal source has been deleted".
        editors.addWidget(logo_card, 1)
        logo_card.setVisible(False)
        layout.addLayout(editors)

        actions_card, actions_layout = self._card(
            "Импорт и экспорт",
            "Cfg.ini задаёт параметры по умолчанию для Main RGB. Он не содержит подтверждённого текущего профиля Logo RGB. "
            "JSON сохраняет только локальный черновик.",
        )
        actions = QHBoxLayout()
        self.import_ini_button = QPushButton("Загрузить Cfg.ini…")
        self.import_ini_button.setObjectName("SecondaryButton")
        self.import_json_button = QPushButton("Открыть JSON…")
        self.import_json_button.setObjectName("SecondaryButton")
        self.export_button = QPushButton("Экспортировать JSON…")
        self.export_button.setObjectName("PrimaryButton")
        self.reset_button = QPushButton("Сбросить черновик")
        self.reset_button.setObjectName("SecondaryButton")
        for button in (self.import_ini_button, self.import_json_button, self.export_button, self.reset_button):
            actions.addWidget(button)
        actions.addStretch(1)
        actions_layout.addLayout(actions)
        layout.addWidget(actions_card)

        apply_card, apply_layout = self._card(
            "Запись подсветки в мышь",
            "Явно подтверждаемая операция: свежее чтение текущего блока 0x00A0..0x00A7, "
            "одна команда EEPROM Write (0x07) на 7 байт 0x00A0..0x00A6 и независимая проверка read-back. "
            "Кнопка Logo RGB рядом записывает только отдельный блок 0x0054..0x005D; "
            "DPI-индикаторы, кнопки и сенсор имеют свои операции на отдельных страницах.",
        )
        apply_row = QHBoxLayout()
        self.matugen_color_button = QPushButton("Цвет из палитры Matugen")
        self.matugen_color_button.setObjectName("SecondaryButton")
        self.matugen_color_button.setEnabled(False)
        self.matugen_color_button.setToolTip(
            "Взять акцентный цвет из текущей палитры Matugen в поле цвета Main RGB"
        )
        self.apply_main_button = QPushButton("Применить Main RGB к мыши…")
        self.apply_main_button.setObjectName("PrimaryButton")
        self.apply_main_button.setEnabled(False)
        self.apply_logo_button = QPushButton("Применить Logo RGB к мыши…")
        self.apply_logo_button.setObjectName("PrimaryButton")
        self.apply_logo_button.setEnabled(False)
        self.apply_logo_button.setVisible(False)
        apply_row.addWidget(self.matugen_color_button)
        apply_row.addWidget(self.apply_main_button)
        apply_row.addWidget(self.apply_logo_button)
        apply_row.addStretch(1)
        apply_layout.addLayout(apply_row)
        self.apply_status_label = QLabel("Запись Main RGB не выполнялась")
        self.apply_status_label.setObjectName("ModePill")
        self.apply_status_label.setWordWrap(True)
        apply_layout.addWidget(self.apply_status_label)
        layout.addWidget(apply_card)

        notice = QLabel(
            "Безопасный режим: HID-команды отправляются только по явному подтверждению — чтение EEPROM и записи профилей. "
            "Команда 0x09 не используется. "
            "Названия неизвестных Logo RGB эффектов не интерпретируются. "
            "DPI Effect редактируется отдельно как raw-пары."
        )
        notice.setObjectName("ReadOnlyNotice")
        notice.setWordWrap(True)
        layout.addWidget(notice)
        layout.addStretch(1)

        scroll.setWidget(content)
        outer.addWidget(scroll)

    def _connect_changes(self) -> None:
        self.main_mode_combo.currentIndexChanged.connect(self._on_main_mode_changed)
        self.logo_mode_combo.currentIndexChanged.connect(self._on_logo_mode_changed)
        self.main_animation_speed_combo.currentIndexChanged.connect(self._on_controls_changed)
        self.main_brightness_combo.currentIndexChanged.connect(self._on_controls_changed)
        self.logo_light_combo.currentIndexChanged.connect(self._on_controls_changed)
        self.logo_speed_combo.currentIndexChanged.connect(self._on_controls_changed)
        self.main_color_button.clicked.connect(self._choose_main_color)
        self.logo_color_button.clicked.connect(self._choose_logo_color)
        self.import_ini_button.clicked.connect(self._choose_ini_path)
        self.import_json_button.clicked.connect(self._choose_json_path)
        self.export_button.clicked.connect(self._choose_export_path)
        self.reset_button.clicked.connect(self.reset_draft)
        self.apply_main_button.clicked.connect(self.apply_main_rgb_requested)
        self.apply_logo_button.clicked.connect(self.apply_logo_rgb_requested)
        self.matugen_color_button.clicked.connect(self._use_matugen_color)

    @staticmethod
    def _set_combo_data(combo: QComboBox, value: int | None) -> None:
        index = combo.findData(value)
        combo.setCurrentIndex(max(0, index))

    @staticmethod
    def _set_color_button(button: QPushButton, preview: QFrame, color: str | None) -> None:
        if color is None:
            button.setText("Цвет не задан")
            button.setStyleSheet("")
            preview.setStyleSheet("QFrame#" + preview.objectName() + " { background: palette(base); border: 1px dashed palette(mid); border-radius: 7px; }")
            return
        normalized = QColor(color).name(QColor.NameFormat.HexRgb).upper()
        qcolor = QColor(normalized)
        text_color = "#111111" if (0.299 * qcolor.red() + 0.587 * qcolor.green() + 0.114 * qcolor.blue()) > 150 else "#FFFFFF"
        button.setText(normalized)
        button.setStyleSheet(
            "QPushButton {"
            f" background-color: {normalized}; color: {text_color};"
            " border: 1px solid palette(midlight); border-radius: 8px; padding: 8px 10px;"
            "} QPushButton:hover { border: 2px solid palette(highlight); }"
        )
        preview.setStyleSheet(
            "QFrame#" + preview.objectName() + " {"
            f" background-color: {normalized}; border: 1px solid palette(midlight); border-radius: 7px; }}"
        )

    def _main_mode(self) -> MainRgbMode | None:
        value = self.main_mode_combo.currentData()
        return MainRgbMode(value) if value is not None else None

    def _update_mode_availability(self) -> None:
        main_mode = self._main_mode()
        main_active = main_mode is not None and main_mode != MainRgbMode.OFF
        # Stable mode keeps brightness adjustable but has no animation speed.
        self.main_brightness_combo.setEnabled(main_active)
        animation_speed_available = main_active and main_mode != MainRgbMode.MODE_1
        self.main_animation_speed_combo.setEnabled(animation_speed_available)
        self.main_color_button.setEnabled(main_mode is None or main_active)
        if main_mode == MainRgbMode.MODE_1:
            # The legacy profile field is fixed while the animation is static.
            self._set_combo_data(self.main_animation_speed_combo, 1)

        logo_mode = self.logo_mode_combo.currentData()
        logo_active = logo_mode in (1, 2, 3, 4, 5)
        self.logo_light_combo.setEnabled(logo_active)
        self.logo_speed_combo.setEnabled(logo_active)
        if not logo_active:
            self._set_combo_data(self.logo_light_combo, None)
            self._set_combo_data(self.logo_speed_combo, None)

    def _update_apply_availability(self) -> None:
        if not hasattr(self, "apply_main_button"):
            return
        self.apply_main_button.setEnabled(
            not self._apply_running
            and self.main_mode_combo.currentData() is not None
        )
        self.apply_logo_button.setEnabled(
            not self._apply_running
            and self.logo_mode_combo.currentData() is not None
        )

    def _on_main_mode_changed(self, *_args) -> None:
        self._update_mode_availability()
        self._on_controls_changed()

    def _on_logo_mode_changed(self, *_args) -> None:
        self._update_mode_availability()
        self._on_controls_changed()

    def current_draft(self) -> LightingSettingsDraft:
        mode = self.main_mode_combo.currentData()
        logo_mode = self.logo_mode_combo.currentData()
        # Keep the original profile fields stable for JSON/EEPROM round trips:
        # the physical test established that their UI names were reversed.
        animation_speed_field = self.main_animation_speed_combo.currentData()
        brightness_field = self.main_brightness_combo.currentData()
        if mode == int(MainRgbMode.MODE_1):
            animation_speed_field = 1
        logo_active = logo_mode in (1, 2, 3, 4, 5)
        logo_light = self.logo_light_combo.currentData() if logo_active else None
        logo_speed = self.logo_speed_combo.currentData() if logo_active else None
        return LightingSettingsDraft(
            main_mode_code=mode,
            main_color_hex=self.main_color_button.text() if self.main_color_button.text().startswith("#") else None,
            main_brightness_index=animation_speed_field,
            main_speed_index=brightness_field,
            logo_mode_code=logo_mode,
            logo_color_hex=self.logo_color_button.text() if self.logo_color_button.text().startswith("#") else None,
            logo_light_index=logo_light,
            logo_speed_index=logo_speed,
            source=self._draft.source,
        )

    def _on_controls_changed(self, *_args) -> None:
        if self._building:
            return
        self._draft = self.current_draft()
        if self._draft.source in ("unknown-not-read-from-device", "driver-cfg-ledparam-template"):
            self._draft = LightingSettingsDraft(
                main_mode_code=self._draft.main_mode_code,
                main_color_hex=self._draft.main_color_hex,
                main_brightness_index=self._draft.main_brightness_index,
                main_speed_index=self._draft.main_speed_index,
                logo_mode_code=self._draft.logo_mode_code,
                logo_color_hex=self._draft.logo_color_hex,
                logo_light_index=self._draft.logo_light_index,
                logo_speed_index=self._draft.logo_speed_index,
                source="manual-draft",
            )
        self._update_status()
        self._update_apply_availability()
        self.draft_changed.emit(self._draft)

    def set_matugen_color(self, color: str | None) -> None:
        """Offer the current Matugen accent colour for Main RGB editing."""
        normalized: str | None = None
        if color is not None:
            qcolor = QColor(color)
            if qcolor.isValid():
                normalized = qcolor.name(QColor.NameFormat.HexRgb).upper()
        self._matugen_color = normalized
        if normalized is None:
            self.matugen_color_button.setText("Цвет из палитры Matugen")
            self.matugen_color_button.setEnabled(False)
            self.matugen_color_button.setToolTip("Палитра Matugen пока не найдена")
            return
        self.matugen_color_button.setText(f"Цвет Matugen {normalized}")
        self.matugen_color_button.setEnabled(True)
        self.matugen_color_button.setToolTip(
            f"Взять цвет {normalized} из текущей палитры Matugen в поле Main RGB"
        )

    def _use_matugen_color(self) -> None:
        if self._matugen_color is not None:
            self.set_main_color(self._matugen_color)

    def set_apply_running(self, running: bool) -> None:
        self._apply_running = bool(running)
        self.apply_main_button.setText(
            "Применение Main RGB…" if self._apply_running else "Применить Main RGB к мыши…"
        )
        self.apply_logo_button.setText(
            "Применение Logo RGB…" if self._apply_running else "Применить Logo RGB к мыши…"
        )
        self._update_apply_availability()

    def set_apply_status(self, text: str) -> None:
        self.apply_status_label.setText(text)

    def _choose_main_color(self) -> None:
        current = self.main_color_button.text()
        initial = QColor(current) if current.startswith("#") else QColor("#FFFFFF")
        selected = QColorDialog.getColor(initial, self, "Цвет Main RGB")
        if selected.isValid():
            self.set_main_color(selected.name(QColor.NameFormat.HexRgb))

    def _choose_logo_color(self) -> None:
        current = self.logo_color_button.text()
        initial = QColor(current) if current.startswith("#") else QColor("#FFFFFF")
        selected = QColorDialog.getColor(initial, self, "Цвет Logo RGB")
        if selected.isValid():
            self.set_logo_color(selected.name(QColor.NameFormat.HexRgb))

    def set_main_color(self, color: str) -> None:
        if not QColor(color).isValid() or not color.startswith("#") or len(color) != 7:
            raise ValueError("Main RGB color must use #RRGGBB format")
        self._set_color_button(self.main_color_button, self.main_color_preview, color)
        self._on_controls_changed()

    def set_logo_color(self, color: str) -> None:
        if not QColor(color).isValid() or not color.startswith("#") or len(color) != 7:
            raise ValueError("Logo RGB color must use #RRGGBB format")
        self._set_color_button(self.logo_color_button, self.logo_color_preview, color)
        self._on_controls_changed()

    def set_draft(self, draft: LightingSettingsDraft) -> None:
        if not isinstance(draft, LightingSettingsDraft):
            raise TypeError("draft must be LightingSettingsDraft")
        self._building = True
        self._draft = draft
        self._set_combo_data(self.main_mode_combo, draft.main_mode_code)
        self._set_color_button(self.main_color_button, self.main_color_preview, draft.main_color_hex)
        self._set_combo_data(self.main_animation_speed_combo, draft.main_brightness_index)
        self._set_combo_data(self.main_brightness_combo, draft.main_speed_index)
        self._set_combo_data(self.logo_mode_combo, draft.logo_mode_code)
        self._set_color_button(self.logo_color_button, self.logo_color_preview, draft.logo_color_hex)
        self._set_combo_data(self.logo_light_combo, draft.logo_light_index)
        self._set_combo_data(self.logo_speed_combo, draft.logo_speed_index)
        self._update_mode_availability()
        self._building = False
        self._update_status()
        self._update_apply_availability()

    def reset_draft(self) -> None:
        self.set_draft(LightingSettingsDraft.unknown())
        self.draft_changed.emit(self._draft)

    def _update_status(self) -> None:
        self.status_label.setText("Настройки мыши не считаны")
        labels = {
            "unknown-not-read-from-device": "Пустой локальный черновик",
            "driver-cfg-ledparam-template": "Шаблон LEDParam из Cfg.ini",
            "eeprom-capture": "Данные импортированного снимка EEPROM",
            "manual-draft": "Локальный черновик",
            "json-import": "Импортированный JSON-черновик",
        }
        self.source_label.setText(labels.get(self._draft.source, self._draft.source))

    def import_driver_ini(self, path: str | Path) -> LightingSettingsDraft:
        configuration = load_driver_ini(path)
        draft = LightingSettingsDraft.from_driver_configuration(configuration)
        self.set_draft(draft)
        self.draft_changed.emit(draft)
        return draft

    def import_json(self, path: str | Path) -> LightingSettingsDraft:
        draft = LightingSettingsDraft.load_json(path)
        self.set_draft(draft)
        self.draft_changed.emit(draft)
        return draft

    def export_json(self, path: str | Path) -> Path:
        destination = self.current_draft().save_json(path)
        self.status_label.setText(f"Локальный черновик сохранён: {destination.name}")
        return destination

    def _choose_ini_path(self) -> None:
        path, _ = QFileDialog.getOpenFileName(
            self, "Загрузить Cfg.ini оригинального драйвера", str(Path.home() / "Downloads"),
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
            self, "Шаблон загружен",
            "LEDParam импортирован как шаблон Main RGB. Logo RGB остаётся неизвестным. К мыши данные не применены.",
        )

    def _choose_json_path(self) -> None:
        path, _ = QFileDialog.getOpenFileName(self, "Открыть профиль подсветки", str(Path.home()), "JSON files (*.json)")
        if not path:
            return
        try:
            self.import_json(path)
        except (OSError, ValueError, TypeError) as exc:
            QMessageBox.critical(self, "Ошибка импорта JSON", str(exc))
            return
        QMessageBox.information(self, "Черновик загружен", "Локальный черновик подсветки загружен. К мыши он не применён.")

    def _choose_export_path(self) -> None:
        path, _ = QFileDialog.getSaveFileName(
            self, "Экспорт профиля подсветки", str(Path.home() / "phantom-lighting-draft.json"), "JSON files (*.json)",
        )
        if not path:
            return
        try:
            destination = self.export_json(path)
        except (OSError, ValueError, TypeError) as exc:
            QMessageBox.critical(self, "Ошибка экспорта", str(exc))
            return
        QMessageBox.information(
            self, "Черновик сохранён", f"Сохранено в:\n{destination}\n\nПараметры не применены к мыши.",
        )


__all__ = ["LightingSettingsPage"]
