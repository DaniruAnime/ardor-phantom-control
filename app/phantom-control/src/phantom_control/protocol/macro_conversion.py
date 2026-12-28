"""Offline converters for the original driver's five-byte macro records.

The tables and branch behavior are reconstructed from OemDrv.exe:
- 0x0040F440: hardware macro record -> 8-byte runtime event
- 0x0040F6E0: runtime event -> hardware macro record
- 0x004473B0: pair lookup used by kind-1 records
- 0x0040F91C/0x0040F8E8: runtime-action classification and reverse dispatch
- 0x0040F670/0x0040F658 and 0x0040F6A0/0x0040F680: forward dispatch tables
- 0x005B0C48: 104 ordered (record byte, runtime action byte) pairs

No functions in this module perform I/O or transmit device commands.
"""

from __future__ import annotations

from phantom_control.protocol.macro_storage import (
    MacroEventRecord,
    MacroRuntimeEvent,
)


# Exact 104-pair table at VA 0x005B0C48. The first member is the record's
# action byte for kind 1; the second member is the runtime action code.
# Order matters: the driver's inverse scan returns the first matching pair.
MACRO_KEY_CODE_PAIRS: tuple[tuple[int, int], ...] = (
    (0x29, 0x1B), (0x3A, 0x70), (0x3B, 0x71), (0x3C, 0x72),
    (0x3D, 0x73), (0x3E, 0x74), (0x3F, 0x75), (0x40, 0x76),
    (0x41, 0x77), (0x42, 0x78), (0x43, 0x79), (0x44, 0x7A),
    (0x45, 0x7B), (0x04, 0x41), (0x05, 0x42), (0x06, 0x43),
    (0x07, 0x44), (0x08, 0x45), (0x09, 0x46), (0x0A, 0x47),
    (0x0B, 0x48), (0x0C, 0x49), (0x0D, 0x4A), (0x0E, 0x4B),
    (0x0F, 0x4C), (0x10, 0x4D), (0x11, 0x4E), (0x12, 0x4F),
    (0x13, 0x50), (0x14, 0x51), (0x15, 0x52), (0x16, 0x53),
    (0x17, 0x54), (0x18, 0x55), (0x19, 0x56), (0x1A, 0x57),
    (0x1B, 0x58), (0x1C, 0x59), (0x1D, 0x5A), (0x1E, 0x31),
    (0x1F, 0x32), (0x20, 0x33), (0x21, 0x34), (0x22, 0x35),
    (0x23, 0x36), (0x24, 0x37), (0x25, 0x38), (0x26, 0x39),
    (0x27, 0x30), (0x2B, 0x09), (0x39, 0x14), (0x28, 0x0D),
    (0x2A, 0x08), (0x2C, 0x20), (0x2F, 0xDB), (0x30, 0xDD),
    (0x31, 0xDC), (0x33, 0xBA), (0x34, 0xDE), (0x36, 0xBC),
    (0x37, 0xBE), (0x38, 0xBF), (0x35, 0xC0), (0x2E, 0xBB),
    (0x2D, 0xBD), (0x46, 0x2C), (0x47, 0x91), (0x48, 0x13),
    (0x49, 0x2D), (0x4A, 0x24), (0x4B, 0x21), (0x4C, 0x2E),
    (0x4D, 0x23), (0x4E, 0x22), (0x52, 0x26), (0x51, 0x28),
    (0x50, 0x25), (0x4F, 0x27), (0x59, 0x61), (0x5A, 0x62),
    (0x5B, 0x63), (0x5C, 0x64), (0x5D, 0x65), (0x5E, 0x66),
    (0x5F, 0x67), (0x60, 0x68), (0x61, 0x69), (0x62, 0x60),
    (0x57, 0x6B), (0x56, 0x6D), (0x55, 0x6A), (0x54, 0x6F),
    (0x53, 0x90), (0x58, 0x0D), (0x63, 0x6E), (0xE0, 0xA2),
    (0xE1, 0xA0), (0xE2, 0xA4), (0xE3, 0x5B), (0xE4, 0xA3),
    (0xE5, 0xA1), (0xE6, 0xA5), (0xE7, 0x5C), (0x65, 0x5D),
)

# fcn.0040F440, kind 0 (record[0] & 7 == 0): record byte 1 is a one-hot
# selector. The 0x40F6A0 table plus 0x40F680 jump table yields these codes.
_KIND0_RECORD_TO_ACTION = {
    0x01: 0xA2,
    0x02: 0xA0,
    0x04: 0xA4,
    0x08: 0x5B,
    0x10: 0xA3,
    0x20: 0xA1,
    0x40: 0xA5,
}

# fcn.0040F440, kind 4 (record[0] & 7 == 4): second one-hot selector.
# Notice the order of 0xF3 and 0xF4; the original tables map 0x10 -> 0xF3
# and 0x08 -> 0xF4.
_KIND4_RECORD_TO_ACTION = {
    0x01: 0xF0,
    0x02: 0xF1,
    0x04: 0xF2,
    0x08: 0xF4,
    0x10: 0xF3,
}

# Runtime action codes recognized directly by fcn.0040F6E0's 0x40F91C
# class table and the following jump table. Multiple runtime codes can map
# to the same hardware record; inverse conversion is therefore not always
# bijective. Values are (record kind, record action byte).
_DIRECT_ACTION_TO_RECORD: dict[int, tuple[int, int]] = {
    0x10: (0, 0x02),
    0x11: (0, 0x01),
    0x12: (0, 0x04),
    0x5B: (0, 0x08),
    0x5C: (0, 0x08),
    0xA0: (0, 0x02),
    0xA1: (0, 0x20),
    0xA2: (0, 0x01),
    0xA3: (0, 0x10),
    0xA4: (0, 0x04),
    0xA5: (0, 0x40),
    0xF0: (4, 0x01),
    0xF1: (4, 0x02),
    0xF2: (4, 0x04),
    0xF3: (4, 0x10),
    0xF4: (4, 0x08),
}

# The driver's linear scans preserve first-match semantics. A runtime code
# 0x0D has two source record bytes (0x28 and 0x58); the inverse picks 0x28.
_KEY_TO_ACTION: dict[int, int] = {}
_ACTION_TO_KEY: dict[int, int] = {}
for _record_key, _runtime_action in MACRO_KEY_CODE_PAIRS:
    _KEY_TO_ACTION.setdefault(_record_key, _runtime_action)
    _ACTION_TO_KEY.setdefault(_runtime_action, _record_key)


def _runtime_flags_for_selector(selector: int) -> int:
    """Mirror fcn.0040F440's state selector handling.

    Selector 1 explicitly produces runtime flags 0; selector 2 produces 1.
    Other selector values hit the driver's diagnostic path. The destination
    buffer was zero-initialized, so their resulting flag field remains zero.
    """
    return 1 if selector == 2 else 0


def decode_macro_event_record(record: MacroEventRecord) -> MacroRuntimeEvent:
    """Convert one EEPROM record into the driver's 8-byte runtime event.

    Supported record kinds are 0, 1, 4 and 5, matching the original switch
    branches. Unknown kind/action pairs raise ValueError rather than inventing
    an action code.
    """
    if not isinstance(record, MacroEventRecord):
        raise TypeError("record must be a MacroEventRecord")

    kind = record.kind
    if kind == 5:
        action_code = record.special_action_code
        assert action_code is not None
        flags = 0x0002
    else:
        selector = record.state_selector
        flags = _runtime_flags_for_selector(selector)

        if kind == 0:
            action_code = _KIND0_RECORD_TO_ACTION.get(record.action_byte)
        elif kind == 4:
            action_code = _KIND4_RECORD_TO_ACTION.get(record.action_byte)
        elif kind == 1:
            action_code = _KEY_TO_ACTION.get(record.action_byte)
        else:
            action_code = None

        if action_code is None:
            raise ValueError(
                f"unsupported macro record kind/action: "
                f"kind={kind}, action_byte=0x{record.action_byte:02X}"
            )

    runtime = (
        action_code.to_bytes(2, "little")
        + flags.to_bytes(2, "little")
        + record.parameter.to_bytes(4, "little")
    )
    return MacroRuntimeEvent(runtime)


def encode_runtime_macro_event(event: MacroRuntimeEvent) -> MacroEventRecord:
    """Convert one runtime event to the driver's five-byte EEPROM form.

    The output mirrors fcn.0040F6E0. For ordinary events it writes state
    selector 1 or 2 from runtime flag bit 0. For special events (flag bit 1)
    it writes kind 5 and the 16-bit action code little-endian. The parameter is
    serialized using only its low 16 bits, as the original converter does.
    """
    if not isinstance(event, MacroRuntimeEvent):
        raise TypeError("event must be a MacroRuntimeEvent")

    action_code = event.action_code
    if event.is_special_action:
        kind = 5
        action_byte = action_code & 0xFF
        extension_byte = (action_code >> 8) & 0xFF
        type_byte = kind
    else:
        direct = _DIRECT_ACTION_TO_RECORD.get(action_code)
        if direct is not None:
            kind, action_byte = direct
        else:
            action_byte = _ACTION_TO_KEY.get(action_code)
            if action_byte is None:
                raise ValueError(
                    f"unsupported runtime macro action code: 0x{action_code:04X}"
                )
            kind = 1

        selector = 2 if event.alternate_state else 1
        type_byte = (selector << 6) | kind
        extension_byte = 0

    parameter = event.parameter & 0xFFFF
    raw = bytes((type_byte, action_byte, extension_byte,
                 (parameter >> 8) & 0xFF, parameter & 0xFF))
    return MacroEventRecord(raw)
