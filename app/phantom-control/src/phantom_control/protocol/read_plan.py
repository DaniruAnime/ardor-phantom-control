"""Deterministic, offline read plan for documented Phantom PRO EEPROM regions.

This module only creates typed requests. It never opens hidraw, sends reports,
or performs EEPROM access.
"""

from __future__ import annotations

from dataclasses import dataclass

from phantom_control.protocol.eeprom import (
    EepromReadRequest,
    EepromWriteRequest,
    MAX_KNOWN_READ_CHUNK,
)
from phantom_control.protocol.profiles import EEPROM_REGIONS


# The overlay at 0x58 is already included in the 10-byte Logo RGB block at
# 0x54. Macro slots (0x0100+) are intentionally excluded from the basic device
# profile: they are a separate, much larger capture operation.
DEFAULT_PROFILE_REGION_KEYS: tuple[str, ...] = (
    "polling_rate",
    "dpi_stage_count",
    "dpi_selection",
    "lod",
    "dpi_settings",
    "dpi_colors",
    "dpi_effect_profile",
    "logo_rgb",
    "key_matrix",
    "main_rgb",
    "debounce",
    "motion_sync",
    "sleep_time",
    "fix_line",
    "ripple",
    "light_off_on_move",
)


@dataclass(frozen=True, slots=True)
class EepromReadPlan:
    """An offline plan of bounded EEPROM reads."""

    region_keys: tuple[str, ...]
    requests: tuple[EepromReadRequest, ...]
    max_chunk_size: int

    @property
    def total_bytes(self) -> int:
        return sum(request.length for request in self.requests)

    def describe(self) -> tuple[str, ...]:
        return tuple(
            f"0x{request.address:04X} +{request.length:02d}"
            for request in self.requests
        )


def build_eeprom_read_plan(
    region_keys: tuple[str, ...] | list[str] | None = None,
    *,
    max_chunk_size: int = MAX_KNOWN_READ_CHUNK,
) -> EepromReadPlan:
    """Build a sorted set of non-overlapping read requests.

    Adjacent/overlapping documented regions are merged into spans before
    splitting. This avoids rereading bytes and ensures the Logo RGB mode
    overlay is not requested twice. The function only constructs request
    objects; it does not transmit them.
    """
    if not 1 <= max_chunk_size <= MAX_KNOWN_READ_CHUNK:
        raise ValueError(
            f"max_chunk_size must be in range 1..{MAX_KNOWN_READ_CHUNK}"
        )

    keys = tuple(DEFAULT_PROFILE_REGION_KEYS if region_keys is None else region_keys)
    if not keys:
        raise ValueError("At least one EEPROM region must be selected")
    if len(set(keys)) != len(keys):
        raise ValueError("EEPROM region keys must be unique")

    intervals: list[tuple[int, int]] = []
    for key in keys:
        region = EEPROM_REGIONS.get(key)
        if region is None:
            raise ValueError(f"Unknown EEPROM region: {key!r}")
        intervals.append((region.address, region.end_address))

    intervals.sort()
    merged: list[list[int]] = []
    for start, end in intervals:
        if not merged or start > merged[-1][1]:
            merged.append([start, end])
        else:
            merged[-1][1] = max(merged[-1][1], end)

    requests: list[EepromReadRequest] = []
    for start, end in merged:
        address = start
        while address < end:
            length = min(max_chunk_size, end - address)
            requests.append(EepromReadRequest(address=address, length=length))
            address += length

    # Requests are sorted, non-overlapping, and cover exactly the union of
    # selected documented regions.
    return EepromReadPlan(
        region_keys=keys,
        requests=tuple(requests),
        max_chunk_size=max_chunk_size,
    )

def build_eeprom_range_readback_plan(
    address: int,
    length: int,
    *,
    plan: EepromReadPlan | None = None,
) -> tuple[EepromReadRequest, ...]:
    """Select canonical bounded reads that cover an EEPROM address range.

    This is useful when the verified range is larger than the bytes actually
    written. Main RGB writes seven bytes at 0x00A0, while a full profile
    read-back also checks the untouched reserved byte at 0x00A7.

    The helper only selects existing requests from an offline read plan; it
    never creates ad-hoc transport requests or performs I/O.
    """
    if isinstance(address, bool) or not isinstance(address, int):
        raise TypeError("address must be an integer")
    if not 0 <= address <= 0xFFFF:
        raise ValueError("address must be in range 0x0000..0xFFFF")
    if isinstance(length, bool) or not isinstance(length, int):
        raise TypeError("length must be an integer")
    if length <= 0 or address + length > 0x10000:
        raise ValueError("read-back range must be a non-empty EEPROM range")

    if plan is None:
        plan = build_eeprom_read_plan()
    if not isinstance(plan, EepromReadPlan):
        raise TypeError("plan must be an EepromReadPlan")

    range_end = address + length
    cursor = address
    selected: list[EepromReadRequest] = []

    for request in sorted(plan.requests, key=lambda item: item.address):
        read_end = request.address + request.length
        if read_end <= cursor:
            continue
        if request.address > cursor:
            break
        selected.append(request)
        cursor = max(cursor, read_end)
        if cursor >= range_end:
            return tuple(selected)

    raise ValueError(
        "canonical EEPROM read plan does not cover range "
        f"0x{address:04X}..0x{range_end - 1:04X}"
    )


def build_eeprom_readback_plan(
    write_request: EepromWriteRequest,
    *,
    plan: EepromReadPlan | None = None,
) -> tuple[EepromReadRequest, ...]:
    """Select canonical read requests that cover one offline write request.

    By default this filters the same bounded basic-profile read plan accepted
    by the live read-only transport. It never invents arbitrary read ranges or
    performs I/O. A write range may span more than one canonical read chunk.
    """
    if not isinstance(write_request, EepromWriteRequest):
        raise TypeError("write_request must be an EepromWriteRequest")
    try:
        return build_eeprom_range_readback_plan(
            write_request.address,
            write_request.length,
            plan=plan,
        )
    except ValueError as exc:
        message = str(exc)
        if "does not cover range" in message:
            raise ValueError(
                message.replace("does not cover range", "does not cover write range")
            ) from exc
        raise
