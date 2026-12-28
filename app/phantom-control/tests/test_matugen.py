from __future__ import annotations

from pathlib import Path

import pytest

from phantom_control.matugen import (
    MatugenColorError,
    palette_color,
    read_matugen_color,
)
from phantom_control.theme.qtct import parse_qtct_palette


def _palette_text() -> str:
    groups = []
    for key, offset in (
        ("active_colors", 0),
        ("inactive_colors", 32),
        ("disabled_colors", 64),
    ):
        colors = [
            f"#FF{(offset + index):02X}{(offset + index + 1):02X}{(offset + index + 2):02X}"
            for index in range(22)
        ]
        groups.append(f"{key}=" + ", ".join(colors))
    return "[ColorScheme]\n" + "\n".join(groups) + "\n"


def test_palette_color_prefers_accent_and_drops_alpha() -> None:
    scheme = parse_qtct_palette(_palette_text())

    assert palette_color(scheme) == ("#151617", "Accent", False)


def test_palette_color_can_use_explicit_highlight() -> None:
    scheme = parse_qtct_palette(_palette_text())

    assert palette_color(scheme, role="highlight") == ("#0C0D0E", "Highlight", False)


def test_legacy_qtct_accent_is_reported_as_highlight_fallback() -> None:
    scheme = parse_qtct_palette(
        "[ColorScheme]\n"
        + "\n".join(
            f"{key}=" + ", ".join(["#FF010203"] * 21)
            for key in ("active_colors", "inactive_colors", "disabled_colors")
        )
        + "\n"
    )

    assert palette_color(scheme) == ("#010203", "Highlight", True)


def test_palette_color_rejects_unknown_role() -> None:
    scheme = parse_qtct_palette(_palette_text())

    with pytest.raises(MatugenColorError, match="accent или highlight"):
        palette_color(scheme, role="window")


def test_read_matugen_color_records_source(tmp_path: Path) -> None:
    path = tmp_path / "matugen.conf"
    path.write_text(_palette_text(), encoding="utf-8")

    result = read_matugen_color(path)

    assert result.color == "#151617"
    assert result.source == path.resolve()
    assert result.role == "Accent"
    assert not result.fallback_used


def test_read_matugen_color_auto_discovery_is_offline(tmp_path: Path) -> None:
    path = tmp_path / "qt6ct" / "colors" / "matugen.conf"
    path.parent.mkdir(parents=True)
    path.write_text(_palette_text(), encoding="utf-8")

    result = read_matugen_color(config_home=tmp_path, environ={})

    assert result.source == path.resolve()
