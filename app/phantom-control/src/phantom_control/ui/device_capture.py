from __future__ import annotations

from datetime import datetime
from pathlib import Path

from PySide6.QtCore import QThread, Signal

from phantom_control.device import find_phantom
from phantom_control.protocol.device_profile import DeviceProfile
from phantom_control.protocol.eeprom_reader import capture_device_profile
from phantom_control.transport.hidraw import HidrawTransport


class DeviceCaptureWorker(QThread):
    """Explicit background read-only EEPROM capture for the GUI."""

    progress = Signal(int, int, str)
    succeeded = Signal(object, str)
    failed = Signal(str)

    def __init__(
        self,
        *,
        response_timeout: float = 1.0,
        capture_root: str | Path | None = None,
        parent=None,
    ) -> None:
        super().__init__(parent)
        self.response_timeout = response_timeout
        self.capture_root = (
            Path(capture_root).expanduser()
            if capture_root is not None
            else Path.home() / ".local" / "share" / "phantom-control" / "captures"
        )

    def run(self) -> None:
        try:
            devices = [
                device for device in find_phantom()
                if device.interface_number == 1
            ]
            if not devices:
                raise RuntimeError("Интерфейс управления Phantom PRO (IF01) не найден")
            if len(devices) != 1:
                paths = ", ".join(str(device.path) for device in devices)
                raise RuntimeError(
                    "Найдено несколько интерфейсов IF01; автоматическое чтение отменено: "
                    + paths
                )
            device = devices[0]
            if not device.accessible:
                raise PermissionError(
                    f"Нет RW-доступа к {device.path}. Проверь udev-правило и группу uucp."
                )

            with HidrawTransport(device) as transport:
                result = capture_device_profile(
                    transport,
                    response_timeout=self.response_timeout,
                    progress_callback=lambda current, total, request: self.progress.emit(
                        current,
                        total,
                        f"Чтение 0x{request.address:04X} · {request.length} байт",
                    ),
                )

            timestamp = datetime.now().astimezone().strftime("%Y%m%d-%H%M%S")
            target = self.capture_root / f"phantom-capture-{timestamp}.phantom-device.json"
            try:
                result.profile.save_json(target)
                saved_path = str(target.resolve())
            except OSError:
                # A filesystem problem must not turn a successful hardware
                # read into a failed capture: keep the profile available in
                # memory so the user can still inspect/export it manually.
                saved_path = ""
            self.succeeded.emit(result.profile, saved_path)
        except Exception as exc:
            self.failed.emit(f"{type(exc).__name__}: {exc}")


__all__ = ["DeviceCaptureWorker"]
