"""Datasheet-level PAW3395 register metadata and pure bitfield helpers.

This module deliberately models the sensor's SPI register layer separately
from the mouse controller's EEPROM fields. It performs no HID, SPI, or device
I/O and does not infer a mapping from ARDOR EEPROM LOD codes to sensor values.

Register facts are based on the PixArt PAW3395DM-T6QU Product Datasheet,
version 0.8 (13 Jan 2021), sections 7.4 and 8.1-8.3.
"""

from __future__ import annotations

from enum import Enum, IntEnum


class Paw3395Register(IntEnum):
    """PAW3395 register addresses, including banked 16-bit addresses."""

    ANGLE_SNAP = 0x0056
    RIPPLE_CONTROL = 0x005A
    ANGLE_TUNE1 = 0x0577
    ANGLE_TUNE2 = 0x0578
    LIFT_CONFIG = 0x0C4E

    @property
    def bank(self) -> int:
        """High address byte used through the sensor's bank selector."""
        return (int(self) >> 8) & 0xFF

    @property
    def register_address(self) -> int:
        """Low address byte within the selected bank."""
        return int(self) & 0xFF


class Paw3395LiftCutoff(Enum):
    """Universal lift-cutoff modes encoded in LIFT_CONFIG bits 1:0."""

    MM_1 = (1, 0x00)
    MM_2 = (2, 0x02)

    @property
    def millimeters(self) -> int:
        return self.value[0]

    @property
    def register_bits(self) -> int:
        return self.value[1]

    @classmethod
    def from_lift_config(cls, register_value: int) -> "Paw3395LiftCutoff":
        _validate_byte(register_value, "LIFT_CONFIG")
        bits = register_value & 0x03
        for mode in cls:
            if mode.register_bits == bits:
                return mode
        raise ValueError(f"Unsupported LIFT_CONFIG LIFT[1:0] value 0b{bits:02b}")

    def apply_to_lift_config(self, current_register_value: int) -> int:
        """Return a value with LIFT[1:0] changed and all other bits preserved."""
        _validate_byte(current_register_value, "LIFT_CONFIG")
        return (current_register_value & ~0x03) | self.register_bits


def _validate_byte(value: int, field: str) -> None:
    if isinstance(value, bool) or not isinstance(value, int) or not 0 <= value <= 0xFF:
        raise ValueError(f"{field} must be an integer byte")


def _set_bit7(current_value: int, enabled: bool, field: str) -> int:
    _validate_byte(current_value, field)
    if not isinstance(enabled, bool):
        raise TypeError("enabled must be bool")
    return (current_value | 0x80) if enabled else (current_value & 0x7F)


def _bit7_enabled(register_value: int, field: str) -> bool:
    _validate_byte(register_value, field)
    return bool(register_value & 0x80)


def set_angle_snap_enabled(current_register_value: int, enabled: bool) -> int:
    """Update ANGLE_SNAP.EN (bit 7), preserving all lower bits."""
    return _set_bit7(current_register_value, enabled, "ANGLE_SNAP")


def is_angle_snap_enabled(register_value: int) -> bool:
    """Read ANGLE_SNAP.EN (bit 7)."""
    return _bit7_enabled(register_value, "ANGLE_SNAP")


def set_ripple_control_enabled(current_register_value: int, enabled: bool) -> int:
    """Update RIPPLE_CONTROL.CTRL8 (bit 7), preserving other bits."""
    return _set_bit7(current_register_value, enabled, "RIPPLE_CONTROL")


def is_ripple_control_enabled(register_value: int) -> bool:
    """Read RIPPLE_CONTROL.CTRL8 (bit 7)."""
    return _bit7_enabled(register_value, "RIPPLE_CONTROL")


def set_angle_tune_enabled(current_register_value: int, enabled: bool) -> int:
    """Update ANGLE_TUNE2.EN (bit 7), preserving reserved bits."""
    return _set_bit7(current_register_value, enabled, "ANGLE_TUNE2")


def is_angle_tune_enabled(register_value: int) -> bool:
    """Read ANGLE_TUNE2.EN (bit 7)."""
    return _bit7_enabled(register_value, "ANGLE_TUNE2")


def ripple_control_recommended_for_cpi(cpi: int) -> bool:
    """Return the datasheet recommendation threshold (9000 CPI and above)."""
    if isinstance(cpi, bool) or not isinstance(cpi, int) or cpi < 0:
        raise ValueError("cpi must be a non-negative integer")
    return cpi >= 9000
