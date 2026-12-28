from __future__ import annotations

import importlib.util
import sys
import types
from pathlib import Path

from phantom_control.theme.qtct import QT_PALETTE_ROLES, parse_qtct_palette


class _EnumValue:
    def __init__(self, value: int) -> None:
        self.value = value


class _FakeColor:
    def __init__(self, token: str) -> None:
        self.token = token

    def isValid(self) -> bool:
        return self.token.startswith("#")


class _FakePalette:
    class ColorGroup:
        Active = _EnumValue(0)
        Inactive = _EnumValue(1)
        Disabled = _EnumValue(2)

    class ColorRole:
        # Deliberately expose named roles but no NColorRoles sentinel, matching
        # the PySide enum behavior that caused the reported int() exception.
        pass

    def __init__(self, _source=None) -> None:
        self.colors: dict[tuple[object, object], _FakeColor] = {}

    def setColor(self, group, role, color) -> None:
        self.colors[(group, role)] = color


for _index, _name in enumerate(QT_PALETTE_ROLES):
    setattr(_FakePalette.ColorRole, _name, _EnumValue(_index))


class _FakeQObject:
    def __init__(self, *_args, **_kwargs) -> None:
        pass


class _FakeQFileSystemWatcher(_FakeQObject):
    pass


class _FakeQTimer(_FakeQObject):
    pass


def _fake_signal(*_types):
    return object()


def _scheme():
    color_rows = []
    for key, base in (("active_colors", 10), ("inactive_colors", 40), ("disabled_colors", 70)):
        colors = []
        for index in range(22):
            value = (base + index) & 0xFF
            colors.append(f"#FF{value:02X}{(value + 1) & 0xFF:02X}{(value + 2) & 0xFF:02X}")
        color_rows.append(f"{key}=" + ", ".join(colors))
    return parse_qtct_palette("[ColorScheme]\n" + "\n".join(color_rows))


def test_apply_palette_uses_named_enum_roles_without_ncolorroles(monkeypatch) -> None:
    qtcore = types.ModuleType("PySide6.QtCore")
    qtcore.QFileSystemWatcher = _FakeQFileSystemWatcher
    qtcore.QObject = _FakeQObject
    qtcore.QTimer = _FakeQTimer
    qtcore.Signal = _fake_signal

    qtgui = types.ModuleType("PySide6.QtGui")
    qtgui.QColor = _FakeColor
    qtgui.QPalette = _FakePalette

    pyside6 = types.ModuleType("PySide6")
    pyside6.__path__ = []  # mark as a package
    monkeypatch.setitem(sys.modules, "PySide6", pyside6)
    monkeypatch.setitem(sys.modules, "PySide6.QtCore", qtcore)
    monkeypatch.setitem(sys.modules, "PySide6.QtGui", qtgui)

    module_path = (
        Path(__file__).parents[1]
        / "src"
        / "phantom_control"
        / "ui"
        / "theme.py"
    )
    spec = importlib.util.spec_from_file_location("phantom_control_test_ui_theme", module_path)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)

    class _App:
        def __init__(self) -> None:
            self.current = _FakePalette()

        def palette(self):
            return self.current

        def setPalette(self, palette):
            self.current = palette

    app = _App()
    scheme = _scheme()
    module.apply_color_scheme(app, scheme)

    assert len(app.current.colors) == 3 * len(QT_PALETTE_ROLES)
    window_role = _FakePalette.ColorRole.Window
    assert app.current.colors[(_FakePalette.ColorGroup.Active, window_role)].token == scheme.color("Window")
