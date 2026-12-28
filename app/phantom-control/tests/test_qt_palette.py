from __future__ import annotations

from pathlib import Path

import pytest

from phantom_control.theme.qtct import (
    QT_PALETTE_ROLES,
    QtPaletteFileError,
    discover_matugen_palette,
    matugen_palette_candidates,
    parse_qtct_palette,
    read_qtct_palette,
)


def make_palette_text(role_count: int = 21) -> str:
    groups: list[str] = []
    for key, offset in (("active_colors", 0), ("inactive_colors", 20), ("disabled_colors", 40)):
        colors = []
        for index in range(role_count):
            value = (index + offset) & 0xFF
            colors.append(f"#FF{value:02X}{(value + 1) & 0xFF:02X}{(value + 2) & 0xFF:02X}")
        groups.append(f"{key}=" + ", ".join(colors))
    return "[ColorScheme]\n" + "\n".join(groups) + "\n"


def write_palette(path: Path, role_count: int = 21) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(make_palette_text(role_count), encoding="utf-8")
    return path


def test_parse_legacy_21_role_palette_adds_accent_from_highlight() -> None:
    scheme = parse_qtct_palette(make_palette_text(21))

    assert len(scheme.active) == 22
    assert scheme.active[QT_PALETTE_ROLES.index("Accent")] == scheme.active[
        QT_PALETTE_ROLES.index("Highlight")
    ]
    assert scheme.color("Window") == scheme.active[10]
    assert scheme.color("Window", "inactive") == scheme.inactive[10]


def test_parse_22_role_palette_preserves_explicit_accent() -> None:
    scheme = parse_qtct_palette(make_palette_text(22))
    assert scheme.active[21] != scheme.active[12]


def test_parse_rgb_is_normalized_to_argb() -> None:
    text = make_palette_text(21).replace("#FF000102", "#000102", 1)
    scheme = parse_qtct_palette(text)
    assert scheme.active[0] == "#FF000102"


def test_invalid_color_is_rejected() -> None:
    text = make_palette_text().replace("#FF000102", "not-a-color", 1)
    with pytest.raises(QtPaletteFileError, match="ожидался цвет"):
        parse_qtct_palette(text)


def test_missing_color_group_is_rejected() -> None:
    colors = ", ".join(["#FF010203"] * 21)
    text = f"[ColorScheme]\nactive_colors={colors}\n"
    with pytest.raises(QtPaletteFileError, match="inactive_colors"):
        parse_qtct_palette(text)


def test_wrong_role_count_is_rejected() -> None:
    with pytest.raises(QtPaletteFileError, match="21 или 22"):
        parse_qtct_palette(make_palette_text(20))


def test_palette_dark_detection() -> None:
    scheme = parse_qtct_palette(make_palette_text())
    assert scheme.is_dark


def test_read_palette_records_resolved_source(tmp_path: Path) -> None:
    path = write_palette(tmp_path / "matugen.conf")
    scheme = read_qtct_palette(path)
    assert scheme.source == path.resolve()


def test_discover_prefers_qt6ct_by_default(tmp_path: Path) -> None:
    qt6 = write_palette(tmp_path / "qt6ct" / "colors" / "matugen.conf")
    write_palette(tmp_path / "qt5ct" / "colors" / "matugen.conf")

    found = discover_matugen_palette(config_home=tmp_path, environ={})
    assert found == qt6.resolve()


def test_discover_respects_qt5ct_platform_theme(tmp_path: Path) -> None:
    write_palette(tmp_path / "qt6ct" / "colors" / "matugen.conf")
    qt5 = write_palette(tmp_path / "qt5ct" / "colors" / "matugen.conf")

    found = discover_matugen_palette(
        config_home=tmp_path,
        environ={"QT_QPA_PLATFORMTHEME": "qt5ct"},
    )
    assert found == qt5.resolve()


def test_explicit_environment_path_has_highest_priority(tmp_path: Path) -> None:
    explicit = write_palette(tmp_path / "custom" / "matugen.conf")
    write_palette(tmp_path / "qt6ct" / "colors" / "matugen.conf")

    found = discover_matugen_palette(
        config_home=tmp_path,
        environ={"PHANTOM_CONTROL_QT_PALETTE": str(explicit)},
    )
    assert found == explicit.resolve()


def test_qt6ct_selected_matugen_path_is_respected(tmp_path: Path) -> None:
    selected = write_palette(tmp_path / "generated" / "matugen.conf")
    config = tmp_path / "qt6ct" / "qt6ct.conf"
    config.parent.mkdir(parents=True)
    config.write_text(
        "[Appearance]\n"
        f"color_scheme_path={selected}\n"
        "custom_palette=true\n",
        encoding="utf-8",
    )
    write_palette(tmp_path / "qt6ct" / "colors" / "matugen.conf")

    candidates = matugen_palette_candidates(config_home=tmp_path, environ={})
    assert candidates[0] == selected.resolve()
    assert discover_matugen_palette(config_home=tmp_path, environ={}) == selected.resolve()


def test_selected_non_matugen_scheme_is_not_mistaken_for_live_matugen(tmp_path: Path) -> None:
    custom = write_palette(tmp_path / "qt6ct" / "colors" / "Breeze.conf")
    config = tmp_path / "qt6ct" / "qt6ct.conf"
    config.parent.mkdir(parents=True, exist_ok=True)
    config.write_text(f"[Appearance]\ncolor_scheme_path={custom}\n", encoding="utf-8")
    live = write_palette(tmp_path / "qt6ct" / "colors" / "matugen.conf")

    assert discover_matugen_palette(config_home=tmp_path, environ={}) == live.resolve()


def make_kde_color_scheme() -> str:
    return """[Colors:Window]
BackgroundNormal=24, 26, 32
ForegroundNormal=235, 238, 245
DecorationFocus=120, 110, 220

[Colors:View]
BackgroundNormal=18, 20, 26
BackgroundAlternate=30, 32, 40
ForegroundNormal=235, 238, 245
ForegroundInactive=130, 135, 148
ForegroundLink=110, 160, 240
ForegroundVisited=180, 130, 220

[Colors:Button]
BackgroundNormal=42, 45, 54
ForegroundNormal=235, 238, 245

[Colors:Selection]
BackgroundNormal=120, 110, 220
ForegroundNormal=255, 255, 255

[Colors:Tooltip]
BackgroundNormal=35, 38, 46
ForegroundNormal=245, 245, 250

[Colors:Complementary]
ForegroundNormal=255, 255, 255
"""


def test_parse_kde_color_scheme_maps_kcolor_groups_to_qpalette() -> None:
    from phantom_control.theme.qtct import parse_kde_color_scheme

    scheme = parse_kde_color_scheme(make_kde_color_scheme())
    assert len(scheme.active) == 22
    assert scheme.color("Window") == "#FF181A20"
    assert scheme.color("Base") == "#FF12141A"
    assert scheme.color("Highlight") == "#FF786EDC"
    assert scheme.color("Accent") == "#FF786EDC"
    assert scheme.is_dark


def test_read_matugen_palette_detects_kde_scheme(tmp_path: Path) -> None:
    from phantom_control.theme.qtct import read_matugen_palette

    path = tmp_path / "matugen.colors"
    path.write_text(make_kde_color_scheme(), encoding="utf-8")
    scheme = read_matugen_palette(path)
    assert scheme.source == path.resolve()
    assert scheme.color("Button") == "#FF2A2D36"


def test_qtengine_config_path_is_discovered(tmp_path: Path) -> None:
    import json

    from phantom_control.theme.qtct import discover_matugen_palette

    color_path = tmp_path / "color-schemes" / "Matugen.colors"
    color_path.parent.mkdir(parents=True)
    color_path.write_text(make_kde_color_scheme(), encoding="utf-8")
    config_path = tmp_path / "qtengine" / "config.json"
    config_path.parent.mkdir()
    config_path.write_text(
        json.dumps({"theme": {"colorScheme": str(color_path), "iconTheme": "breeze"}}),
        encoding="utf-8",
    )

    discovered = discover_matugen_palette(
        config_home=tmp_path,
        environ={"QT_QPA_PLATFORMTHEME": "qtengine"},
    )
    assert discovered == color_path.resolve()


def test_qtengine_config_environment_override_is_used(tmp_path: Path) -> None:
    import json

    from phantom_control.theme.qtct import discover_matugen_palette

    color_path = tmp_path / "matugen.colors"
    color_path.write_text(make_kde_color_scheme(), encoding="utf-8")
    config_path = tmp_path / "custom-qtengine.json"
    config_path.write_text(json.dumps({"theme": {"colorScheme": str(color_path)}}), encoding="utf-8")

    discovered = discover_matugen_palette(
        config_home=tmp_path / "other-config",
        environ={
            "QT_QPA_PLATFORMTHEME": "qtengine",
            "QTENGINE_CONFIG": str(config_path),
        },
    )
    assert discovered == color_path.resolve()


def test_invalid_kde_rgb_component_is_rejected() -> None:
    from phantom_control.theme.qtct import parse_kde_color_scheme

    text = make_kde_color_scheme().replace("BackgroundNormal=24, 26, 32", "BackgroundNormal=300, 26, 32")
    with pytest.raises(QtPaletteFileError, match="от 0 до 255"):
        parse_kde_color_scheme(text)
