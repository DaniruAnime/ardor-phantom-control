from __future__ import annotations

import os

import pytest

PySide6 = pytest.importorskip("PySide6")

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

from PySide6.QtGui import QColor, QPalette  # noqa: E402
from PySide6.QtWidgets import QApplication  # noqa: E402

from phantom_control.theme.qtct import parse_qtct_palette  # noqa: E402
from phantom_control.ui.theme import apply_color_scheme  # noqa: E402


def _palette_text(role_count: int = 22) -> str:
    rows = []
    for key, base in (("active_colors", 10), ("inactive_colors", 40), ("disabled_colors", 70)):
        colors = []
        for index in range(role_count):
            value = (base + index) & 0xFF
            colors.append(f"#FF{value:02X}{(value + 1) & 0xFF:02X}{(value + 2) & 0xFF:02X}")
        rows.append(f"{key}=" + ", ".join(colors))
    return "[ColorScheme]\n" + "\n".join(rows) + "\n"


def test_apply_color_scheme_sets_named_roles_without_enum_sentinel() -> None:
    app = QApplication.instance() or QApplication([])
    scheme = parse_qtct_palette(_palette_text())

    apply_color_scheme(app, scheme)

    current = app.palette()
    assert current.color(QPalette.ColorGroup.Active, QPalette.ColorRole.Window) == QColor(
        scheme.color("Window", "active")
    )
    assert current.color(QPalette.ColorGroup.Inactive, QPalette.ColorRole.Highlight) == QColor(
        scheme.color("Highlight", "inactive")
    )
    assert current.color(QPalette.ColorGroup.Disabled, QPalette.ColorRole.ButtonText) == QColor(
        scheme.color("ButtonText", "disabled")
    )

    # Qt >= 6.6 exposes Accent; older Qt should simply omit the unsupported role.
    accent_role = getattr(QPalette.ColorRole, "Accent", None)
    if accent_role is not None:
        assert current.color(QPalette.ColorGroup.Active, accent_role) == QColor(
            scheme.color("Accent", "active")
        )


def test_apply_color_scheme_keeps_invalid_palette_color_unchanged() -> None:
    app = QApplication.instance() or QApplication([])
    before = QColor("#123456")
    palette = QPalette(app.palette())
    palette.setColor(QPalette.ColorGroup.Active, QPalette.ColorRole.Window, before)
    app.setPalette(palette)

    scheme = parse_qtct_palette(_palette_text())
    # Build a scheme with a deliberately invalid token while preserving shape.
    from dataclasses import replace

    active = list(scheme.active)
    active[QT_WINDOW_INDEX] = "not-a-color"
    invalid_scheme = replace(scheme, active=tuple(active))
    apply_color_scheme(app, invalid_scheme)

    assert app.palette().color(QPalette.ColorGroup.Active, QPalette.ColorRole.Window) == before


QT_WINDOW_INDEX = 10
