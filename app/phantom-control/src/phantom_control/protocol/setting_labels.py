"""Localized labels recovered from the original driver's text.xml resources.

This is presentation metadata only. A label does not prove that the matching
configuration visibility flag is enabled, nor does it define undocumented
EEPROM semantics.
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class SettingLabel:
    key: str
    resource_key: str
    eeprom_address: int | None
    russian: str
    english: str

    def localized(self, locale: str = "ru") -> str:
        language = _normalize_locale(locale)
        return self.russian if language == "ru" else self.english


def _normalize_locale(locale: str) -> str:
    language = locale.replace("_", "-").split("-", 1)[0].lower()
    if language not in ("ru", "en"):
        raise ValueError(f"Unsupported locale {locale!r}; use 'ru' or 'en'")
    return language


# Resource keys and exact texts are from Russian/text.xml and en/text.xml.
# EEPROM addresses are included only where the driver apply path is known.
SETTING_LABELS: dict[str, SettingLabel] = {
    "polling_rate": SettingLabel(
        key="polling_rate",
        resource_key="tc_adv_str6",
        eeprom_address=0x00,
        russian="Частота опроса",
        english="Polling Rate",
    ),
    "lod": SettingLabel(
        key="lod",
        resource_key="tc_adv_str9",
        eeprom_address=0x0A,
        russian="LOD",
        english="LOD",
    ),
    "ripple": SettingLabel(
        key="ripple",
        resource_key="tc_adv_str12",
        eeprom_address=0xB1,
        russian="Пульсация",
        english="Ripple control",
    ),
    "fix_line": SettingLabel(
        key="fix_line",
        resource_key="tc_adv_str13",
        eeprom_address=0xAF,
        russian="Линия",
        english="Angle snapping",
    ),
    "dpi_effect": SettingLabel(
        key="dpi_effect",
        resource_key="tc_adv_str14",
        eeprom_address=0x4C,
        russian="Подсветка DPI",
        english="DPI Effect",
    ),
    "sleep_time": SettingLabel(
        key="sleep_time",
        resource_key="tc_adv_str20",
        eeprom_address=0xAD,
        russian="Время спящего режима",
        english="Dormancy time",
    ),
    "debounce": SettingLabel(
        key="debounce",
        resource_key="tc_adv_str21",
        eeprom_address=0xA9,
        russian="Отклик",
        english="Debounce",
    ),
    "light_off_on_move": SettingLabel(
        key="light_off_on_move",
        resource_key="tc_adv_str23",
        eeprom_address=0xB3,
        russian="Отключить подсветку при движении",
        english="Turn off light when moving",
    ),
}


def setting_label(key: str, locale: str = "ru") -> str:
    """Return a driver's exact localized setting label by stable key."""
    try:
        descriptor = SETTING_LABELS[key]
    except KeyError as exc:
        raise KeyError(f"Unknown device setting label: {key!r}") from exc
    return descriptor.localized(locale)


# Host-side settings displayed by the Windows driver. These are deliberately
# not members of SETTING_LABELS because they do not have mouse EEPROM fields.
HOST_SETTING_LABELS: dict[str, SettingLabel] = {
    "enhance_precision": SettingLabel(
        key="enhance_precision",
        resource_key="tc_adv_str5",
        eeprom_address=None,
        russian="Улучшить точность указателя",
        english="Improve pointer precision",
    ),
}


def host_setting_label(key: str, locale: str = "ru") -> str:
    """Return a localized label for a host-side driver preference."""
    try:
        descriptor = HOST_SETTING_LABELS[key]
    except KeyError as exc:
        raise KeyError(f"Unknown host setting label: {key!r}") from exc
    return descriptor.localized(locale)


# These Cfg.ini keys control whether the Windows driver's UI exposes a
# control. They are deliberately kept separate from EEPROM field identity.
DRIVER_UI_VISIBILITY_KEYS: dict[str, str] = {
    "lod": "ShowLOD",
    "polling_rate": "ShowUsbRate",
    "ripple": "ShowRipple",
    "fix_line": "ShowFixLine",
    "debounce": "ShowDebounce",
    "sleep_time": "ShowSleep",
    "motion_sync": "ShowMotionSync",
}
