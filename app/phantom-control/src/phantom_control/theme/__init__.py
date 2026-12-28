"""Theme integration for desktop environments and generated palettes."""

from .qtct import (
    QT_PALETTE_ROLES,
    QtColorScheme,
    QtPaletteFileError,
    discover_matugen_palette,
    parse_qtct_palette,
    parse_kde_color_scheme,
    read_qtct_palette,
    read_matugen_palette,
    matugen_palette_candidates,
)

__all__ = [
    "QT_PALETTE_ROLES",
    "QtColorScheme",
    "QtPaletteFileError",
    "discover_matugen_palette",
    "parse_qtct_palette",
    "parse_kde_color_scheme",
    "read_qtct_palette",
    "read_matugen_palette",
    "matugen_palette_candidates",
]
