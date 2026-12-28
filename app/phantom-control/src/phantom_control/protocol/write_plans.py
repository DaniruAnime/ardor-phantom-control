"""Offline encoders and RMW plans for the confirmed non-Main-RGB settings."""

from __future__ import annotations

from collections.abc import Mapping, Sequence

from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
from phantom_control.protocol.device_settings import PollingRate
from phantom_control.protocol.dpi_draft import DpiSettingsDraft
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft
from phantom_control.protocol.eeprom import (
    EepromWriteRequest,
    build_eeprom_write_plan,
)
from phantom_control.protocol.eeprom_transaction import (
    EepromReadModifyWritePlan,
    EepromSnapshotRegion,
    build_rmw_plan,
)
from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.profiles import (
    DpiColorTable,
    DpiStageCount,
    EEPROM_REGIONS,
    LogoRgbProfile,
    MAIN_RGB_BRIGHTNESS_CODES_STANDARD,
    calculate_eeprom_checksum,
)
from phantom_control.protocol.sensor_draft import SensorSettingsDraft


def _snapshots(
    raw: Mapping[str, bytes],
    keys: Sequence[str],
) -> tuple[EepromSnapshotRegion, ...]:
    result: list[EepromSnapshotRegion] = []
    for key in keys:
        region = EEPROM_REGIONS[key]
        value = raw.get(key)
        if value is None:
            raise ValueError(f"live snapshot does not contain {key!r}")
        if len(value) != region.length:
            raise ValueError(f"{key} snapshot must contain {region.length} bytes")
        result.append(EepromSnapshotRegion(region.address, value))
    return tuple(result)


def _changed_requests(address: int, old: bytes, new: bytes) -> tuple[EepromWriteRequest, ...]:
    """Encode only changed contiguous runs, capped at the protocol's 10 bytes."""
    if len(old) != len(new):
        raise ValueError("RMW byte blocks must have equal lengths")
    requests: list[EepromWriteRequest] = []
    start: int | None = None
    for index, (before, after) in enumerate(zip(old, new, strict=True)):
        if before != after and start is None:
            start = index
        if start is not None and (before == after or index == len(old) - 1):
            end = index if before == after else index + 1
            requests.extend(build_eeprom_write_plan(address + start, new[start:end]))
            start = None
    return tuple(requests)


def _plan(
    *,
    raw: Mapping[str, bytes],
    expected: Mapping[str, bytes],
    keys: Sequence[str],
    label: str,
) -> EepromReadModifyWritePlan:
    current_regions = _snapshots(raw, keys)
    expected_regions = _snapshots(expected, keys)
    requests: list[EepromWriteRequest] = []
    for key in keys:
        region = EEPROM_REGIONS[key]
        requests.extend(
            _changed_requests(region.address, raw[key], expected[key])
        )
    return build_rmw_plan(
        current_regions=current_regions,
        expected_regions=expected_regions,
        write_requests=requests,
        region_keys=keys,
        label=label,
    )


def encode_complemented_byte(value: int) -> bytes:
    if isinstance(value, bool) or not isinstance(value, int) or not 0 <= value <= 0xFF:
        raise ValueError("EEPROM byte value must be in range 0..255")
    return bytes((value, calculate_eeprom_checksum(bytes((value,)))))


def encode_dpi_stage(x_cpi: int, y_cpi: int) -> bytes:
    """Encode one PAW3395 stage using the confirmed 4-byte record layout.

    The recovered UI range is representable with the base (non-doubled)
    conversion: raw=(CPI/50)-1.  The high raw nibbles occupy packed bits 2:3
    and 6:7; mode bits are zero, which is the encoding used by the standard
    Cfg.ini stages.
    """
    for value, name in ((x_cpi, "x_cpi"), (y_cpi, "y_cpi")):
        if isinstance(value, bool) or not isinstance(value, int) or value < 50 or value > 26000 or value % 50:
            raise ValueError(f"{name} must be a multiple of 50 in range 50..26000")
    x_raw = x_cpi // 50 - 1
    y_raw = y_cpi // 50 - 1
    if x_raw > 0x0FFF or y_raw > 0x0FFF:
        raise ValueError("DPI raw value does not fit the confirmed 12-bit record")
    packed = ((x_raw >> 8) & 0x0F) << 2
    packed |= ((y_raw >> 8) & 0x0F) << 6
    first = bytes((x_raw & 0xFF, y_raw & 0xFF, packed))
    return first + bytes((calculate_eeprom_checksum(first),))


def encode_dpi_color(color_hex: str) -> bytes:
    if not isinstance(color_hex, str) or len(color_hex) != 7 or not color_hex.startswith("#"):
        raise ValueError("DPI colour must use #RRGGBB format")
    try:
        rgb = bytes.fromhex(color_hex[1:])
    except ValueError as exc:
        raise ValueError("DPI colour must use #RRGGBB format") from exc
    return rgb + bytes((calculate_eeprom_checksum(rgb),))


def build_dpi_write_plan(
    draft: DpiSettingsDraft,
    *,
    snapshot: Mapping[str, bytes],
) -> EepromReadModifyWritePlan:
    if not isinstance(draft, DpiSettingsDraft):
        raise TypeError("draft must be a DpiSettingsDraft")
    keys = ("dpi_stage_count", "dpi_selection", "dpi_settings", "dpi_colors")
    raw = {key: bytes(snapshot[key]) for key in keys}
    expected = dict(raw)
    count = len(draft.stages)
    expected["dpi_stage_count"] = encode_complemented_byte(count)

    stages = bytearray(raw["dpi_settings"])
    colors = bytearray(raw["dpi_colors"])
    for index, stage in enumerate(draft.stages):
        stages[index * 4:index * 4 + 4] = encode_dpi_stage(stage.x_cpi, stage.y_cpi)
        colors[index * 4:index * 4 + 4] = encode_dpi_color(stage.normalized_color)
    # Records beyond the selected count remain byte-for-byte untouched.
    expected["dpi_settings"] = bytes(stages)
    expected["dpi_colors"] = bytes(colors)
    if draft.active_stage_index is not None:
        expected["dpi_selection"] = encode_complemented_byte(draft.active_stage_index)
    return _plan(raw=raw, expected=expected, keys=keys, label="DPI")


def build_matugen_dpi_color_write_plan(
    color_hex: str,
    *,
    snapshot: Mapping[str, bytes],
) -> EepromReadModifyWritePlan:
    """Set every configured DPI stage indicator to one Matugen color."""
    if not isinstance(color_hex, str):
        raise TypeError("Matugen DPI color must be a string")
    encoded_color = encode_dpi_color(color_hex.upper())

    raw_count = bytes(snapshot["dpi_stage_count"])
    count_profile = DpiStageCount.from_bytes(raw_count)
    if not 1 <= count_profile.count <= 8:
        raise ValueError(
            f"Cannot synchronize DPI indicators: EEPROM reports "
            f"{count_profile.count} configured stages"
        )

    raw_colors = bytes(snapshot["dpi_colors"])
    color_table = DpiColorTable.from_bytes(raw_colors)
    for index, record in enumerate(color_table.colors[:count_profile.count]):
        if not record.checksum_valid:
            raise ValueError(
                f"DPI indicator color record {index + 1} has an invalid checksum; "
                "no write plan was created"
            )

    expected_colors = bytearray(raw_colors)
    for index in range(count_profile.count):
        start = index * 4
        expected_colors[start:start + 4] = encoded_color

    raw = {"dpi_stage_count": raw_count, "dpi_colors": raw_colors}
    expected = {"dpi_stage_count": raw_count, "dpi_colors": bytes(expected_colors)}
    return _plan(
        raw=raw,
        expected=expected,
        keys=("dpi_stage_count", "dpi_colors"),
        label="Matugen DPI indicator colors",
    )


def build_dpi_effect_write_plan(
    draft: DpiEffectSettingsDraft,
    *,
    snapshot: Mapping[str, bytes],
) -> EepromReadModifyWritePlan:
    """Build a DPI Effect RMW plan using the OEM-encoded field bytes."""
    if not isinstance(draft, DpiEffectSettingsDraft):
        raise TypeError("draft must be a DpiEffectSettingsDraft")
    raw = bytes(snapshot["dpi_effect_profile"])
    if len(raw) != 6:
        raise ValueError("dpi_effect_profile snapshot must contain 6 bytes")
    if draft.value_0 is None:
        raise ValueError("value_0 must be selected for a DPI Effect write")

    expected = bytearray(raw)
    expected[0] = draft.value_0
    expected[1] = (0x55 - draft.value_0) & 0xFF
    if draft.value_0 != 0:
        if draft.value_1 is None or draft.value_2 is None:
            raise ValueError("non-zero value_0 requires all three raw values")
        expected[2] = draft.value_1
        expected[3] = (0x55 - draft.value_1) & 0xFF
        expected[4] = draft.value_2
        expected[5] = (0x55 - draft.value_2) & 0xFF

    return _plan(
        raw={"dpi_effect_profile": raw},
        expected={"dpi_effect_profile": bytes(expected)},
        keys=("dpi_effect_profile",),
        label="DPI Effect",
    )


_SENSOR_FIELDS: tuple[tuple[str, str], ...] = (
    ("polling_rate", "polling_rate_hz"),
    ("lod", "lod_eeprom_state"),
    ("fix_line", "angle_snap_enabled"),
    ("ripple", "ripple_control_enabled"),
    ("motion_sync", "motion_sync_enabled"),
    ("debounce", "debounce_ms"),
    ("sleep_time", "sleep_seconds"),
    ("light_off_on_move", "light_off_on_move"),
)


def build_sensor_write_plan(
    draft: SensorSettingsDraft,
    *,
    snapshot: Mapping[str, bytes],
) -> EepromReadModifyWritePlan:
    if not isinstance(draft, SensorSettingsDraft):
        raise TypeError("draft must be a SensorSettingsDraft")
    keys = tuple(key for key, _ in _SENSOR_FIELDS)
    raw = {key: bytes(snapshot[key]) for key in keys}
    expected = dict(raw)
    for region_key, field in _SENSOR_FIELDS:
        value = getattr(draft, field)
        if value is None:
            continue
        if region_key == "polling_rate":
            value = PollingRate.from_driver_code(
                {125: 0x0125, 250: 0x0250, 500: 0x0500, 1000: 0x1000}[value]
            ).eeprom_selector
        elif region_key == "sleep_time":
            value //= 10
        elif isinstance(value, bool):
            value = int(value)
        expected[region_key] = encode_complemented_byte(value)
    return _plan(raw=raw, expected=expected, keys=keys, label="Sensor settings")


def build_logo_rgb_write_plan(
    draft: LightingSettingsDraft,
    *,
    snapshot: Mapping[str, bytes],
) -> EepromReadModifyWritePlan:
    if not isinstance(draft, LightingSettingsDraft):
        raise TypeError("draft must be a LightingSettingsDraft")
    raw = bytes(snapshot["logo_rgb"])
    region = EEPROM_REGIONS["logo_rgb"]
    if len(raw) != region.length:
        raise ValueError("logo_rgb snapshot has an invalid length")
    current = LogoRgbProfile.from_bytes(raw)
    mode = draft.logo_mode_code if draft.logo_mode_code is not None else current.mode_code
    if not 0 <= mode <= 5:
        raise ValueError("Logo RGB mode must be in range 0..5")
    if mode == 0:
        # The Windows OFF path intentionally ignores RGB/speed controls and
        # writes only the two-byte mode overlay.  GUI drafts may still carry
        # the last displayed colour, so do not let disabled controls leak into
        # the EEPROM operation.
        expected = bytearray(raw)
        expected[4:6] = b"\x00\x55"
        # The Windows OFF path writes exactly the two-byte overlay.
        return _plan(
            raw={"logo_rgb": raw},
            expected={"logo_rgb": bytes(expected)},
            keys=("logo_rgb",),
            label="Logo RGB OFF",
        )

    expected = bytearray(raw)
    if draft.logo_color_hex is not None:
        try:
            rgb = bytes.fromhex(draft.logo_color_hex[1:])
        except ValueError as exc:
            raise ValueError("Logo RGB colour must use #RRGGBB format") from exc
        if len(rgb) != 3:
            raise ValueError("Logo RGB colour must use #RRGGBB format")
        expected[:3] = rgb
    expected[3] = calculate_eeprom_checksum(bytes(expected[:3]))
    expected[4] = mode
    expected[5] = calculate_eeprom_checksum(bytes((mode,)))
    if draft.logo_light_index is not None:
        # EEPROM byte +6 is the light/brightness code: the original encoder
        # (0x00410197) stores the shared brightness table value at 0x5DB590.
        expected[6] = MAIN_RGB_BRIGHTNESS_CODES_STANDARD[draft.logo_light_index - 1]
        expected[7] = calculate_eeprom_checksum(bytes((expected[6],)))
    if draft.logo_speed_index is not None:
        # EEPROM byte +8 is the speed code, stored raw (1..5): the original
        # encoder copies profile field +0x7F4 straight into the block.
        if not 1 <= draft.logo_speed_index <= 5:
            raise ValueError("Logo RGB speed index must be between 1 and 5")
        expected[8] = draft.logo_speed_index
        expected[9] = calculate_eeprom_checksum(bytes((expected[8],)))
    expected_bytes = bytes(expected)
    if expected_bytes == raw:
        requests: tuple[EepromWriteRequest, ...] = ()
    else:
        # The recovered active-mode path submits the complete ten-byte Logo
        # record, unlike the OFF overlay path above.
        requests = (EepromWriteRequest(region.address, expected_bytes),)
    return build_rmw_plan(
        current_regions=(EepromSnapshotRegion(region.address, raw),),
        expected_regions=(EepromSnapshotRegion(region.address, expected_bytes),),
        write_requests=requests,
        region_keys=("logo_rgb",),
        label="Logo RGB",
    )


def build_button_write_plan(
    draft: ButtonSettingsDraft,
    *,
    snapshot: Mapping[str, bytes],
) -> EepromReadModifyWritePlan:
    if not isinstance(draft, ButtonSettingsDraft):
        raise TypeError("draft must be a ButtonSettingsDraft")
    raw = bytes(snapshot["key_matrix"])
    if len(raw) != 64:
        raise ValueError("key_matrix snapshot must contain 64 bytes")
    original = ButtonSettingsDraft.from_bytes(raw)
    # Merge the proposed codes into the exact live baseline.  This prevents a
    # locally-created draft with unknown slots from inventing data.
    merged = ButtonSettingsDraft(
        slots=tuple(
            draft.slots[index] if draft.slots[index].proposed_hardware_code is not None
            else original.slots[index]
            for index in range(16)
        ),
        source=draft.source,
    )
    new = merged.to_bytes()
    requests = tuple(
        EepromWriteRequest(0x0060 + index * 4, new[index * 4:index * 4 + 4])
        for index in range(16)
        if raw[index * 4:index * 4 + 4] != new[index * 4:index * 4 + 4]
    )
    return build_rmw_plan(
        current_regions=(EepromSnapshotRegion(0x0060, raw),),
        expected_regions=(EepromSnapshotRegion(0x0060, new),),
        write_requests=requests,
        region_keys=("key_matrix",),
        label="KeyMatrix",
    )


__all__ = [
    "build_button_write_plan",
    "build_dpi_write_plan",
    "build_dpi_effect_write_plan",
    "build_logo_rgb_write_plan",
    "build_sensor_write_plan",
    "encode_complemented_byte",
    "encode_dpi_color",
    "encode_dpi_stage",
]
