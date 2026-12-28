"""Partial, read-only KeyMatrix hardware-code conversion tables.

The EEPROM KeyMatrix stores 32-bit hardware codes, not the runtime
major/minor descriptor. The original driver has two distinct functions:

* 0x0040DD10: hardware code -> runtime descriptor (major/minor + extras)
* 0x0040EF10: runtime descriptor -> hardware code

Only mappings visible as fixed branches/tables are implemented here. Dynamic
macro, sensor-dependent, and context-dependent cases are represented explicitly
instead of being guessed.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import Enum


class KeyActionDecodeKind(str, Enum):
    STATIC = "static"
    PARAMETERIZED = "parameterized"
    MACRO = "macro"
    CONTEXT_REQUIRED = "context_required"
    UNSUPPORTED = "unsupported"


@dataclass(frozen=True, slots=True)
class DecodedKeyAction:
    """Result of the statically reconstructed hardware-code decoder.

    ``major_code`` and ``minor_code`` are fields of the driver's runtime
    descriptor. They are not fields stored directly in a four-byte EEPROM
    KeyMatrix entry.
    """

    hardware_code: int
    kind: KeyActionDecodeKind
    major_code: int | None = None
    minor_code: int | None = None
    parameter: int | None = None
    note: str | None = None


# Fixed outputs in fcn.0040EF10 (descriptor -> hardware code).
_DESCRIPTOR_TO_HARDWARE: dict[tuple[int, int], int] = {
    (0x11, 0x01): 0x00000101,
    (0x12, 0x01): 0x00000401,
    (0x13, 0x01): 0x00000201,
    (0x14, 0x01): 0x00001001,
    (0x15, 0x01): 0x00000801,
    # This one is intentionally not assumed to be bijective: the reverse
    # converter treats a low-byte 0x04 code as the parameterized 0xA4/0x08
    # descriptor.
    (0x16, 0x01): 0x00023204,
    (0x17, 0x01): 0x00033204,
    (0xA2, 0x08): 0x00000000,
    (0xA7, 0x08): 0x00000008,
    (0xA8, 0x08): 0x00000202,
    (0xA9, 0x08): 0x00000302,
    (0xAA, 0x08): 0x00000102,
    (0xAC, 0x08): 0x00000007,
    (0xB0, 0x08): 0x00000009,
}

# Fixed outputs reconstructed from the inverse converter's explicit branches
# and its byte/jump tables. This is deliberately separate from the forward
# table because the original implementation is not fully bijective.
_HARDWARE_TO_DESCRIPTOR: dict[int, tuple[int, int]] = {
    0x00000000: (0xA2, 0x08),
    0x00000007: (0xAC, 0x08),
    0x00000008: (0xA7, 0x08),
    0x00000009: (0xB0, 0x08),
    0x00000101: (0x11, 0x01),
    0x00000102: (0xAA, 0x08),
    0x00000201: (0x13, 0x01),
    0x00000202: (0xA8, 0x08),
    0x00000302: (0xA9, 0x08),
    0x00000401: (0x12, 0x01),
    0x00000801: (0x15, 0x01),
    0x00001001: (0x14, 0x01),
    0x00033204: (0x17, 0x01),
}


def encode_static_key_action(major_code: int, minor_code: int) -> int | None:
    """Return a fixed hardware code for a fully established descriptor.

    The original converter also handles categories 2/3/4 by returning 0x05,
    regardless of the major code. Other dynamic categories intentionally
    return ``None`` because they require an extended runtime descriptor,
    macro lookup, or device-specific context.
    """
    if not 0 <= major_code <= 0xFFFFFF:
        raise ValueError("major_code must fit in 24 bits")
    if not 0 <= minor_code <= 0xFF:
        raise ValueError("minor_code must fit in 8 bits")

    if minor_code in (0x02, 0x03, 0x04):
        return 0x00000005
    return _DESCRIPTOR_TO_HARDWARE.get((major_code, minor_code))


def decode_hardware_key_code(hardware_code: int) -> DecodedKeyAction:
    """Decode only mappings that can be justified from fcn.0040DD10.

    For low-byte 0x04, the inverse function constructs major 0xA4/minor 0x08
    and copies the next two bytes into a 16-bit parameter. Low-byte 0x0A
    requires a sensor/configuration lookup. Low-byte 0x06 goes through macro
    lookup. Hardware code 0x05 also requires context and a helper lookup.
    """
    if not 0 <= hardware_code <= 0xFFFFFFFF:
        raise ValueError("hardware_code must fit in 32 bits")

    fixed = _HARDWARE_TO_DESCRIPTOR.get(hardware_code)
    if fixed is not None:
        return DecodedKeyAction(
            hardware_code=hardware_code,
            kind=KeyActionDecodeKind.STATIC,
            major_code=fixed[0],
            minor_code=fixed[1],
        )

    low_byte = hardware_code & 0xFF
    if low_byte == 0x06:
        return DecodedKeyAction(
            hardware_code=hardware_code,
            kind=KeyActionDecodeKind.MACRO,
            major_code=0x00,
            minor_code=0x05,
            note=(
                "The inverse converter routes low-byte 0x06 through macro "
                "lookup; the macro body is not decoded here."
            ),
        )

    if low_byte == 0x04:
        parameter = (((hardware_code >> 8) & 0xFF) << 8) | (
            (hardware_code >> 16) & 0xFF
        )
        return DecodedKeyAction(
            hardware_code=hardware_code,
            kind=KeyActionDecodeKind.PARAMETERIZED,
            major_code=0xA4,
            minor_code=0x08,
            parameter=parameter,
            note="The driver reconstructs this 16-bit parameter from bytes 1 and 2.",
        )

    if low_byte == 0x0A:
        return DecodedKeyAction(
            hardware_code=hardware_code,
            kind=KeyActionDecodeKind.CONTEXT_REQUIRED,
            major_code=0xA6,
            minor_code=0x08,
            note=(
                "The driver resolves this through fcn.0040BA20 and "
                "fcn.0040BC20 using sensor/configuration data."
            ),
        )

    if hardware_code == 0x00000005:
        return DecodedKeyAction(
            hardware_code=hardware_code,
            kind=KeyActionDecodeKind.CONTEXT_REQUIRED,
            note=(
                "The inverse converter calls fcn.0040D9F0 with per-entry "
                "context; no context-free mapping is established."
            ),
        )

    return DecodedKeyAction(
        hardware_code=hardware_code,
        kind=KeyActionDecodeKind.UNSUPPORTED,
        note="No fixed inverse mapping was established for this code.",
    )


@dataclass(frozen=True, slots=True)
class DriverIniKeyAction:
    """One four-value ``K<n>_<profile>`` entry from the driver's Cfg.ini.

    The INI tuple is not a serialized EEPROM DWORD. The loader at 0x00448830
    composes a runtime descriptor from these values:

    * value 0 becomes the high byte of the first descriptor DWORD and is the
      ``minor``/category byte read at descriptor offset +3;
    * value 1 becomes the low 24-bit ``major`` code;
    * value 2 is an auxiliary parameter used by selected categories;
    * value 3 is copied to a separate descriptor field at offset +4.

    ``to_hardware_code`` only handles categories covered by the fixed static
    branches in 0x0040EF10. Dynamic categories remain unresolved.
    """

    minor_code: int
    major_code: int
    config_argument: int
    entry_index: int

    def __post_init__(self) -> None:
        if not 0 <= self.minor_code <= 0xFF:
            raise ValueError("minor_code must fit in 8 bits")
        if not 0 <= self.major_code <= 0xFFFFFF:
            raise ValueError("major_code must fit in 24 bits")
        if not 0 <= self.config_argument <= 0xFFFFFFFF:
            raise ValueError("config_argument must fit in 32 bits")
        if not 0 <= self.entry_index <= 0xFF:
            raise ValueError("entry_index must fit in 8 bits")

    @classmethod
    def from_values(cls, values: tuple[int, int, int, int]) -> "DriverIniKeyAction":
        if len(values) != 4:
            raise ValueError("driver key action requires exactly four values")
        category, major, argument, entry_index = values
        return cls(
            minor_code=category,
            major_code=major,
            config_argument=argument,
            entry_index=entry_index,
        )

    @classmethod
    def parse(cls, value: str) -> "DriverIniKeyAction":
        """Parse a comma-separated Cfg.ini value containing four integers."""
        parts = [part.strip() for part in value.split(",")]
        if len(parts) != 4 or any(not part for part in parts):
            raise ValueError("driver key action INI value must contain four integers")
        try:
            parsed = tuple(int(part, 0) for part in parts)
        except ValueError as exc:
            raise ValueError("driver key action INI value contains an invalid integer") from exc
        return cls.from_values(parsed)  # type: ignore[arg-type]

    def to_hardware_code(self) -> int | None:
        """Convert known static entries; return None for dynamic/unknown ones."""
        return encode_static_key_action(self.major_code, self.minor_code)
