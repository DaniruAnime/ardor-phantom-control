"""Validated, local-only draft of user-editable sensor settings.

This model is deliberately separate from DeviceProfile: it contains proposed
values, not values read from the mouse. Serializing it never performs HID or
EEPROM I/O.
"""

from __future__ import annotations

import json
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Any, Mapping


SENSOR_DRAFT_SCHEMA = "phantom-control-sensor-draft"
SENSOR_DRAFT_VERSION = 1
SUPPORTED_POLLING_RATES = (125, 250, 500, 1000)


def _optional_bool(value: object, field: str) -> None:
    if value is not None and not isinstance(value, bool):
        raise TypeError(f"{field} must be bool or None")


def _optional_int(value: object, field: str, minimum: int, maximum: int) -> None:
    if value is None:
        return
    if isinstance(value, bool) or not isinstance(value, int):
        raise TypeError(f"{field} must be int or None")
    if not minimum <= value <= maximum:
        raise ValueError(f"{field} must be in range {minimum}..{maximum}")


@dataclass(frozen=True, slots=True)
class SensorSettingsDraft:
    """Local draft; ``None`` means unknown/not selected, never read from device."""

    polling_rate_hz: int | None = None
    lod_eeprom_state: int | None = None
    angle_snap_enabled: bool | None = None
    ripple_control_enabled: bool | None = None
    motion_sync_enabled: bool | None = None
    debounce_ms: int | None = None
    sleep_seconds: int | None = None
    light_off_on_move: bool | None = None

    def __post_init__(self) -> None:
        if self.polling_rate_hz is not None and self.polling_rate_hz not in SUPPORTED_POLLING_RATES:
            raise ValueError(
                "polling_rate_hz must be one of 125, 250, 500 or 1000"
            )
        _optional_int(self.lod_eeprom_state, "lod_eeprom_state", 1, 2)
        _optional_bool(self.angle_snap_enabled, "angle_snap_enabled")
        _optional_bool(self.ripple_control_enabled, "ripple_control_enabled")
        _optional_bool(self.motion_sync_enabled, "motion_sync_enabled")
        _optional_int(self.debounce_ms, "debounce_ms", 0, 255)
        _optional_int(self.sleep_seconds, "sleep_seconds", 0, 2550)
        if self.sleep_seconds is not None and self.sleep_seconds % 10:
            raise ValueError("sleep_seconds must use 10-second increments")
        _optional_bool(self.light_off_on_move, "light_off_on_move")

    def to_dict(self) -> dict[str, Any]:
        return {
            "schema": SENSOR_DRAFT_SCHEMA,
            "version": SENSOR_DRAFT_VERSION,
            "device": {"vid": "25A7", "pid": "FA7B", "model": "ARDOR GAMING Phantom PRO"},
            "settings": asdict(self),
            "source": "local-draft-not-read-from-device",
        }

    def to_json(self, *, indent: int = 2) -> str:
        return json.dumps(self.to_dict(), ensure_ascii=False, indent=indent) + "\n"

    @classmethod
    def from_dict(cls, payload: Mapping[str, Any]) -> "SensorSettingsDraft":
        if not isinstance(payload, Mapping):
            raise TypeError("sensor draft must be a JSON object")
        if payload.get("schema") != SENSOR_DRAFT_SCHEMA:
            raise ValueError("unsupported sensor draft schema")
        if payload.get("version") != SENSOR_DRAFT_VERSION:
            raise ValueError("unsupported sensor draft version")
        settings = payload.get("settings")
        if not isinstance(settings, Mapping):
            raise ValueError("sensor draft settings must be an object")
        allowed = set(cls.__dataclass_fields__)
        unknown = set(settings) - allowed
        if unknown:
            raise ValueError(f"unknown sensor settings: {', '.join(sorted(unknown))}")
        return cls(**dict(settings))

    @classmethod
    def from_json(cls, text: str) -> "SensorSettingsDraft":
        try:
            payload = json.loads(text)
        except json.JSONDecodeError as exc:
            raise ValueError(f"invalid sensor draft JSON: {exc.msg}") from exc
        return cls.from_dict(payload)

    def save_json(self, path: str | Path) -> Path:
        destination = Path(path).expanduser()
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(self.to_json(), encoding="utf-8")
        return destination.resolve()

    @classmethod
    def load_json(cls, path: str | Path) -> "SensorSettingsDraft":
        source = Path(path).expanduser()
        return cls.from_json(source.read_text(encoding="utf-8"))


__all__ = [
    "SENSOR_DRAFT_SCHEMA",
    "SENSOR_DRAFT_VERSION",
    "SUPPORTED_POLLING_RATES",
    "SensorSettingsDraft",
]
