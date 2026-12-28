"""Validated, local-only DPI editor draft for ARDOR GAMING Phantom PRO.

This module stores proposed values, not live device state. It deliberately
contains no HID or EEPROM write logic. Factory values are copied from the
original driver's Cfg.ini and are labelled as a template in serialized data.
"""

from __future__ import annotations

import json
import re
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Any, Mapping

from phantom_control.driver_config import DriverDeviceConfig, parse_driver_ini_text

DPI_DRAFT_SCHEMA = "phantom-control-dpi-draft"
DPI_DRAFT_VERSION = 1
DPI_STAGE_LIMIT = 8
DPI_MIN_CPI = 50
DPI_MAX_CPI = 26000  # Original Cfg.ini [OPT].Sensor3395Max UI limit.
DPI_CPI_STEP = 50
_COLOR_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")

FACTORY_DPI_VALUES = (400, 800, 1600, 2400, 3200, 6400)
FACTORY_DPI_COLORS = (
    "#FF0000",
    "#0000FF",
    "#00FF00",
    "#FFFF00",
    "#00FFFF",
    "#FF00FF",
)


@dataclass(frozen=True, slots=True)
class DpiStageDraft:
    """One editable stage in the local DPI draft."""

    x_cpi: int
    y_cpi: int
    color_hex: str

    def __post_init__(self) -> None:
        for field_name, value in (("x_cpi", self.x_cpi), ("y_cpi", self.y_cpi)):
            if isinstance(value, bool) or not isinstance(value, int):
                raise TypeError(f"{field_name} must be an integer")
            if not DPI_MIN_CPI <= value <= DPI_MAX_CPI:
                raise ValueError(
                    f"{field_name} must be in range {DPI_MIN_CPI}..{DPI_MAX_CPI}"
                )
            if value % DPI_CPI_STEP:
                raise ValueError(f"{field_name} must use {DPI_CPI_STEP} CPI increments")
        if not isinstance(self.color_hex, str) or not _COLOR_RE.fullmatch(self.color_hex):
            raise ValueError("color_hex must use #RRGGBB format")

    @property
    def normalized_color(self) -> str:
        return self.color_hex.upper()


@dataclass(frozen=True, slots=True)
class DpiSettingsDraft:
    """Local DPI configuration proposal, never an assertion of live state."""

    stages: tuple[DpiStageDraft, ...]
    active_stage_index: int | None = None
    source: str = "manual-draft"

    def __post_init__(self) -> None:
        if not isinstance(self.stages, tuple):
            object.__setattr__(self, "stages", tuple(self.stages))
        if not 1 <= len(self.stages) <= DPI_STAGE_LIMIT:
            raise ValueError(f"DPI stage count must be between 1 and {DPI_STAGE_LIMIT}")
        if any(not isinstance(stage, DpiStageDraft) for stage in self.stages):
            raise TypeError("stages must contain DpiStageDraft values")
        if self.active_stage_index is not None:
            if (
                isinstance(self.active_stage_index, bool)
                or not isinstance(self.active_stage_index, int)
            ):
                raise TypeError("active_stage_index must be an integer or None")
            if not 0 <= self.active_stage_index < len(self.stages):
                raise ValueError("active_stage_index is outside the configured DPI stages")
        if not isinstance(self.source, str) or not self.source.strip():
            raise ValueError("source must be a non-empty string")

    @classmethod
    def factory_template(cls) -> "DpiSettingsDraft":
        """Return the six-stage factory template from the supplied Cfg.ini."""
        return cls(
            stages=tuple(
                DpiStageDraft(cpi, cpi, color)
                for cpi, color in zip(FACTORY_DPI_VALUES, FACTORY_DPI_COLORS, strict=True)
            ),
            active_stage_index=None,
            source="factory-cfg-template",
        )

    @classmethod
    def from_driver_device_config(
        cls,
        device: DriverDeviceConfig,
        *,
        source: str = "driver-config-import",
    ) -> "DpiSettingsDraft":
        """Build a draft from one [DEV_n] section.

        Cfg.ini has one DPI value per stage. This importer seeds both X and Y
        with that configured scalar, without claiming either axis was read
        from the mouse. Independent X/Y values remain editable in the draft.
        """
        stages = tuple(
            DpiStageDraft(cpi, cpi, color.hex_rgb)
            for cpi, color in zip(device.dpi_values, device.dpi_colors, strict=True)
        )
        return cls(stages=stages, active_stage_index=None, source=source)

    @classmethod
    def from_driver_ini_text(
        cls,
        text: str,
        *,
        sensor_id: int = 0x3395,
        cid: int = 0x2C,
        mid: int = 0x04,
    ) -> "DpiSettingsDraft":
        configuration = parse_driver_ini_text(text)
        device = configuration.find_device(sensor_id=sensor_id, cid=cid, mid=mid)
        return cls.from_driver_device_config(device)

    def to_dict(self) -> dict[str, Any]:
        return {
            "schema": DPI_DRAFT_SCHEMA,
            "version": DPI_DRAFT_VERSION,
            "device": {
                "model": "ARDOR GAMING Phantom PRO",
                "vid": "25A7",
                "pid": "FA7B",
                "sensor": "PAW3395",
            },
            "source": self.source,
            "state": "local-draft-not-read-from-device",
            "stage_count": len(self.stages),
            "active_stage_index": self.active_stage_index,
            "stages": [asdict(stage) for stage in self.stages],
        }

    def to_json(self, *, indent: int = 2) -> str:
        return json.dumps(self.to_dict(), ensure_ascii=False, indent=indent) + "\n"

    @classmethod
    def from_dict(cls, payload: Mapping[str, Any]) -> "DpiSettingsDraft":
        if not isinstance(payload, Mapping):
            raise TypeError("DPI draft must be a JSON object")
        if payload.get("schema") != DPI_DRAFT_SCHEMA:
            raise ValueError("unsupported DPI draft schema")
        if payload.get("version") != DPI_DRAFT_VERSION:
            raise ValueError("unsupported DPI draft version")
        stages_data = payload.get("stages")
        if not isinstance(stages_data, list):
            raise ValueError("DPI draft stages must be an array")
        stages: list[DpiStageDraft] = []
        for index, value in enumerate(stages_data):
            if not isinstance(value, Mapping):
                raise ValueError(f"DPI stage {index + 1} must be an object")
            if set(value) != {"x_cpi", "y_cpi", "color_hex"}:
                raise ValueError(f"DPI stage {index + 1} has missing or unknown fields")
            stages.append(DpiStageDraft(**dict(value)))
        return cls(
            stages=tuple(stages),
            active_stage_index=payload.get("active_stage_index"),
            source=str(payload.get("source", "json-import")),
        )

    @classmethod
    def from_json(cls, text: str) -> "DpiSettingsDraft":
        try:
            payload = json.loads(text)
        except json.JSONDecodeError as exc:
            raise ValueError(f"invalid DPI draft JSON: {exc.msg}") from exc
        return cls.from_dict(payload)

    def save_json(self, path: str | Path) -> Path:
        destination = Path(path).expanduser()
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(self.to_json(), encoding="utf-8")
        return destination.resolve()

    @classmethod
    def load_json(cls, path: str | Path) -> "DpiSettingsDraft":
        return cls.from_json(Path(path).expanduser().read_text(encoding="utf-8"))


__all__ = [
    "DPI_CPI_STEP",
    "DPI_DRAFT_SCHEMA",
    "DPI_DRAFT_VERSION",
    "DPI_MAX_CPI",
    "DPI_MIN_CPI",
    "DPI_STAGE_LIMIT",
    "FACTORY_DPI_COLORS",
    "FACTORY_DPI_VALUES",
    "DpiSettingsDraft",
    "DpiStageDraft",
]
