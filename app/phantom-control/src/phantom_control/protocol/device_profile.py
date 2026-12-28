"""Lossless, read-only Phantom PRO device profile snapshots.

The profile layer turns captured EEPROM response data into typed models while
preserving every captured byte. Invalid checksums or unsupported values are
reported as decode issues; the raw region remains available for diagnostics
and lossless JSON export.

No methods in this module communicate with a device or write EEPROM.
"""

from __future__ import annotations

import json
import os
import tempfile
from dataclasses import dataclass, fields, is_dataclass
from enum import Enum, IntEnum
from pathlib import Path
from types import MappingProxyType
from typing import Any, Mapping, Sequence

from phantom_control.protocol.device_settings import (
    DebounceSetting,
    FixLineSetting,
    LightOffOnMoveSetting,
    LodSetting,
    MotionSyncSetting,
    PollingRateSetting,
    RippleSetting,
    SleepTimeSetting,
)
from phantom_control.protocol.eeprom import EepromReadResponse
from phantom_control.protocol.profiles import (
    DpiColorTable,
    DpiEffectProfile,
    DpiHardwareProfile,
    DpiSelection,
    DpiStageCount,
    EEPROM_REGIONS,
    KeyMatrixProfile,
    LogoRgbProfile,
    MainRgbProfile,
)
from phantom_control.protocol.reports import calculate_checksum


PROFILE_FORMAT = "phantom-control-device-profile"
PROFILE_SCHEMA_VERSION = 1


@dataclass(frozen=True, slots=True)
class ProfileIdentity:
    """Identity metadata associated with a captured device profile."""

    vendor_id: int = 0x25A7
    product_id: int = 0xFA7B
    sensor_id: int | None = 0x3395
    cid: int | None = 0x2C
    mid: int | None = 0x04
    model: str = "ARDOR GAMING Phantom PRO"

    def __post_init__(self) -> None:
        _require_uint(self.vendor_id, 0xFFFF, "vendor_id")
        _require_uint(self.product_id, 0xFFFF, "product_id")
        if self.sensor_id is not None:
            _require_uint(self.sensor_id, 0xFFFF, "sensor_id")
        if self.cid is not None:
            _require_uint(self.cid, 0xFF, "cid")
        if self.mid is not None:
            _require_uint(self.mid, 0xFF, "mid")
        if not isinstance(self.model, str) or not self.model.strip():
            raise ValueError("model must be a non-empty string")


def _require_uint(value: int, maximum: int, name: str) -> None:
    if isinstance(value, bool) or not isinstance(value, int) or not 0 <= value <= maximum:
        raise ValueError(f"{name} must be an integer in range 0..{maximum}")


def _jsonable(value: Any) -> Any:
    """Convert typed model objects into JSON-compatible values."""
    if isinstance(value, IntEnum):
        return {"name": value.name, "value": int(value)}
    if isinstance(value, Enum):
        return value.name
    if isinstance(value, bytes):
        return value.hex().upper()
    if is_dataclass(value):
        return {field.name: _jsonable(getattr(value, field.name)) for field in fields(value)}
    if isinstance(value, Mapping):
        return {str(key): _jsonable(item) for key, item in value.items()}
    if isinstance(value, (tuple, list)):
        return [_jsonable(item) for item in value]
    if isinstance(value, (str, int, float, bool)) or value is None:
        return value
    return repr(value)


@dataclass(frozen=True, slots=True)
class DeviceProfile:
    """A sparse, lossless capture of known EEPROM profile regions."""

    identity: ProfileIdentity
    raw_regions: Mapping[str, bytes]
    source: str = "eeprom-capture"

    def __post_init__(self) -> None:
        if not isinstance(self.identity, ProfileIdentity):
            raise TypeError("identity must be a ProfileIdentity")
        if not isinstance(self.source, str) or not self.source.strip():
            raise ValueError("source must be a non-empty string")

        copied: dict[str, bytes] = {}
        for key, raw in self.raw_regions.items():
            region = EEPROM_REGIONS.get(key)
            if region is None:
                raise ValueError(f"Unknown EEPROM region key: {key!r}")
            if key == "logo_rgb_mode_overlay":
                raise ValueError(
                    "logo_rgb_mode_overlay overlaps the Logo RGB block; capture logo_rgb instead"
                )
            data = bytes(raw)
            if len(data) != region.length:
                raise ValueError(
                    f"{key} requires {region.length} bytes, received {len(data)}"
                )
            copied[key] = data
        if not copied:
            raise ValueError("A device profile must contain at least one EEPROM region")
        object.__setattr__(self, "raw_regions", MappingProxyType(copied))

    @classmethod
    def from_region_bytes(
        cls,
        regions: Mapping[str, bytes],
        *,
        identity: ProfileIdentity | None = None,
        source: str = "offline-region-data",
    ) -> "DeviceProfile":
        """Create a profile from already captured region byte strings."""
        return cls(
            identity=identity or ProfileIdentity(),
            raw_regions=regions,
            source=source,
        )

    @classmethod
    def from_eeprom_responses(
        cls,
        responses: Sequence[EepromReadResponse],
        *,
        identity: ProfileIdentity | None = None,
        region_keys: Sequence[str] | None = None,
        require_all: bool = True,
    ) -> "DeviceProfile":
        """Reassemble captured EEPROM chunks into documented regions.

        This consumes response objects that have already been captured and
        parsed. It does not issue read requests. Chunks must be valid command
        0x08 responses, have a valid outer checksum, and must not overlap.
        """
        if not responses:
            raise ValueError("No EEPROM responses supplied")

        memory: dict[int, int] = {}
        for response in responses:
            _validate_eeprom_response(response)
            for offset, byte in enumerate(response.data):
                address = response.address + offset
                if address in memory:
                    raise ValueError(f"Overlapping EEPROM response at 0x{address:04X}")
                memory[address] = byte

        requested_keys = tuple(EEPROM_REGIONS) if region_keys is None else tuple(region_keys)
        if len(set(requested_keys)) != len(requested_keys):
            raise ValueError("EEPROM region keys must be unique")
        selected_keys = tuple(
            key for key in requested_keys
            if key != "logo_rgb_mode_overlay"
        )
        captured: dict[str, bytes] = {}
        missing: list[str] = []
        for key in selected_keys:
            region = EEPROM_REGIONS.get(key)
            if region is None:
                raise ValueError(f"Unknown EEPROM region key: {key!r}")
            addresses = range(region.address, region.end_address)
            if all(address in memory for address in addresses):
                captured[key] = bytes(memory[address] for address in addresses)
            else:
                missing.append(key)

        if require_all and missing:
            raise ValueError(
                "EEPROM capture is incomplete; missing regions: " + ", ".join(missing)
            )
        if not captured:
            raise ValueError("EEPROM responses do not cover any selected profile region")

        return cls(
            identity=identity or ProfileIdentity(),
            raw_regions=captured,
            source="captured-eeprom-responses",
        )

    @property
    def available_regions(self) -> tuple[str, ...]:
        return tuple(self.raw_regions.keys())

    @property
    def missing_regions(self) -> tuple[str, ...]:
        return tuple(key for key in EEPROM_REGIONS if key != "logo_rgb_mode_overlay" and key not in self.raw_regions)

    def decode(self) -> tuple[dict[str, Any], dict[str, str]]:
        """Decode every available known block without losing invalid raw data.

        The return value is ``(decoded_models, errors)``. A bad block is left
        in ``raw_regions`` and its error is returned separately.
        """
        decoded: dict[str, Any] = {}
        errors: dict[str, str] = {}

        def parse(key: str, parser):
            data = self.raw_regions.get(key)
            if data is None:
                return None
            try:
                value = parser(data)
            except (ValueError, NotImplementedError, TypeError) as exc:
                errors[key] = str(exc)
                return None
            decoded[key] = value
            return value

        parse("polling_rate", PollingRateSetting.from_bytes)
        stage_count = parse("dpi_stage_count", DpiStageCount.from_bytes)
        parse(
            "dpi_selection",
            lambda data: DpiSelection.from_bytes(
                data,
                stage_count=stage_count.count if stage_count is not None else None,
            ),
        )
        if "dpi_settings" in self.raw_regions:
            if stage_count is None:
                errors["dpi_settings"] = "Cannot decode DPI stages without a valid DPI stage count"
            else:
                parse(
                    "dpi_settings",
                    lambda data: DpiHardwareProfile.from_bytes(
                        data,
                        stage_count=stage_count.count,
                    ),
                )
        parse("dpi_colors", DpiColorTable.from_bytes)
        parse("dpi_effect_profile", DpiEffectProfile.from_bytes)
        parse("logo_rgb", LogoRgbProfile.from_bytes)
        if "logo_rgb" in decoded:
            decoded["logo_rgb_mode_overlay"] = decoded["logo_rgb"].mode_state
        parse("key_matrix", KeyMatrixProfile.from_bytes)
        parse("main_rgb", MainRgbProfile.from_bytes)
        parse("lod", LodSetting.from_bytes)
        parse("debounce", DebounceSetting.from_bytes)
        parse("motion_sync", MotionSyncSetting.from_bytes)
        parse("sleep_time", SleepTimeSetting.from_bytes)
        parse("fix_line", FixLineSetting.from_bytes)
        parse("ripple", RippleSetting.from_bytes)
        parse("light_off_on_move", LightOffOnMoveSetting.from_bytes)

        return decoded, errors

    def to_dict(self, *, include_decoded: bool = True) -> dict[str, Any]:
        """Return a versioned, lossless JSON-compatible representation."""
        regions: dict[str, dict[str, Any]] = {}
        for key, data in self.raw_regions.items():
            region = EEPROM_REGIONS[key]
            regions[key] = {
                "address": f"0x{region.address:04X}",
                "length": len(data),
                "data_hex": data.hex().upper(),
            }

        document: dict[str, Any] = {
            "format": PROFILE_FORMAT,
            "schema_version": PROFILE_SCHEMA_VERSION,
            "source": self.source,
            "device": {
                "model": self.identity.model,
                "vid": f"0x{self.identity.vendor_id:04X}",
                "pid": f"0x{self.identity.product_id:04X}",
                "sensor_id": None if self.identity.sensor_id is None else f"0x{self.identity.sensor_id:04X}",
                "cid": None if self.identity.cid is None else f"0x{self.identity.cid:02X}",
                "mid": None if self.identity.mid is None else f"0x{self.identity.mid:02X}",
            },
            "regions": regions,
        }
        if include_decoded:
            decoded, errors = self.decode()
            document["decoded"] = {key: _jsonable(value) for key, value in decoded.items()}
            document["decode_errors"] = errors
        return document

    def to_json(self, *, indent: int = 2, include_decoded: bool = True) -> str:
        return json.dumps(
            self.to_dict(include_decoded=include_decoded),
            ensure_ascii=False,
            indent=indent,
            sort_keys=True,
        ) + "\n"

    @classmethod
    def from_dict(cls, document: Mapping[str, Any]) -> "DeviceProfile":
        if document.get("format") != PROFILE_FORMAT:
            raise ValueError("Unrecognized device profile format")
        version = document.get("schema_version")
        if version != PROFILE_SCHEMA_VERSION:
            raise ValueError(f"Unsupported profile schema version: {version!r}")
        device = document.get("device")
        regions_doc = document.get("regions")
        if not isinstance(device, Mapping) or not isinstance(regions_doc, Mapping):
            raise ValueError("Profile must contain device and regions objects")

        identity = ProfileIdentity(
            vendor_id=_parse_int(device.get("vid"), "device.vid"),
            product_id=_parse_int(device.get("pid"), "device.pid"),
            sensor_id=_parse_optional_int(device.get("sensor_id"), "device.sensor_id"),
            cid=_parse_optional_int(device.get("cid"), "device.cid"),
            mid=_parse_optional_int(device.get("mid"), "device.mid"),
            model=str(device.get("model", "ARDOR GAMING Phantom PRO")),
        )
        regions: dict[str, bytes] = {}
        for key, entry in regions_doc.items():
            if not isinstance(key, str) or not isinstance(entry, Mapping):
                raise ValueError("Each EEPROM region must be an object with a string key")
            region = EEPROM_REGIONS.get(key)
            if region is None:
                raise ValueError(f"Unknown EEPROM region in profile: {key!r}")
            address = _parse_int(entry.get("address"), f"regions.{key}.address")
            length = _parse_int(entry.get("length"), f"regions.{key}.length")
            data_hex = entry.get("data_hex")
            if not isinstance(data_hex, str):
                raise ValueError(f"regions.{key}.data_hex must be a string")
            try:
                data = bytes.fromhex(data_hex)
            except ValueError as exc:
                raise ValueError(f"regions.{key}.data_hex is not valid hexadecimal") from exc
            if address != region.address:
                raise ValueError(
                    f"regions.{key}.address must be 0x{region.address:04X}, got 0x{address:04X}"
                )
            if length != region.length or len(data) != region.length:
                raise ValueError(
                    f"regions.{key} must contain exactly {region.length} bytes"
                )
            regions[key] = data

        return cls(
            identity=identity,
            raw_regions=regions,
            source=str(document.get("source", "imported-json-profile")),
        )

    @classmethod
    def from_json(cls, content: str) -> "DeviceProfile":
        try:
            document = json.loads(content)
        except json.JSONDecodeError as exc:
            raise ValueError(f"Invalid profile JSON: {exc.msg}") from exc
        if not isinstance(document, Mapping):
            raise ValueError("Profile JSON root must be an object")
        return cls.from_dict(document)

    def save_json(self, path: str | Path, *, include_decoded: bool = True) -> None:
        """Atomically save a profile. No device I/O is performed."""
        target = Path(path).expanduser()
        target.parent.mkdir(parents=True, exist_ok=True)
        payload = self.to_json(include_decoded=include_decoded)
        fd, temporary = tempfile.mkstemp(prefix=f".{target.name}.", suffix=".tmp", dir=target.parent)
        try:
            with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as stream:
                stream.write(payload)
                stream.flush()
                os.fsync(stream.fileno())
            os.replace(temporary, target)
        except Exception:
            try:
                os.unlink(temporary)
            except FileNotFoundError:
                pass
            raise

    @classmethod
    def load_json(cls, path: str | Path) -> "DeviceProfile":
        source = Path(path).expanduser()
        try:
            content = source.read_text(encoding="utf-8")
        except OSError as exc:
            raise ValueError(f"Cannot read profile file {source}: {exc}") from exc
        return cls.from_json(content)


def _parse_int(value: Any, name: str) -> int:
    if isinstance(value, bool):
        raise ValueError(f"{name} must be an integer or hexadecimal string")
    if isinstance(value, int):
        return value
    if isinstance(value, str):
        try:
            return int(value, 0)
        except ValueError as exc:
            raise ValueError(f"{name} is not a valid integer: {value!r}") from exc
    raise ValueError(f"{name} must be an integer or hexadecimal string")


def _parse_optional_int(value: Any, name: str) -> int | None:
    return None if value is None else _parse_int(value, name)


def _validate_eeprom_response(response: EepromReadResponse) -> None:
    vendor = response.vendor_response
    if vendor.report_id != 0x09:
        raise ValueError(f"Unexpected Input Report ID: 0x{vendor.report_id:02X}")
    if vendor.command_id != 0x08:
        raise ValueError(f"Unexpected EEPROM response command: 0x{vendor.command_id:02X}")
    if not response.succeeded:
        raise ValueError(f"EEPROM read failed with status 0x{response.status:02X}")
    if not 1 <= response.length <= 10:
        raise ValueError("EEPROM response length must be between 1 and 10")
    if len(response.data) != response.length:
        raise ValueError("EEPROM response data length does not match response header")
    if response.address + response.length > 0x10000:
        raise ValueError("EEPROM response exceeds the address space")
    expected_checksum = calculate_checksum(
        bytes((vendor.report_id, vendor.command_id)) + vendor.payload
    )
    if vendor.checksum != expected_checksum:
        raise ValueError(
            f"Invalid outer response checksum: received 0x{vendor.checksum:02X}, "
            f"expected 0x{expected_checksum:02X}"
        )
    if response.checksum != vendor.checksum:
        raise ValueError("EEPROM response checksum field does not match vendor response")
    if len(vendor.payload) != 14:
        raise ValueError("EEPROM response payload must contain exactly 14 bytes")
    if vendor.payload[0] != response.status:
        raise ValueError("EEPROM response status does not match its vendor payload")
    if int.from_bytes(vendor.payload[1:3], "big") != response.address:
        raise ValueError("EEPROM response address does not match its vendor payload")
    if vendor.payload[3] != response.length:
        raise ValueError("EEPROM response length does not match its vendor payload")
    data_end = 4 + response.length
    if vendor.payload[4:data_end] != response.data:
        raise ValueError("EEPROM response data does not match its vendor payload")
    if vendor.payload[data_end:] != response.padding:
        raise ValueError("EEPROM response padding does not match its vendor payload")
