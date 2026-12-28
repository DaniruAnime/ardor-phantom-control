from __future__ import annotations

import sys


def main() -> int:
    try:
        from PySide6.QtWidgets import QApplication
    except ImportError:
        print(
            "PySide6 не установлен. Установи GUI-зависимости командой:\n"
            "  python -m pip install -e '.[gui]'",
            file=sys.stderr,
        )
        return 2

    from phantom_control.ui.main_window import MainWindow
    from phantom_control.ui.theme import MatugenPaletteWatcher, apply_color_scheme

    app = QApplication(sys.argv)
    app.setApplicationName("Phantom Control")
    app.setOrganizationName("Phantom Control")
    app.setApplicationDisplayName("Phantom Control")

    watcher = MatugenPaletteWatcher(app)
    if watcher.scheme is not None:
        apply_color_scheme(app, watcher.scheme)

    window = MainWindow(watcher)
    window.show()
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
