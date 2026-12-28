from __future__ import annotations

import configparser
import json
import os
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Mapping


# Serialized QPalette::ColorRole order used by qt5ct/qt6ct.
# Qt 6.6 added Accent at index 21; older 21-entry files inherit it from Highlight.
QT_PALETTE_ROLES: tuple[str, ...] = (
    "WindowText",
    "Button",
    "Light",
    "Midlight",
    "Dark",
    "Mid",
    "Text",
    "BrightText",
    "ButtonText",
    "Base",
    "Window",
    "Shadow",
    "Highlight",
    "HighlightedText",
    "Link",
    "LinkVisited",
    "AlternateBase",
    "NoRole",
    "ToolTipBase",
    "ToolTipText",
    "PlaceholderText",
    "Accent",
)

_COLOR_RE = re.compile(r"^#(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$")


class QtPaletteFileError(ValueError):
    """Raised when a DMS/Matugen Qt color scheme cannot be parsed safely."""


@dataclass(frozen=True, slots=True)
class QtColorScheme:
    """Palette normalized to #AARRGGBB for Active/Inactive/Disabled groups."""

    active: tuple[str, ...]
    inactive: tuple[str, ...]
    disabled: tuple[str, ...]
    source: Path | None = None
    accent_is_fallback: bool = False

    def color(self, role: str, group: str = "active") -> str:
        try:
            index = QT_PALETTE_ROLES.index(role)
        except ValueError as error:
            raise KeyError(f"Неизвестная роль QPalette: {role}") from error
        try:
            colors = getattr(self, group.lower())
        except AttributeError as error:
            raise KeyError(f"Неизвестная группа палитры: {group}") from error
        return colors[index]

    @property
    def is_dark(self) -> bool:
        color = self.color("Window")
        rgb = color[-6:]
        red, green, blue = (int(rgb[i:i + 2], 16) for i in (0, 2, 4))
        luminance = (0.2126 * red + 0.7152 * green + 0.0722 * blue) / 255
        return luminance < 0.5

    def as_dict(self) -> dict[str, dict[str, str]]:
        return {
            group: dict(zip(QT_PALETTE_ROLES, getattr(self, group)))
            for group in ("active", "inactive", "disabled")
        }


def _normalize_color(token: str, *, key: str, index: int) -> str:
    value = token.strip().strip('"').strip("'")
    if not _COLOR_RE.fullmatch(value):
        raise QtPaletteFileError(
            f"{key}[{index}]: ожидался цвет #RRGGBB или #AARRGGBB, получено {value!r}"
        )
    value = value.upper()
    return "#FF" + value[1:] if len(value) == 7 else value


def _parse_color_group(raw: str, key: str) -> tuple[str, ...]:
    tokens = [part.strip() for part in raw.split(",") if part.strip()]
    if len(tokens) not in (21, 22):
        raise QtPaletteFileError(
            f"[ColorScheme] {key}: ожидалось 21 или 22 цвета, получено {len(tokens)}"
        )
    colors = [
        _normalize_color(token, key=key, index=index)
        for index, token in enumerate(tokens)
    ]
    # qt6ct appends Highlight as Accent for legacy 21-role scheme files.
    if len(colors) == 21:
        colors.append(colors[QT_PALETTE_ROLES.index("Highlight")])
    return tuple(colors)


def parse_qtct_palette(text: str, *, source: Path | None = None) -> QtColorScheme:
    """Parse DMS/Matugen qt5ct/qt6ct `.conf` text."""
    parser = configparser.ConfigParser(
        interpolation=None,
        strict=False,
        delimiters=("=",),
        comment_prefixes=(";", "#"),
    )
    parser.optionxform = str.lower
    try:
        parser.read_string(text)
    except configparser.Error as error:
        raise QtPaletteFileError(f"Некорректный INI-файл: {error}") from error
    if not parser.has_section("ColorScheme"):
        raise QtPaletteFileError("В файле отсутствует секция [ColorScheme]")

    section = parser["ColorScheme"]
    groups: dict[str, tuple[str, ...]] = {}
    legacy_accent = False
    for key in ("active_colors", "inactive_colors", "disabled_colors"):
        raw = section.get(key)
        if raw is None:
            raise QtPaletteFileError(f"В [ColorScheme] отсутствует {key}")
        if key == "active_colors":
            legacy_accent = len(
                [part for part in raw.split(",") if part.strip()]
            ) == 21
        groups[key.removesuffix("_colors")] = _parse_color_group(raw, key)

    return QtColorScheme(
        active=groups["active"],
        inactive=groups["inactive"],
        disabled=groups["disabled"],
        source=source,
        accent_is_fallback=legacy_accent,
    )


def read_qtct_palette(path: str | Path) -> QtColorScheme:
    """Read a qt5ct/qt6ct color scheme file."""
    palette_path = Path(path).expanduser().resolve()
    try:
        content = palette_path.read_text(encoding="utf-8-sig")
    except OSError as error:
        raise QtPaletteFileError(f"Не удалось прочитать {palette_path}: {error}") from error
    return parse_qtct_palette(content, source=palette_path)


def _parse_kde_color(raw: str, *, section: str, key: str) -> str:
    value = raw.strip().strip('"').strip("'")
    if _COLOR_RE.fullmatch(value):
        return _normalize_color(value, key=f"{section}.{key}", index=0)
    parts = [part.strip() for part in value.split(",")]
    if len(parts) not in (3, 4):
        raise QtPaletteFileError(f"{section}.{key}: ожидался RGB/RGBA или #RRGGBB")
    try:
        channels = [int(part, 10) for part in parts]
    except ValueError as error:
        raise QtPaletteFileError(f"{section}.{key}: некорректные RGB-значения") from error
    if any(channel < 0 or channel > 255 for channel in channels):
        raise QtPaletteFileError(f"{section}.{key}: RGB-значения должны быть от 0 до 255")
    if len(channels) == 3:
        red, green, blue = channels
        alpha = 255
    else:
        red, green, blue, alpha = channels
    return f"#{alpha:02X}{red:02X}{green:02X}{blue:02X}"


def _mix_color(color: str, target: tuple[int, int, int], amount: float) -> str:
    rgb = [int(color[index:index + 2], 16) for index in (3, 5, 7)]
    blended = [
        round(channel * (1 - amount) + goal * amount)
        for channel, goal in zip(rgb, target)
    ]
    return "#FF{:02X}{:02X}{:02X}".format(*blended)


def parse_kde_color_scheme(text: str, *, source: Path | None = None) -> QtColorScheme:
    """Convert a KDE KColorScheme `.colors` file (used by qtengine) to QPalette."""
    parser = configparser.ConfigParser(
        interpolation=None,
        strict=False,
        comment_prefixes=(";", "#"),
    )
    parser.optionxform = str.lower
    try:
        parser.read_string(text)
    except configparser.Error as error:
        raise QtPaletteFileError(f"Некорректный KDE color scheme: {error}") from error

    def get(section_name: str, key: str, fallback: str | None = None) -> str:
        if not parser.has_section(section_name):
            if fallback is None:
                raise QtPaletteFileError(f"В KDE color scheme отсутствует [{section_name}].{key}")
            return fallback
        value = parser.get(section_name, key, fallback=fallback)
        if value is None:
            raise QtPaletteFileError(f"В [{section_name}] отсутствует {key}")
        return _parse_kde_color(value, section=section_name, key=key)

    window_bg = get("Colors:Window", "BackgroundNormal")
    window_fg = get("Colors:Window", "ForegroundNormal")
    view_bg = get("Colors:View", "BackgroundNormal", window_bg)
    view_alt = get("Colors:View", "BackgroundAlternate", view_bg)
    view_fg = get("Colors:View", "ForegroundNormal", window_fg)
    view_inactive = get("Colors:View", "ForegroundInactive", view_fg)
    button_bg = get("Colors:Button", "BackgroundNormal", window_bg)
    button_fg = get("Colors:Button", "ForegroundNormal", window_fg)
    selection_bg = get("Colors:Selection", "BackgroundNormal", button_bg)
    selection_fg = get("Colors:Selection", "ForegroundNormal", window_fg)
    tooltip_bg = get("Colors:Tooltip", "BackgroundNormal", view_bg)
    tooltip_fg = get("Colors:Tooltip", "ForegroundNormal", view_fg)
    link = get("Colors:View", "ForegroundLink", selection_bg)
    visited = get("Colors:View", "ForegroundVisited", link)
    accent = get("Colors:Window", "DecorationFocus", selection_bg)
    bright_text = get("Colors:Complementary", "ForegroundNormal", window_fg)
    shadow = _mix_color(window_bg, (0, 0, 0), 0.58)

    def group(window_text: str, text_color: str, button_text: str, placeholder: str) -> tuple[str, ...]:
        values = [
            window_text, button_bg,
            _mix_color(button_bg, (255, 255, 255), 0.42),
            _mix_color(button_bg, (255, 255, 255), 0.22),
            _mix_color(button_bg, (0, 0, 0), 0.38),
            _mix_color(button_bg, (0, 0, 0), 0.18),
            text_color, bright_text, button_text, view_bg, window_bg, shadow,
            selection_bg, selection_fg, link, visited, view_alt, window_bg,
            tooltip_bg, tooltip_fg, placeholder, accent,
        ]
        return tuple(values)

    return QtColorScheme(
        active=group(window_fg, view_fg, button_fg, view_inactive),
        inactive=group(view_inactive, view_inactive, button_fg, view_inactive),
        disabled=group(view_inactive, view_inactive, view_inactive, view_inactive),
        source=source,
    )


def read_matugen_palette(path: str | Path) -> QtColorScheme:
    """Read a qt5ct/qt6ct `.conf` or qtengine KColorScheme `.colors` file."""
    palette_path = Path(path).expanduser().resolve()
    try:
        content = palette_path.read_text(encoding="utf-8-sig")
    except OSError as error:
        raise QtPaletteFileError(f"Не удалось прочитать {palette_path}: {error}") from error
    if "[ColorScheme]" in content:
        return parse_qtct_palette(content, source=palette_path)
    if "[Colors:Window]" in content and "[Colors:View]" in content:
        return parse_kde_color_scheme(content, source=palette_path)
    raise QtPaletteFileError(
        "Неизвестный формат: ожидалась [ColorScheme] (qt6ct/qt5ct) "
        "или [Colors:Window] и [Colors:View] (KColorScheme/qtengine)"
    )


def _read_qtct_selected_scheme(config_file: Path) -> Path | None:
    if not config_file.is_file():
        return None
    parser = configparser.ConfigParser(interpolation=None, strict=False)
    parser.optionxform = str.lower
    try:
        parser.read(config_file, encoding="utf-8-sig")
        raw = parser.get("Appearance", "color_scheme_path", fallback="").strip()
    except (OSError, configparser.Error):
        return None
    if not raw:
        return None
    expanded = Path(os.path.expandvars(raw)).expanduser()
    if expanded.name.lower() != "matugen.conf":
        return None
    return expanded


def _qtengine_color_scheme(config_home: Path, environ: Mapping[str, str]) -> Path | None:
    config_value = environ.get("QTENGINE_CONFIG", "").strip()
    config_path = (
        Path(os.path.expandvars(config_value)).expanduser()
        if config_value
        else config_home / "qtengine" / "config.json"
    )
    if not config_path.is_file():
        return None
    try:
        data = json.loads(config_path.read_text(encoding="utf-8-sig"))
        raw_path = data.get("theme", {}).get("colorScheme")
    except (OSError, ValueError, AttributeError, TypeError):
        return None
    if not isinstance(raw_path, str) or not raw_path.strip():
        return None
    return Path(os.path.expandvars(raw_path)).expanduser()


def matugen_palette_candidates(
    *,
    config_home: Path | None = None,
    environ: Mapping[str, str] | None = None,
) -> tuple[Path, ...]:
    """Return DMS Matugen Qt palette files in preference order."""
    env = os.environ if environ is None else environ
    root = Path(config_home or env.get("XDG_CONFIG_HOME", Path.home() / ".config")).expanduser()
    platform_theme = (
        env.get("QT_QPA_PLATFORMTHEME_QT6")
        or env.get("QT_QPA_PLATFORMTHEME")
        or ""
    ).lower()

    candidates: list[Path] = []
    explicit = env.get("PHANTOM_CONTROL_QT_PALETTE", "").strip()
    if explicit:
        candidates.append(Path(os.path.expandvars(explicit)).expanduser())

    engine_scheme = _qtengine_color_scheme(root, env)
    if "qtengine" in platform_theme and engine_scheme is not None:
        candidates.append(engine_scheme)

    preferred = "qt5ct" if "qt5ct" in platform_theme else "qt6ct"
    other = "qt6ct" if preferred == "qt5ct" else "qt5ct"
    for backend in (preferred, other):
        selected = _read_qtct_selected_scheme(root / backend / f"{backend}.conf")
        if selected is not None:
            candidates.append(selected)
        candidates.append(root / backend / "colors" / "matugen.conf")

    if engine_scheme is not None:
        candidates.append(engine_scheme)

    unique: list[Path] = []
    seen: set[str] = set()
    for path in candidates:
        normalized = str(path.expanduser().absolute())
        if normalized not in seen:
            seen.add(normalized)
            unique.append(Path(normalized))
    return tuple(unique)


def discover_matugen_palette(
    *,
    config_home: Path | None = None,
    environ: Mapping[str, str] | None = None,
) -> Path | None:
    """Find the first existing and parseable DMS-generated Qt palette."""
    for candidate in matugen_palette_candidates(config_home=config_home, environ=environ):
        if not candidate.is_file():
            continue
        try:
            read_matugen_palette(candidate)
        except QtPaletteFileError:
            continue
        return candidate.resolve()
    return None
