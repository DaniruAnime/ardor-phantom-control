"""Read-only EEPROM models for combination-key and macro storage.

The layouts in this module are limited to ranges that the original Windows
loader reads explicitly. The module builds request objects and parses supplied
responses; it never opens HIDRAW or transmits a request.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum
from typing import Iterable

from phantom_control.protocol.eeprom import EepromReadRequest, EepromReadResponse


KEY_SLOT_COUNT = 16
MAX_READ_CHUNK = 10

# GetComboKeyData in fcn.0040E1B0: 16 slots, 0x20-byte stride, but only
# the first 0x14 bytes of each slot are read by this loader path.
COMBO_KEY_DATA_BASE = 0x0100
COMBO_KEY_SLOT_STRIDE = 0x20
COMBO_KEY_DATA_LENGTH = 0x14
COMBO_KEY_UNREAD_TAIL_LENGTH = COMBO_KEY_SLOT_STRIDE - COMBO_KEY_DATA_LENGTH

# Macro metadata and payload are stored in a separate 0x180-byte slot.
# fcn.0040E1B0 reads 0x1E bytes at the slot base, then for a macro KeyMatrix
# entry reads 0x161 bytes beginning immediately after that header.
MACRO_SLOT_BASE = 0x0301
MACRO_SLOT_STRIDE = 0x180
MACRO_HEADER_LENGTH = 0x1E
MACRO_HEADER_FIRST_CHUNK_LENGTH = MAX_READ_CHUNK
MACRO_BODY_OFFSET = 0x1E
MACRO_BODY_LENGTH = 0x161
MACRO_BODY_FIRST_CHUNK_LENGTH = MAX_READ_CHUNK
MACRO_READ_LENGTH = MACRO_HEADER_LENGTH + MACRO_BODY_LENGTH
MACRO_UNREAD_SLOT_TAIL_LENGTH = MACRO_SLOT_STRIDE - MACRO_READ_LENGTH

# fcn.0040F440 receives the beginning of the 353-byte body buffer. It reads
# body[0] as count and then 5-byte records beginning at body[1]. The loader's
# global record limit is initialized to 0x46 (70) at data.006082F0.
MACRO_RECORD_SIZE = 5
MACRO_PROGRAM_PREFIX_LENGTH = 1
MACRO_MAX_RECORDS_BY_BUFFER = (MACRO_BODY_LENGTH - MACRO_PROGRAM_PREFIX_LENGTH) // MACRO_RECORD_SIZE
MACRO_DRIVER_MAX_RECORD_COUNT = 0x46
RUNTIME_MACRO_EVENT_SIZE = 8


class MacroHeaderMarker(str, Enum):
    """Two-byte prefix categories recognized by the driver's read callback.

    This is deliberately not called EMPTY: the callback's short-circuit
    behavior is proven, but the semantic distinction between zero and 0xFF
    prefixes has not been fully established.
    """

    ZERO_PREFIX = "zero_prefix"
    FF_PREFIX = "ff_prefix"
    OTHER = "other"


def _validate_slot_index(slot_index: int) -> None:
    if not isinstance(slot_index, int) or isinstance(slot_index, bool):
        raise TypeError("slot_index must be an integer")
    if not 0 <= slot_index < KEY_SLOT_COUNT:
        raise ValueError(f"slot_index must be in range 0..{KEY_SLOT_COUNT - 1}")


def build_chunked_eeprom_read_requests(
    address: int,
    length: int,
) -> tuple[EepromReadRequest, ...]:
    """Build offline EEPROM read requests in chunks of at most 10 bytes."""
    if not isinstance(address, int) or isinstance(address, bool):
        raise TypeError("address must be an integer")
    if not isinstance(length, int) or isinstance(length, bool):
        raise TypeError("length must be an integer")
    if not 0 <= address <= 0xFFFF:
        raise ValueError("address must fit in 16 bits")
    if length <= 0:
        raise ValueError("length must be positive")
    if address + length > 0x10000:
        raise ValueError("read range exceeds EEPROM address space")

    requests: list[EepromReadRequest] = []
    next_address = address
    remaining = length
    while remaining:
        chunk_length = min(MAX_READ_CHUNK, remaining)
        requests.append(EepromReadRequest(next_address, chunk_length))
        next_address += chunk_length
        remaining -= chunk_length
    return tuple(requests)


def combo_key_slot_address(slot_index: int) -> int:
    """Return the start address for one GetComboKeyData slot."""
    _validate_slot_index(slot_index)
    return COMBO_KEY_DATA_BASE + slot_index * COMBO_KEY_SLOT_STRIDE


def combo_key_slot_read_requests(slot_index: int) -> tuple[EepromReadRequest, ...]:
    """Build the two 10-byte reads used for the 20-byte combo-key record."""
    return build_chunked_eeprom_read_requests(
        combo_key_slot_address(slot_index),
        COMBO_KEY_DATA_LENGTH,
    )


def macro_slot_address(slot_index: int) -> int:
    """Return the start of one 0x180-byte macro slot."""
    _validate_slot_index(slot_index)
    return MACRO_SLOT_BASE + slot_index * MACRO_SLOT_STRIDE


def macro_header_read_requests(slot_index: int) -> tuple[EepromReadRequest, ...]:
    """Build the maximum 30-byte read plan for a macro metadata prefix.

    The original driver's callback stops after the first 10-byte chunk when
    its first two bytes are 00 00 or FF FF; this helper does not transmit and
    therefore returns the full upper-bound plan.
    """
    return build_chunked_eeprom_read_requests(
        macro_slot_address(slot_index),
        MACRO_HEADER_LENGTH,
    )


def macro_body_read_requests(slot_index: int) -> tuple[EepromReadRequest, ...]:
    """Build the maximum read plan for a 353-byte macro body.

    The original loader performs this read only when the corresponding
    KeyMatrix hardware DWORD takes the low-byte 0x06 macro path. Its callback
    may stop after the first 10-byte chunk if the first three body bytes are
    zero. This helper describes the maximum span; it does not transmit it.
    """
    return build_chunked_eeprom_read_requests(
        macro_slot_address(slot_index) + MACRO_BODY_OFFSET,
        MACRO_BODY_LENGTH,
    )


def _assemble_response_span(
    responses: Iterable[EepromReadResponse],
    *,
    address: int,
    length: int,
    label: str,
) -> bytes:
    collected = tuple(responses)
    if not collected:
        raise ValueError(f"No EEPROM responses supplied for {label}")

    result = bytearray()
    expected_address = address
    for response in collected:
        if response.vendor_response.report_id != 0x09:
            raise ValueError(f"{label}: unexpected Input Report ID")
        if response.vendor_response.command_id != 0x08:
            raise ValueError(f"{label}: unexpected EEPROM command ID")
        if not response.succeeded:
            raise ValueError(
                f"{label}: EEPROM status is 0x{response.status:02X}"
            )
        if response.address != expected_address:
            raise ValueError(
                f"{label}: expected chunk at 0x{expected_address:04X}, "
                f"received 0x{response.address:04X}"
            )
        expected_chunk_length = min(MAX_READ_CHUNK, length - len(result))
        if response.length != expected_chunk_length:
            raise ValueError(
                f"{label}: expected {expected_chunk_length}-byte chunk, "
                f"received {response.length}"
            )
        if len(response.data) != response.length:
            raise ValueError(f"{label}: chunk data length mismatch")
        if len(result) + response.length > length:
            raise ValueError(f"{label}: EEPROM chunks exceed requested span")

        result.extend(response.data)
        expected_address += response.length

    if len(result) != length:
        raise ValueError(
            f"{label}: incomplete span, received {len(result)} of {length} bytes"
        )
    return bytes(result)


def _assemble_macro_header_probe(
    responses: Iterable[EepromReadResponse],
    *,
    address: int,
    label: str,
) -> bytes:
    """Assemble the driver's conditional 10-byte or 30-byte header probe."""
    collected = tuple(responses)
    if not collected:
        raise ValueError(f"No EEPROM responses supplied for {label}")

    result = bytearray()
    expected_address = address
    for index, response in enumerate(collected):
        if response.vendor_response.report_id != 0x09:
            raise ValueError(f"{label}: unexpected Input Report ID")
        if response.vendor_response.command_id != 0x08:
            raise ValueError(f"{label}: unexpected EEPROM command ID")
        if not response.succeeded:
            raise ValueError(f"{label}: EEPROM status is 0x{response.status:02X}")
        if response.address != expected_address:
            raise ValueError(
                f"{label}: expected chunk at 0x{expected_address:04X}, "
                f"received 0x{response.address:04X}"
            )
        expected_chunk_length = min(
            MAX_READ_CHUNK, MACRO_HEADER_LENGTH - len(result)
        )
        if response.length != expected_chunk_length:
            raise ValueError(
                f"{label}: expected {expected_chunk_length}-byte chunk, "
                f"received {response.length}"
            )
        if len(response.data) != response.length:
            raise ValueError(f"{label}: chunk data length mismatch")
        if len(result) + response.length > MACRO_HEADER_LENGTH:
            raise ValueError(f"{label}: header chunks exceed 30 bytes")

        result.extend(response.data)
        expected_address += response.length

        if len(result) == MACRO_HEADER_FIRST_CHUNK_LENGTH:
            prefix = bytes(result[:2])
            if prefix in (b"\x00\x00", b"\xFF\xFF"):
                if index != len(collected) - 1:
                    raise ValueError(
                        f"{label}: driver callback should stop after marker chunk"
                    )
                return bytes(result)

    if len(result) != MACRO_HEADER_LENGTH:
        raise ValueError(
            f"{label}: non-marker header requires 30 bytes, received {len(result)}"
        )
    return bytes(result)


def _assemble_macro_body_probe(
    responses: Iterable[EepromReadResponse],
    *,
    address: int,
    label: str,
) -> bytes:
    """Assemble the driver's conditional 10-byte or 353-byte body read."""
    collected = tuple(responses)
    if not collected:
        raise ValueError(f"No EEPROM responses supplied for {label}")

    result = bytearray()
    expected_address = address
    for index, response in enumerate(collected):
        if response.vendor_response.report_id != 0x09:
            raise ValueError(f"{label}: unexpected Input Report ID")
        if response.vendor_response.command_id != 0x08:
            raise ValueError(f"{label}: unexpected EEPROM command ID")
        if not response.succeeded:
            raise ValueError(f"{label}: EEPROM status is 0x{response.status:02X}")
        if response.address != expected_address:
            raise ValueError(
                f"{label}: expected chunk at 0x{expected_address:04X}, "
                f"received 0x{response.address:04X}"
            )
        expected_chunk_length = min(
            MAX_READ_CHUNK, MACRO_BODY_LENGTH - len(result)
        )
        if response.length != expected_chunk_length:
            raise ValueError(
                f"{label}: expected {expected_chunk_length}-byte chunk, "
                f"received {response.length}"
            )
        if len(response.data) != response.length:
            raise ValueError(f"{label}: chunk data length mismatch")
        if len(result) + response.length > MACRO_BODY_LENGTH:
            raise ValueError(f"{label}: body chunks exceed 353 bytes")

        result.extend(response.data)
        expected_address += response.length

        if len(result) == MACRO_BODY_FIRST_CHUNK_LENGTH:
            if bytes(result[:3]) == b"\x00\x00\x00":
                if index != len(collected) - 1:
                    raise ValueError(
                        f"{label}: driver callback should stop after zero-prefix chunk"
                    )
                return bytes(result)

    if len(result) != MACRO_BODY_LENGTH:
        raise ValueError(
            f"{label}: non-zero-prefix body requires 353 bytes, "
            f"received {len(result)}"
        )
    return bytes(result)


@dataclass(frozen=True, slots=True)
class ComboKeyDataSlot:
    """Opaque 20-byte part of one 0x20-byte combo-key slot.

    The loader reads only offsets 0x00..0x13. The remaining 12 bytes in each
    stride are not read by this code path, so they are not synthesized here.
    """

    slot_index: int
    data: bytes

    def __post_init__(self) -> None:
        _validate_slot_index(self.slot_index)
        if len(self.data) != COMBO_KEY_DATA_LENGTH:
            raise ValueError(
                f"combo-key slot data must contain {COMBO_KEY_DATA_LENGTH} bytes"
            )
        object.__setattr__(self, "data", bytes(self.data))

    @property
    def address(self) -> int:
        return combo_key_slot_address(self.slot_index)

    @property
    def unread_tail_address(self) -> int:
        return self.address + COMBO_KEY_DATA_LENGTH

    @property
    def unread_tail_length(self) -> int:
        return COMBO_KEY_UNREAD_TAIL_LENGTH

    @classmethod
    def from_responses(
        cls,
        slot_index: int,
        responses: Iterable[EepromReadResponse],
    ) -> "ComboKeyDataSlot":
        return cls(
            slot_index=slot_index,
            data=_assemble_response_span(
                responses,
                address=combo_key_slot_address(slot_index),
                length=COMBO_KEY_DATA_LENGTH,
                label=f"combo-key slot {slot_index}",
            ),
        )


@dataclass(frozen=True, slots=True)
class MacroSlotHeader:
    """Observed macro-slot header bytes and callback marker.

    The original loader requests up to 30 bytes, but its callback inspects the
    first two bytes after each 10-byte chunk and stops immediately for 00 00
    or FF FF. Consequently, a successful probe can contain either 10 bytes
    (short-circuited) or all 30 bytes (ordinary path).
    """

    data: bytes
    marker: MacroHeaderMarker = field(init=False)

    def __post_init__(self) -> None:
        raw = bytes(self.data)
        if len(raw) not in (MACRO_HEADER_FIRST_CHUNK_LENGTH, MACRO_HEADER_LENGTH):
            raise ValueError(
                "macro header probe must contain either 10 or 30 bytes"
            )
        prefix = raw[:2]
        if prefix == b"\x00\x00":
            marker = MacroHeaderMarker.ZERO_PREFIX
        elif prefix == b"\xFF\xFF":
            marker = MacroHeaderMarker.FF_PREFIX
        else:
            marker = MacroHeaderMarker.OTHER

        if marker is not MacroHeaderMarker.OTHER and len(raw) != MACRO_HEADER_FIRST_CHUNK_LENGTH:
            raise ValueError(
                "driver callback stops after the first 10-byte chunk for 00 00 / FF FF"
            )
        if marker is MacroHeaderMarker.OTHER and len(raw) != MACRO_HEADER_LENGTH:
            raise ValueError(
                "non-marker macro header requires the full 30-byte read"
            )

        object.__setattr__(self, "data", raw)
        object.__setattr__(self, "marker", marker)

    @property
    def fully_read(self) -> bool:
        """Whether the full 30-byte header request was completed."""
        return len(self.data) == MACRO_HEADER_LENGTH

    @classmethod
    def from_bytes(cls, data: bytes) -> "MacroSlotHeader":
        return cls(data=bytes(data))


@dataclass(frozen=True, slots=True)
class MacroRuntimeEvent:
    """One 8-byte runtime macro event used by the driver's converters.

    fcn.0040F440 writes the fields at offsets +0, +2 and +4; the inverse
    converter fcn.0040F6E0 reads the same layout. This is an observed in-memory
    representation, not an EEPROM record.
    """

    data: bytes

    def __post_init__(self) -> None:
        raw = bytes(self.data)
        if len(raw) != RUNTIME_MACRO_EVENT_SIZE:
            raise ValueError(
                f"runtime macro event must contain {RUNTIME_MACRO_EVENT_SIZE} bytes"
            )
        object.__setattr__(self, "data", raw)

    @property
    def action_code(self) -> int:
        """16-bit internal event code (little-endian)."""
        return int.from_bytes(self.data[0:2], "little")

    @property
    def flags(self) -> int:
        """16-bit runtime flags; bit 1 selects the special code path."""
        return int.from_bytes(self.data[2:4], "little")

    @property
    def parameter(self) -> int:
        """32-bit in-memory parameter (little-endian)."""
        return int.from_bytes(self.data[4:8], "little")

    @property
    def is_special_action(self) -> bool:
        return bool(self.flags & 0x0002)

    @property
    def alternate_state(self) -> bool:
        return bool(self.flags & 0x0001)

    def to_eeprom_record(self) -> "MacroEventRecord":
        """Convert this runtime event to the driver's five-byte form."""
        from phantom_control.protocol.macro_conversion import (
            encode_runtime_macro_event,
        )

        return encode_runtime_macro_event(self)


@dataclass(frozen=True, slots=True)
class MacroEventRecord:
    """One raw five-byte EEPROM event record.

    The low three bits of byte 0 select a conversion branch. For kind 5,
    bytes 1..2 form a little-endian special action code. For other kinds,
    byte 1 is mapped through driver lookup tables and byte 2 is not consumed
    by the shown converter. Bytes 3..4 form a big-endian parameter.
    """

    data: bytes

    def __post_init__(self) -> None:
        raw = bytes(self.data)
        if len(raw) != MACRO_RECORD_SIZE:
            raise ValueError(
                f"macro event record must contain {MACRO_RECORD_SIZE} bytes"
            )
        object.__setattr__(self, "data", raw)

    @property
    def type_byte(self) -> int:
        return self.data[0]

    @property
    def kind(self) -> int:
        """Low three bits used by fcn.0040F440's branch selection."""
        return self.type_byte & 0x07

    @property
    def state_selector(self) -> int:
        """High two bits; normal records use 1 or 2 in the converter."""
        return (self.type_byte >> 6) & 0x03

    @property
    def preserved_middle_bits(self) -> int:
        """Bits 3..5 are not interpreted by the conversion path."""
        return self.type_byte & 0x38

    @property
    def action_byte(self) -> int:
        return self.data[1]

    @property
    def extension_byte(self) -> int:
        return self.data[2]

    @property
    def parameter_bytes(self) -> bytes:
        return self.data[3:5]

    @property
    def parameter(self) -> int:
        """16-bit parameter serialized most-significant byte first."""
        return int.from_bytes(self.parameter_bytes, "big")

    @property
    def special_action_code(self) -> int | None:
        """Return the special kind-5 code, which is stored little-endian."""
        if self.kind != 5:
            return None
        return int.from_bytes(self.data[1:3], "little")

    def to_runtime_event(self) -> MacroRuntimeEvent:
        """Convert a supported record using the recovered driver lookup tables.

        Supported low-three-bit kinds are 0, 1, 4 and 5. The conversion
        tables are implemented in :mod:`macro_conversion`.
        """
        from phantom_control.protocol.macro_conversion import (
            decode_macro_event_record,
        )

        return decode_macro_event_record(self)


@dataclass(frozen=True, slots=True)
class MacroProgram:
    """Macro body probe with a count byte followed by five-byte records.

    fcn.0040F440 receives the start of the 353-byte body buffer: byte 0 is
    the declared count and records begin at byte 1. The callback at
    fcn.0040E190 independently stops the read after 10 bytes when body[0:3]
    are all zero. The driver-global record cap is 70; the captured span can
    hold 70 full records plus two trailing bytes.
    """

    declared_record_count: int | None
    records: tuple[MacroEventRecord, ...]
    trailing_data: bytes
    raw: bytes
    count_limited_by_buffer: bool

    @property
    def fully_read(self) -> bool:
        """Whether the full 353-byte payload was read."""
        return len(self.raw) == MACRO_BODY_LENGTH

    @property
    def short_circuited(self) -> bool:
        """Whether the zero-prefix callback stopped after the first 10 bytes."""
        return len(self.raw) == MACRO_BODY_FIRST_CHUNK_LENGTH

    def to_runtime_events(self) -> tuple[MacroRuntimeEvent, ...]:
        """Convert all records using the recovered driver conversion tables.

        Raises ValueError if any record contains a kind/action combination
        that the static analysis has not established.
        """
        return tuple(record.to_runtime_event() for record in self.records)

    @classmethod
    def from_bytes(cls, data: bytes) -> "MacroProgram":
        raw = bytes(data)
        if len(raw) == MACRO_BODY_FIRST_CHUNK_LENGTH:
            if raw[:3] != b"\x00\x00\x00":
                raise ValueError(
                    "10-byte macro body probe requires a zero first-three-byte marker"
                )
            # The first byte is part of the zero-prefix marker, not a
            # meaningful declared count in this short-circuited path.
            return cls(
                declared_record_count=None,
                records=(),
                trailing_data=raw,
                raw=raw,
                count_limited_by_buffer=False,
            )

        if len(raw) != MACRO_BODY_LENGTH:
            raise ValueError(
                f"macro body must contain either 10 or {MACRO_BODY_LENGTH} bytes"
            )
        if raw[:3] == b"\x00\x00\x00":
            raise ValueError(
                "zero-prefix macro body should have short-circuited after 10 bytes"
            )

        count = raw[0]
        # The Windows parser clamps the declared count to data.006082F0,
        # initialized to 70. This offline parser additionally caps extraction
        # to complete five-byte records physically present in the 353 bytes.
        parsed_count = min(count, MACRO_MAX_RECORDS_BY_BUFFER)
        end = MACRO_PROGRAM_PREFIX_LENGTH + parsed_count * MACRO_RECORD_SIZE
        records = tuple(
            MacroEventRecord(raw[offset : offset + MACRO_RECORD_SIZE])
            for offset in range(MACRO_PROGRAM_PREFIX_LENGTH, end, MACRO_RECORD_SIZE)
        )
        return cls(
            declared_record_count=count,
            records=records,
            trailing_data=raw[end:],
            raw=raw,
            count_limited_by_buffer=count > parsed_count,
        )


@dataclass(frozen=True, slots=True)
class MacroSlot:
    """One macro slot assembled from its separately-read header and body."""

    slot_index: int
    header: MacroSlotHeader
    program: MacroProgram

    def __post_init__(self) -> None:
        _validate_slot_index(self.slot_index)

    @property
    def address(self) -> int:
        return macro_slot_address(self.slot_index)

    @property
    def body_address(self) -> int:
        return self.address + MACRO_BODY_OFFSET

    @property
    def reserved_unread_byte_address(self) -> int:
        """Last stride byte not included in the maximum 0x17F-byte read span."""
        return self.address + MACRO_SLOT_STRIDE - 1

    @property
    def reserved_unread_byte_length(self) -> int:
        return MACRO_UNREAD_SLOT_TAIL_LENGTH

    @classmethod
    def from_responses(
        cls,
        slot_index: int,
        *,
        header_responses: Iterable[EepromReadResponse],
        body_responses: Iterable[EepromReadResponse],
    ) -> "MacroSlot":
        base = macro_slot_address(slot_index)
        header_data = _assemble_macro_header_probe(
            header_responses,
            address=base,
            label=f"macro slot {slot_index} header",
        )
        body_data = _assemble_macro_body_probe(
            body_responses,
            address=base + MACRO_BODY_OFFSET,
            label=f"macro slot {slot_index} body",
        )
        return cls(
            slot_index=slot_index,
            header=MacroSlotHeader.from_bytes(header_data),
            program=MacroProgram.from_bytes(body_data),
        )


def is_macro_hardware_code(hardware_code: int) -> bool:
    """Return whether the original KeyMatrix decoder takes its low-byte 0x06 path."""
    if not isinstance(hardware_code, int) or isinstance(hardware_code, bool):
        raise TypeError("hardware_code must be an integer")
    if not 0 <= hardware_code <= 0xFFFFFFFF:
        raise ValueError("hardware_code must fit in 32 bits")
    return (hardware_code & 0xFF) == 0x06
