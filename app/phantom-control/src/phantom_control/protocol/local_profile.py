"""Versioned, portable local configuration profiles.

A LocalConfigurationProfile combines editor drafts from the DPI, DPI Effect,
lighting, button and sensor pages. It is intentionally distinct from DeviceProfile,
which represents data captured from EEPROM. Saving this object never performs
HID I/O and never applies values to the mouse.
"""

from __future__ import annotations

import json
import os
import tempfile
from dataclasses import dataclass, field
from pathlib import Path
from types import MappingProxyType
from typing import Any, Mapping

from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
from phantom_control.protocol.dpi_draft import DpiSettingsDraft
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft
from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.sensor_draft import SensorSettingsDraft


LOCAL_PROFILE_SCHEMA = "phantom-control-local-profile"
LOCAL_PROFILE_VERSION = 1
SUPPORTED_PROFILE_PRODUCT_IDS = frozenset({"FA7B", "FA7C"})
DEVICE_METADATA = MappingProxyType({
    "model": "ARDOR GAMING Phantom PRO",
    "vid": "25A7",
    "pid": "FA7B",
    "sensor": "PAW3395",
})
_MAX_PROFILE_BYTES = 2 * 1024 * 1024


def _validate_text(value: str, field: str, *, required: bool, maximum: int) -> None:
    if not isinstance(value, str):
        raise TypeError(f"{field} must be a string")
    if required and not value.strip():
        raise ValueError(f"{field} must not be empty")
    if len(value) > maximum:
        raise ValueError(f"{field} must contain at most {maximum} characters")


@dataclass(frozen=True, slots=True)
class LocalConfigurationProfile:
    """All editable settings for one Phantom PRO, without implying live state."""

    name: str
    dpi: DpiSettingsDraft
    lighting: LightingSettingsDraft
    buttons: ButtonSettingsDraft
    sensor: SensorSettingsDraft
    description: str = ""
    dpi_effect: DpiEffectSettingsDraft = field(
        default_factory=DpiEffectSettingsDraft.unknown
    )

    def __post_init__(self) -> None:
        _validate_text(self.name, "name", required=True, maximum=80)
        _validate_text(self.description, "description", required=False, maximum=512)
        for field, expected in (
            ("dpi", DpiSettingsDraft),
            ("lighting", LightingSettingsDraft),
            ("buttons", ButtonSettingsDraft),
            ("sensor", SensorSettingsDraft),
            ("dpi_effect", DpiEffectSettingsDraft),
        ):
            if not isinstance(getattr(self, field), expected):
                raise TypeError(f"{field} must be {expected.__name__}")
        normalized_name = self.name.strip()
        if normalized_name != self.name:
            object.__setattr__(self, "name", normalized_name)

    @classmethod
    def empty_template(cls, name: str = "Новый профиль", description: str = "") -> "LocalConfigurationProfile":
        """Create a local template; it contains no claimed live device values."""
        return cls(
            name=name,
            description=description,
            dpi=DpiSettingsDraft.factory_template(),
            lighting=LightingSettingsDraft.unknown(),
            buttons=ButtonSettingsDraft.unknown(),
            sensor=SensorSettingsDraft(),
            dpi_effect=DpiEffectSettingsDraft.unknown(),
        )

    def to_dict(self) -> dict[str, Any]:
        return {
            "schema": LOCAL_PROFILE_SCHEMA,
            "version": LOCAL_PROFILE_VERSION,
            "device": dict(DEVICE_METADATA),
            "state": "local-draft-not-applied",
            "profile": {
                "name": self.name,
                "description": self.description,
            },
            "sections": {
                "dpi": self.dpi.to_dict(),
                "lighting": self.lighting.to_dict(),
                "buttons": self.buttons.to_dict(),
                "sensor": self.sensor.to_dict(),
                "dpi_effect": self.dpi_effect.to_dict(),
            },
        }

    def to_json(self, *, indent: int = 2) -> str:
        return json.dumps(self.to_dict(), ensure_ascii=False, indent=indent) + "\n"

    @classmethod
    def from_dict(cls, payload: Mapping[str, Any]) -> "LocalConfigurationProfile":
        if not isinstance(payload, Mapping):
            raise TypeError("local profile must be a JSON object")
        expected_keys = {"schema", "version", "device", "state", "profile", "sections"}
        if set(payload) != expected_keys:
            raise ValueError("local profile has missing or unknown top-level fields")
        if payload.get("schema") != LOCAL_PROFILE_SCHEMA:
            raise ValueError("unsupported local profile schema")
        if payload.get("version") != LOCAL_PROFILE_VERSION:
            raise ValueError("unsupported local profile version")
        if payload.get("state") != "local-draft-not-applied":
            raise ValueError("profile state must be local-draft-not-applied")
        device = payload.get("device")
        if not isinstance(device, Mapping):
            raise ValueError("profile device identity does not match ARDOR Phantom PRO")
        normalized_device = dict(device)
        expected_device = dict(DEVICE_METADATA)
        product_id = normalized_device.pop("pid", None)
        expected_device.pop("pid")
        if (
            normalized_device != expected_device
            or product_id not in SUPPORTED_PROFILE_PRODUCT_IDS
        ):
            raise ValueError("profile device identity does not match ARDOR Phantom PRO")
        metadata = payload.get("profile")
        if not isinstance(metadata, Mapping) or set(metadata) != {"name", "description"}:
            raise ValueError("profile metadata is invalid")
        sections = payload.get("sections")
        if not isinstance(sections, Mapping):
            raise ValueError("profile sections must contain dpi, lighting, buttons and sensor")
        required_sections = {"dpi", "lighting", "buttons", "sensor"}
        if not required_sections.issubset(sections) or (
            set(sections) - required_sections - {"dpi_effect"}
        ):
            raise ValueError(
                "profile sections must contain dpi, lighting, buttons and sensor"
            )
        return cls(
            name=metadata["name"],
            description=metadata["description"],
            dpi=DpiSettingsDraft.from_dict(sections["dpi"]),
            lighting=LightingSettingsDraft.from_dict(sections["lighting"]),
            buttons=ButtonSettingsDraft.from_dict(sections["buttons"]),
            sensor=SensorSettingsDraft.from_dict(sections["sensor"]),
            dpi_effect=(
                DpiEffectSettingsDraft.from_dict(sections["dpi_effect"])
                if "dpi_effect" in sections
                else DpiEffectSettingsDraft.unknown()
            ),
        )

    @classmethod
    def from_json(cls, text: str) -> "LocalConfigurationProfile":
        if not isinstance(text, str):
            raise TypeError("profile JSON must be text")
        if len(text.encode("utf-8")) > _MAX_PROFILE_BYTES:
            raise ValueError("profile JSON exceeds the 2 MiB size limit")
        try:
            payload = json.loads(text)
        except json.JSONDecodeError as exc:
            raise ValueError(f"invalid local profile JSON: {exc.msg}") from exc
        return cls.from_dict(payload)

    def save_json(self, path: str | Path) -> Path:
        """Atomically save JSON so interrupted writes cannot leave a partial profile."""
        destination = Path(path).expanduser()
        destination.parent.mkdir(parents=True, exist_ok=True)
        temporary_path: Path | None = None
        try:
            descriptor, temp_name = tempfile.mkstemp(
                prefix=f".{destination.name}.", suffix=".tmp", dir=destination.parent
            )
            temporary_path = Path(temp_name)
            with os.fdopen(descriptor, "w", encoding="utf-8", newline="\n") as stream:
                stream.write(self.to_json())
                stream.flush()
                os.fsync(stream.fileno())
            os.replace(temporary_path, destination)
        except OSError:
            if temporary_path is not None:
                temporary_path.unlink(missing_ok=True)
            raise
        return destination.resolve()

    @classmethod
    def load_json(cls, path: str | Path) -> "LocalConfigurationProfile":
        source = Path(path).expanduser()
        size = source.stat().st_size
        if size > _MAX_PROFILE_BYTES:
            raise ValueError("profile file exceeds the 2 MiB size limit")
        return cls.from_json(source.read_text(encoding="utf-8"))


__all__ = [
    "DEVICE_METADATA",
    "LOCAL_PROFILE_SCHEMA",
    "LOCAL_PROFILE_VERSION",
    "SUPPORTED_PROFILE_PRODUCT_IDS",
    "LocalConfigurationProfile",
]
