"""Matugen/DMS palette extraction for the Phantom PRO RGB hook.

The desktop palette reader is intentionally independent from PySide6 so the
Matugen post-hook can run in a minimal headless Python environment. It reads
the same qt6ct/qt5ct/KDE palette files as the GUI and returns an opaque
``#RRGGBB`` value suitable for the Main RGB protocol.
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Mapping

from phantom_control.theme.qtct import (
    QtColorScheme,
    QtPaletteFileError,
    discover_matugen_palette,
    read_matugen_palette,
)


class MatugenColorError(ValueError):
    """Raised when a usable Matugen palette colour cannot be found."""


@dataclass(frozen=True, slots=True)
class MatugenPaletteColor:
    """Resolved RGB colour and the palette source that produced it."""

    color: str
    source: Path
    role: str
    fallback_used: bool = False


def _rgb_from_argb(token: str) -> str:
    if (
        not isinstance(token, str)
        or len(token) != 9
        or not token.startswith("#")
    ):
        raise MatugenColorError(
            f"Палитра вернула неподдерживаемый цвет {token!r}; "
            "ожидался #AARRGGBB"
        )
    try:
        int(token[1:], 16)
    except ValueError as error:
        raise MatugenColorError(f"Некорректный цвет палитры: {token!r}") from error
    return "#" + token[-6:].upper()


def palette_color(
    scheme: QtColorScheme,
    *,
    role: str = "accent",
) -> tuple[str, str, bool]:
    """Return ``(#RRGGBB, role_used, fallback_used)`` from a parsed palette.

    ``Accent`` is the preferred source. A legacy qtct file has no distinct
    Accent role and the parser exposes Highlight as its fallback. Explicit
    ``highlight`` mode skips the Accent preference.
    """
    if not isinstance(scheme, QtColorScheme):
        raise TypeError("scheme must be a QtColorScheme")
    if not isinstance(role, str):
        raise TypeError("role must be a string")

    normalized = role.strip().lower()
    if normalized == "accent":
        candidates = (("Accent", False), ("Highlight", True))
    elif normalized == "highlight":
        candidates = (("Highlight", False),)
    else:
        raise MatugenColorError("role должен быть accent или highlight")

    errors: list[str] = []
    for role_name, fallback_used in candidates:
        try:
            if (
                normalized == "accent"
                and role_name == "Accent"
                and scheme.accent_is_fallback
            ):
                # qtct's legacy 21-role format is extended by copying
                # Highlight into Accent. Do not report that synthetic role as
                # a distinct accent colour.
                role_name = "Highlight"
                fallback_used = True
            return (
                _rgb_from_argb(scheme.color(role_name)),
                role_name,
                fallback_used,
            )
        except (KeyError, MatugenColorError) as error:
            errors.append(str(error))

    raise MatugenColorError(
        "Не удалось извлечь цвет Matugen: " + "; ".join(errors)
    )


def read_matugen_color(
    path: str | Path | None = None,
    *,
    role: str = "accent",
    config_home: Path | None = None,
    environ: Mapping[str, str] | None = None,
) -> MatugenPaletteColor:
    """Read one Matugen/DMS palette and resolve its Accent/Highlight colour.

    When ``path`` is omitted, the normal qtengine/qt6ct/qt5ct discovery order
    is used. No HID device is enumerated or opened by this function.
    """
    if path is None:
        selected = discover_matugen_palette(
            config_home=config_home,
            environ=environ,
        )
        if selected is None:
            raise MatugenColorError(
                "Файл палитры Matugen не найден. Укажите --palette или "
                "настройте qt6ct/colors/matugen.conf"
            )
    else:
        selected = Path(path).expanduser().resolve()

    try:
        scheme = read_matugen_palette(selected)
    except (OSError, QtPaletteFileError) as error:
        raise MatugenColorError(
            f"Не удалось прочитать палитру {selected}: {error}"
        ) from error

    color, role_used, fallback_used = palette_color(scheme, role=role)
    return MatugenPaletteColor(
        color=color,
        source=selected.resolve(),
        role=role_used,
        fallback_used=fallback_used,
    )


__all__ = [
    "MatugenColorError",
    "MatugenPaletteColor",
    "palette_color",
    "read_matugen_color",
]
