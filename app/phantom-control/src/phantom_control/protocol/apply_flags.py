"""Static map of original-driver apply flags to EEPROM regions.

This is reverse-engineering metadata only. It does not construct EEPROM
payloads, build HID reports, open a device, or execute any apply operation.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import Enum, IntFlag


class ApplyFlagGroup(Enum):
    """The two independent flag words observed in the driver's apply routine."""

    PROFILE_OPTIONS = "profile_options"  # low byte from [esp + 0x240]
    DEVICE_SETTINGS = "device_settings"  # DWORD at [esp + 0x23C]


class ProfileOptionApplyFlag(IntFlag):
    LOGO_RGB = 0x0001
    DPI_EFFECT = 0x0004


class DeviceSettingApplyFlag(IntFlag):
    DPI_STAGES = 0x00000004
    ACTIVE_DPI = 0x00000010
    POLLING_RATE = 0x00000020
    DPI_COLORS = 0x00000040
    DPI_STAGE_COUNT = 0x00000080
    LOD = 0x00000200
    ANGLE_SNAPPING = 0x00000400
    RIPPLE_CONTROL = 0x00000800
    DEBOUNCE = 0x00001000
    SLEEP_TIMEOUT = 0x00004000
    LIGHT_OFF_ON_MOVE = 0x00010000
    MOTION_SYNC = 0x00002000
    # Deprecated compatibility alias; use MOTION_SYNC.
    UNIDENTIFIED_0XAB = 0x00002000


@dataclass(frozen=True, slots=True)
class EepromApplyTarget:
    """One statically observed apply-flag to EEPROM relationship.

    ``length`` is ``None`` where a helper chooses the amount dynamically or
    where the operation updates a selected item within a larger table.
    ``condition`` records the branch condition; it is not executable logic.
    """

    group: ApplyFlagGroup
    flag: int
    setting: str
    address: int
    length: int | None
    evidence: str
    condition: str = ""


EEPROM_APPLY_TARGETS: tuple[EepromApplyTarget, ...] = (
    EepromApplyTarget(
        ApplyFlagGroup.PROFILE_OPTIONS,
        ProfileOptionApplyFlag.DPI_EFFECT,
        "DPI Effect",
        0x004C,
        None,
        "0x0041003A tests first flag-word bit 0x04; 0x00410072..0x004100D7 builds three complement pairs and calls WriteEEPROM.",
        "Writes 2 bytes when the first value is zero; otherwise writes 6 bytes.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.PROFILE_OPTIONS,
        ProfileOptionApplyFlag.LOGO_RGB,
        "Logo RGB",
        0x0054,
        None,
        "0x004100E8 tests first flag-word bit 0x01; 0x00410141..0x00410158 and 0x0041016B..0x004101DB call WriteEEPROM.",
        "Mode zero writes only the 2-byte mode/complement overlay at 0x58; nonzero mode writes the full 10-byte profile at 0x54.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.DPI_STAGES,
        "DPI stages",
        0x000C,
        None,
        "0x00410201 tests second flag-word bit 0x04 and calls helper 0x0044F2F0.",
        "Helper updates a selected stage or all stages; exact transfer length depends on the selected-stage argument.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.ACTIVE_DPI,
        "Active DPI index",
        0x0004,
        2,
        "0x004103A7..0x004103D3 writes the current index and 0x55-index at 0x04.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.POLLING_RATE,
        "Polling rate",
        0x0000,
        2,
        "0x00410546..0x00410560 calls helper 0x0044F6C0 with the selected driver code.",
        "Helper maps the selected rate to EEPROM selector and complement.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.DPI_COLORS,
        "DPI colors",
        0x002C,
        None,
        "0x00410280..0x0041032C tests second flag-word bit 0x40 and calls helper 0x0044F1D0.",
        "Helper updates a selected color or the color table; transfer length depends on selection.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.DPI_STAGE_COUNT,
        "DPI stage count",
        0x0002,
        2,
        "0x00410351..0x00410388 writes stage count and 0x55-count at 0x02.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.LOD,
        "LOD state",
        0x000A,
        2,
        "0x004103E4..0x00410414 writes state and complement at 0x0A.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.ANGLE_SNAPPING,
        "Angle Snapping / FixLine",
        0x00AF,
        2,
        "0x00410425..0x00410458 writes state and complement at 0xAF.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.RIPPLE_CONTROL,
        "Ripple Control",
        0x00B1,
        2,
        "0x00410469..0x0041049C writes state and complement at 0xB1.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.DEBOUNCE,
        "Debounce",
        0x00A9,
        2,
        "0x004104AD..0x004104E0 writes value and complement at 0xA9.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.SLEEP_TIMEOUT,
        "Sleep timeout",
        0x00AD,
        2,
        "0x004104F1..0x00410535 converts UI units by dividing by 10, then writes value and complement at 0xAD.",
        "EEPROM value is in 10-second units.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.LIGHT_OFF_ON_MOVE,
        "Light Off on Move",
        0x00B3,
        2,
        "0x0041056C..0x004105A4 writes state and complement at 0xB3.",
    ),
    EepromApplyTarget(
        ApplyFlagGroup.DEVICE_SETTINGS,
        DeviceSettingApplyFlag.MOTION_SYNC,
        "Motion Sync",
        0x00AB,
        2,
        "High-confidence cross-reference: ShowMotionSync gates control ID 0xAB; its state is copied to profile field +0x77C; change handlers set apply flag 0x2000; 0x004105BD..0x004105E3 writes that field and its 0x55 complement at EEPROM 0xAB. No direct PAW3395 register mapping is established.",
    ),
)


@dataclass(frozen=True, slots=True)
class ExcludedApplyAction:
    """An apply-path action deliberately excluded from EEPROM targets."""

    group: ApplyFlagGroup
    flag: int
    description: str
    reason: str


EXCLUDED_APPLY_ACTIONS: tuple[ExcludedApplyAction, ...] = (
    ExcludedApplyAction(
        ApplyFlagGroup.DEVICE_SETTINGS,
        0x00000100,
        "SendCMD internal command 0x09",
        "This command previously changed device settings during a mistaken identify attempt. It is not an EEPROM write target and is intentionally not exposed by Phantom Control.",
    ),
)


def targets_for_flags(
    group: ApplyFlagGroup,
    flags: int | IntFlag,
) -> tuple[EepromApplyTarget, ...]:
    """Return documented EEPROM targets selected by a flag word (offline)."""
    if not isinstance(group, ApplyFlagGroup):
        raise TypeError("group must be an ApplyFlagGroup")
    if isinstance(flags, bool) or not isinstance(flags, int):
        raise TypeError("flags must be an integer bit mask")
    if not 0 <= flags <= 0xFFFFFFFF:
        raise ValueError("flags must be a 32-bit unsigned value")
    return tuple(
        target
        for target in EEPROM_APPLY_TARGETS
        if target.group is group and (flags & int(target.flag)) == int(target.flag)
    )


def unknown_flag_bits(group: ApplyFlagGroup, flags: int | IntFlag) -> int:
    """Return bits not represented by the documented EEPROM target map.

    Excluded side-effect bits (such as the internal command 0x09 flag) remain
    unknown to this EEPROM-only mask by design.
    """
    if not isinstance(group, ApplyFlagGroup):
        raise TypeError("group must be an ApplyFlagGroup")
    if isinstance(flags, bool) or not isinstance(flags, int):
        raise TypeError("flags must be an integer bit mask")
    if not 0 <= flags <= 0xFFFFFFFF:
        raise ValueError("flags must be a 32-bit unsigned value")
    known_mask = 0
    for target in EEPROM_APPLY_TARGETS:
        if target.group is group:
            known_mask |= int(target.flag)
    return flags & ~known_mask & 0xFFFFFFFF
