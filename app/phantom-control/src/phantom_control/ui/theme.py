from __future__ import annotations

import os
from pathlib import Path

from PySide6.QtCore import QFileSystemWatcher, QObject, QTimer, Signal
from PySide6.QtGui import QColor, QPalette

from phantom_control.theme.qtct import (
    QT_PALETTE_ROLES,
    QtColorScheme,
    QtPaletteFileError,
    discover_matugen_palette,
    matugen_palette_candidates,
    read_matugen_palette,
)


_GROUPS = {
    "active": QPalette.ColorGroup.Active,
    "inactive": QPalette.ColorGroup.Inactive,
    "disabled": QPalette.ColorGroup.Disabled,
}


def apply_color_scheme(app, scheme: QtColorScheme) -> None:
    """Apply a parsed Matugen palette without relying on Qt enum sentinels.

    ``QPalette.ColorRole.NColorRoles`` is exposed as an enum value in recent
    PySide6 releases (including 6.12), and cannot reliably be converted with
    ``int()``. Iterate the serialized role names instead. Looking each role up
    by name also keeps this compatible with Qt versions predating ``Accent``.
    """
    palette = QPalette(app.palette())

    for group_name, group in _GROUPS.items():
        colors = getattr(scheme, group_name)
        for role_name, token in zip(QT_PALETTE_ROLES, colors):
            # Accent was added in Qt 6.6. On older Qt versions, leave the
            # existing palette value untouched instead of passing an unknown
            # numeric role to QPalette.setColor().
            role = getattr(QPalette.ColorRole, role_name, None)
            if role is None:
                continue
            color = QColor(token)
            if color.isValid():
                palette.setColor(group, role, color)

    app.setPalette(palette)


class MatugenPaletteWatcher(QObject):
    """Watch DMS-generated Qt color files and hot-reload the app palette."""

    palette_changed = Signal(object, str)
    status_changed = Signal(str)

    def __init__(self, parent: QObject | None = None) -> None:
        super().__init__(parent)
        self._selected_path: Path | None = None
        self._manual_path: Path | None = None
        self._scheme: QtColorScheme | None = None
        self._status = "Поиск палитры Matugen…"
        self._last_fingerprint: tuple[int, int] | None = None

        self._watcher = QFileSystemWatcher(self)
        self._watcher.fileChanged.connect(self._on_file_changed)
        self._watcher.directoryChanged.connect(self._on_directory_changed)

        self._debounce = QTimer(self)
        self._debounce.setSingleShot(True)
        self._debounce.setInterval(180)
        self._debounce.timeout.connect(self.reload)

        # QFileSystemWatcher may drop a file watch after an atomic replacement.
        # Polling the small candidate list also re-discovers newly created paths.
        self._poll = QTimer(self)
        self._poll.setInterval(2500)
        self._poll.timeout.connect(self._poll_for_replacement)
        self._poll.start()

        self._refresh_watches()
        self.reload()

    @property
    def scheme(self) -> QtColorScheme | None:
        return self._scheme

    @property
    def source_path(self) -> Path | None:
        return self._selected_path

    @property
    def status(self) -> str:
        return self._status

    def _set_status(self, message: str) -> None:
        self._status = message
        self.status_changed.emit(message)

    def _existing_watch_dirs(self) -> list[str]:
        candidates = matugen_palette_candidates()
        config_root = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")).expanduser()
        dirs = {config_root}
        for candidate in candidates:
            dirs.add(candidate.parent)
            current = candidate.parent
            while current != current.parent:
                if current.name in {"qt5ct", "qt6ct", "colors", "color-schemes"}:
                    dirs.add(current)
                if current == Path.home() / ".config":
                    break
                current = current.parent
        return [str(path) for path in dirs if path.is_dir()]

    def _refresh_watches(self) -> None:
        current_dirs = set(self._watcher.directories())
        desired_dirs = set(self._existing_watch_dirs())
        remove_dirs = list(current_dirs - desired_dirs)
        add_dirs = list(desired_dirs - current_dirs)
        if remove_dirs:
            self._watcher.removePaths(remove_dirs)
        if add_dirs:
            self._watcher.addPaths(add_dirs)

        current_files = set(self._watcher.files())
        desired_files = {str(self._selected_path)} if self._selected_path and self._selected_path.is_file() else set()
        if current_files - desired_files:
            self._watcher.removePaths(list(current_files - desired_files))
        if desired_files - current_files:
            self._watcher.addPaths(list(desired_files - current_files))

    def _on_file_changed(self, _path: str) -> None:
        self._refresh_watches()
        self._debounce.start()

    def _on_directory_changed(self, _path: str) -> None:
        self._refresh_watches()
        self._debounce.start()

    def _preferred_candidate(self) -> Path | None:
        if self._manual_path is not None and self._manual_path.is_file():
            return self._manual_path
        self._manual_path = None
        return discover_matugen_palette()

    def _poll_for_replacement(self) -> None:
        candidate = self._preferred_candidate()
        if candidate != self._selected_path:
            self._debounce.start()
        elif candidate is not None:
            try:
                stat = candidate.stat()
                fingerprint = (stat.st_mtime_ns, stat.st_size)
            except OSError:
                fingerprint = None
            if fingerprint != self._last_fingerprint:
                self._debounce.start()
        self._refresh_watches()

    def reload(self) -> None:
        candidate = self._preferred_candidate()
        if candidate is None:
            self._selected_path = None
            self._last_fingerprint = None
            self._refresh_watches()
            self._set_status(
                "Файл Matugen не найден: ожидается qt6ct/colors/matugen.conf или qt5ct/colors/matugen.conf"
            )
            return

        try:
            stat = candidate.stat()
            fingerprint = (stat.st_mtime_ns, stat.st_size)
            scheme = read_matugen_palette(candidate)
        except (OSError, QtPaletteFileError) as error:
            # Keep the last known-good palette if Matugen is midway through a rewrite.
            self._set_status(f"Не удалось перечитать палитру; оставлена предыдущая: {error}")
            self._debounce.start(350)
            return

        changed = fingerprint != self._last_fingerprint or candidate != self._selected_path
        self._selected_path = candidate
        self._last_fingerprint = fingerprint
        self._refresh_watches()

        if changed or self._scheme is None:
            self._scheme = scheme
            self.palette_changed.emit(scheme, str(candidate))

        self._set_status(f"Matugen: {candidate}")

    def choose_file(self, path: str | Path) -> None:
        """Use a manually selected qtct-compatible palette for this session."""
        # Keep this a runtime override rather than mutating DMS/qt6ct config files.
        self._manual_path = Path(path).expanduser().resolve()
        try:
            scheme = read_matugen_palette(self._manual_path)
            stat = self._manual_path.stat()
        except (OSError, QtPaletteFileError) as error:
            self._set_status(f"Ошибка палитры: {error}")
            return
        self._selected_path = self._manual_path
        self._last_fingerprint = (stat.st_mtime_ns, stat.st_size)
        self._scheme = scheme
        self._refresh_watches()
        self.palette_changed.emit(scheme, str(self._manual_path))
        self._set_status(f"Выбран файл палитры: {self._manual_path}")


__all__ = ["MatugenPaletteWatcher", "apply_color_scheme"]
