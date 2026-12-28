"""Parser for the original ARDOR driver Cfg.ini.

This module imports *configuration metadata only*. It does not communicate
with the mouse, infer EEPROM contents, or perform host-system changes.

The parser intentionally distinguishes:
- sensor/device identity;
- configured DPI stages and DPI colours;
- driver UI visibility/layout settings;
- host-only Windows preferences;
- unknown INI keys, which are preserved as raw strings.
"""

from __future__ import annotations

import configparser
from dataclasses import dataclass
from pathlib import Path
from typing import Mapping

from phantom_control.driver_ui_config import (
    DpiStageUiLayout,
    EnhancePrecisionSetting,
)


class DriverConfigError(ValueError):
    """Raised when a driver INI file is malformed or internally inconsistent."""


def _parse_integer(value: str, *, key: str, decimal_only: bool = False) -> int:
    raw = value.strip()
    if not raw:
        raise DriverConfigError(f"{key}: empty integer value")
    try:
        return int(raw, 10 if decimal_only else 0)
    except ValueError as exc:
        raise DriverConfigError(f"{key}: invalid integer {value!r}") from exc


def _parse_integer_list(value: str, *, key: str, decimal_only: bool = True) -> tuple[int, ...]:
    parts = value.split(",")
    if not parts or any(not part.strip() for part in parts):
        raise DriverConfigError(f"{key}: empty item in comma-separated list")
    return tuple(
        _parse_integer(part, key=f"{key}[{index}]", decimal_only=decimal_only)
        for index, part in enumerate(parts)
    )


def _optional_int(
    section: configparser.SectionProxy,
    key: str,
    *,
    decimal_only: bool = False,
) -> int | None:
    value = section.get(key, fallback=None)
    if value is None:
        return None
    return _parse_integer(value, key=key, decimal_only=decimal_only)


def _parse_flag(
    section: configparser.SectionProxy,
    key: str,
) -> bool | None:
    value = _optional_int(section, key, decimal_only=True)
    if value is None:
        return None
    if value not in (0, 1):
        raise DriverConfigError(f"{key}: expected 0 or 1, got {value}")
    return bool(value)


@dataclass(frozen=True, slots=True)
class DpiColor:
    """One RGB colour assigned to a configured DPI stage."""

    red: int
    green: int
    blue: int

    def __post_init__(self) -> None:
        for name, value in (("red", self.red), ("green", self.green), ("blue", self.blue)):
            if isinstance(value, bool) or not isinstance(value, int) or not 0 <= value <= 255:
                raise DriverConfigError(f"DPI colour {name} must be a byte")

    @property
    def hex_rgb(self) -> str:
        return f"#{self.red:02X}{self.green:02X}{self.blue:02X}"


@dataclass(frozen=True, slots=True)
class DriverLedDefaults:
    """The six ``LEDParam`` values from [OPT].

    Original configuration order is mode, speed, brightness, red, green, blue.
    Codes are preserved as integers; UI range conversion is a separate task.
    """

    mode: int
    speed: int
    brightness: int
    red: int
    green: int
    blue: int

    @classmethod
    def parse(cls, value: str) -> "DriverLedDefaults":
        values = _parse_integer_list(value, key="LEDParam")
        if len(values) != 6:
            raise DriverConfigError(f"LEDParam: expected 6 values, got {len(values)}")
        if not 0 <= values[0] <= 0xFF:
            raise DriverConfigError("LEDParam mode must fit in one byte")
        if not 0 <= values[1] <= 0xFF or not 0 <= values[2] <= 0xFF:
            raise DriverConfigError("LEDParam speed and brightness must fit in one byte")
        return cls(
            mode=values[0],
            speed=values[1],
            brightness=values[2],
            red=values[3],
            green=values[4],
            blue=values[5],
        )

    @property
    def color(self) -> DpiColor:
        return DpiColor(self.red, self.green, self.blue)


# These keys are read by the driver's DEV_n configuration parser. Missing keys
# remain None: presence/visibility must not be inferred from an absent key.
DEVICE_UI_FLAG_KEYS = (
    "ShowLOD",
    "ShowUsbRate",
    "ShowRipple",
    "ShowFixLine",
    "ShowMainEffect",
    "ShowLogoEffect",
    "ShowDebounce",
    "ShowXY",
    "ShowRGBSw",
    "ShowSleep",
    "ShowDpiColor",
    "ShowDpiLED",
    "ShowDpi",
    "ShowMotionSync",
)

# Extra controls/limits are retained by their original INI names. They are
# configuration metadata, not necessarily hardware registers.
DEVICE_OPTION_KEYS = (
    "DpiMenuMask",
    "DpiUILevels",
    "SetDPIByClick",
    "DpiLEDMode",
    "LedMask",
    "DpiColorReadOnly",
    "DpiLimit",
    "DPIRANGE",
    "DPIRANGEALIAS",
    "DPISET",
    "DPIHW",
    "KEYH",
    "MDNUM",
    "KM",
    "DR",
)


@dataclass(frozen=True, slots=True)
class DriverDeviceConfig:
    """One [DEV_n] section selected for the requested mouse identity."""

    section_name: str
    sensor_id: int
    cid: int
    mid: int
    dpi_stage_count: int
    dpi_stage_layout: DpiStageUiLayout
    dpi_values: tuple[int, ...]
    dpi_colors: tuple[DpiColor, ...]
    default_level_raw: int | None
    ui_flags: Mapping[str, bool | None]
    options: Mapping[str, str]

    @property
    def dpi_pairs(self) -> tuple[tuple[int, DpiColor | None], ...]:
        return tuple(
            (dpi, self.dpi_colors[index] if index < len(self.dpi_colors) else None)
            for index, dpi in enumerate(self.dpi_values)
        )


@dataclass(frozen=True, slots=True)
class DriverOptions:
    """Values from [OPT], with Windows-only preferences kept separate."""

    title: str | None
    vendor_id: int | None
    product_id: int | None
    secondary_product_id: int | None
    enhance_precision: EnhancePrecisionSetting | None
    debounce_default_ms: int | None
    sensor3395_ui_max: int | None
    led_defaults: DriverLedDefaults | None
    raw_options: Mapping[str, str]


@dataclass(frozen=True, slots=True)
class DriverConfiguration:
    """Parsed driver configuration metadata for offline use."""

    options: DriverOptions
    devices: tuple[DriverDeviceConfig, ...]

    def find_device(self, *, sensor_id: int, cid: int, mid: int) -> DriverDeviceConfig:
        matches = [
            device for device in self.devices
            if (device.sensor_id, device.cid, device.mid) == (sensor_id, cid, mid)
        ]
        if len(matches) != 1:
            raise DriverConfigError(
                "Expected exactly one DEV_n section for "
                f"sensor=0x{sensor_id:04X}, CID=0x{cid:02X}, MID=0x{mid:02X}; "
                f"found {len(matches)}"
            )
        return matches[0]


def _parse_device_section(name: str, section: configparser.SectionProxy) -> DriverDeviceConfig:
    sensor_id = _optional_int(section, "Sensor")
    cid = _optional_int(section, "CID")
    mid = _optional_int(section, "MID")
    dm = _optional_int(section, "DM", decimal_only=True)
    if sensor_id is None or cid is None or mid is None:
        raise DriverConfigError(f"[{name}]: Sensor, CID and MID are required")
    if dm is None:
        raise DriverConfigError(f"[{name}]: DM is required")
    if not 1 <= dm <= 8:
        raise DriverConfigError(f"[{name}]: DM must be in range 1..8, got {dm}")

    dpi_raw = section.get("DPI", fallback=None)
    dc_raw = section.get("DC", fallback=None)
    if dpi_raw is None:
        raise DriverConfigError(f"[{name}]: DPI list is required")
    if dc_raw is None:
        raise DriverConfigError(f"[{name}]: DC list is required")

    dpi_values = _parse_integer_list(dpi_raw, key=f"{name}.DPI")
    if len(dpi_values) != dm:
        raise DriverConfigError(
            f"[{name}]: DPI contains {len(dpi_values)} values, DM declares {dm}"
        )
    if any(value <= 0 or value > 0xFFFFFFFF for value in dpi_values):
        raise DriverConfigError(f"[{name}]: DPI values must be positive 32-bit integers")

    dc_values = _parse_integer_list(dc_raw, key=f"{name}.DC")
    if len(dc_values) != dm * 3:
        raise DriverConfigError(
            f"[{name}]: DC contains {len(dc_values)} values, expected {dm * 3} (RGB per DPI stage)"
        )
    if any(not 0 <= value <= 255 for value in dc_values):
        raise DriverConfigError(f"[{name}]: DC RGB components must be in range 0..255")
    dpi_colors = tuple(
        DpiColor(*dc_values[index:index + 3])
        for index in range(0, len(dc_values), 3)
    )

    dpih = section.get("DPIH", fallback=None)
    dpi_layout = DpiStageUiLayout.from_ini_value(dpih)
    default_level = _optional_int(section, "DEFLEVEL", decimal_only=True)
    ui_flags = {key: _parse_flag(section, key) for key in DEVICE_UI_FLAG_KEYS}
    options = {
        key: section.get(key)
        for key in DEVICE_OPTION_KEYS
        if section.get(key, fallback=None) is not None
    }

    return DriverDeviceConfig(
        section_name=name,
        sensor_id=sensor_id,
        cid=cid,
        mid=mid,
        dpi_stage_count=dm,
        dpi_stage_layout=dpi_layout,
        dpi_values=dpi_values,
        dpi_colors=dpi_colors,
        default_level_raw=default_level,
        ui_flags=ui_flags,
        options=options,
    )


def _parse_options(section: configparser.SectionProxy | None) -> DriverOptions:
    if section is None:
        return DriverOptions(None, None, None, None, None, None, None, None, {})

    enhance_raw = section.get("EnhancePrecision", fallback=None)
    enhance = (
        None if enhance_raw is None
        else EnhancePrecisionSetting.from_ini_value(enhance_raw)
    )
    led_raw = section.get("LEDParam", fallback=None)
    led_defaults = None if led_raw is None else DriverLedDefaults.parse(led_raw)

    debounce = _optional_int(section, "Debounce", decimal_only=True)
    sensor_max = _optional_int(section, "Sensor3395Max", decimal_only=True)
    if debounce is not None and not 0 <= debounce <= 0xFFFF:
        raise DriverConfigError("[OPT].Debounce must fit in an unsigned 16-bit value")
    if sensor_max is not None and sensor_max <= 0:
        raise DriverConfigError("[OPT].Sensor3395Max must be positive")

    raw_options = {key: value for key, value in section.items()}
    return DriverOptions(
        title=section.get("Title", fallback=None),
        vendor_id=_optional_int(section, "VID"),
        product_id=_optional_int(section, "PID"),
        secondary_product_id=_optional_int(section, "PID2"),
        enhance_precision=enhance,
        debounce_default_ms=debounce,
        sensor3395_ui_max=sensor_max,
        led_defaults=led_defaults,
        raw_options=raw_options,
    )


def parse_driver_ini_text(text: str) -> DriverConfiguration:
    """Parse an INI string without opening a device or modifying the host."""

    parser = configparser.ConfigParser(
        interpolation=None,
        strict=True,
        delimiters=("=",),
        comment_prefixes=(";", "#"),
        inline_comment_prefixes=None,
        empty_lines_in_values=False,
    )
    parser.optionxform = str  # preserve original mixed-case option names
    try:
        parser.read_string(text)
    except configparser.Error as exc:
        raise DriverConfigError(f"Invalid driver INI: {exc}") from exc

    device_sections = tuple(
        (name, parser[name])
        for name in parser.sections()
        if name.upper().startswith("DEV_")
    )
    if not device_sections:
        raise DriverConfigError("No [DEV_n] device sections found")

    devices = tuple(_parse_device_section(name, section) for name, section in device_sections)
    options = _parse_options(parser["OPT"] if parser.has_section("OPT") else None)

    if options.vendor_id is not None and not 0 <= options.vendor_id <= 0xFFFF:
        raise DriverConfigError("[OPT].VID must fit in 16 bits")
    if options.product_id is not None and not 0 <= options.product_id <= 0xFFFF:
        raise DriverConfigError("[OPT].PID must fit in 16 bits")
    if options.secondary_product_id is not None and not 0 <= options.secondary_product_id <= 0xFFFF:
        raise DriverConfigError("[OPT].PID2 must fit in 16 bits")

    return DriverConfiguration(options=options, devices=devices)


def load_driver_ini(path: str | Path) -> DriverConfiguration:
    """Load a driver INI file as UTF-8/ASCII text, strictly and offline."""

    ini_path = Path(path)
    try:
        text = ini_path.read_text(encoding="utf-8-sig")
    except (OSError, UnicodeError) as exc:
        raise DriverConfigError(f"Cannot read driver INI {ini_path}: {exc}") from exc
    return parse_driver_ini_text(text)
