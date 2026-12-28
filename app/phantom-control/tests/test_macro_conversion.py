import pytest

from phantom_control.protocol.macro_conversion import (
    MACRO_KEY_CODE_PAIRS,
    decode_macro_event_record,
    encode_runtime_macro_event,
)
from phantom_control.protocol.macro_storage import (
    MacroEventRecord,
    MacroRuntimeEvent,
)


@pytest.mark.parametrize(
    ("kind", "action_byte", "runtime_action"),
    [
        (0, 0x01, 0xA2),
        (0, 0x02, 0xA0),
        (0, 0x04, 0xA4),
        (0, 0x08, 0x5B),
        (0, 0x10, 0xA3),
        (0, 0x20, 0xA1),
        (0, 0x40, 0xA5),
        (4, 0x01, 0xF0),
        (4, 0x02, 0xF1),
        (4, 0x04, 0xF2),
        (4, 0x08, 0xF4),
        (4, 0x10, 0xF3),
    ],
)
def test_builtin_macro_record_tables_decode(kind, action_byte, runtime_action):
    record = MacroEventRecord(
        bytes((0x40 | kind, action_byte, 0xA5, 0x12, 0x34))
    )
    event = decode_macro_event_record(record)

    assert event.action_code == runtime_action
    assert event.flags == 0
    assert event.parameter == 0x1234


@pytest.mark.parametrize(
    ("runtime_action", "kind", "action_byte"),
    [
        (0x10, 0, 0x02),
        (0x11, 0, 0x01),
        (0x12, 0, 0x04),
        (0x5B, 0, 0x08),
        (0x5C, 0, 0x08),
        (0xA0, 0, 0x02),
        (0xA1, 0, 0x20),
        (0xA2, 0, 0x01),
        (0xA3, 0, 0x10),
        (0xA4, 0, 0x04),
        (0xA5, 0, 0x40),
        (0xF0, 4, 0x01),
        (0xF1, 4, 0x02),
        (0xF2, 4, 0x04),
        (0xF3, 4, 0x10),
        (0xF4, 4, 0x08),
    ],
)
def test_builtin_runtime_macro_codes_encode_to_driver_record(
    runtime_action, kind, action_byte
):
    event = MacroRuntimeEvent(
        runtime_action.to_bytes(2, "little")
        + b"\x00\x00"
        + b"\x34\x12\x00\x00"
    )
    record = encode_runtime_macro_event(event)

    assert record.type_byte == (0x40 | kind)
    assert record.action_byte == action_byte
    assert record.extension_byte == 0
    assert record.parameter_bytes == bytes.fromhex("12 34")


@pytest.mark.parametrize("record_key,runtime_action", MACRO_KEY_CODE_PAIRS)
def test_kind_one_lookup_table_matches_original_pair_array(record_key, runtime_action):
    record = MacroEventRecord(bytes((0x41, record_key, 0xCC, 0x12, 0x34)))
    event = record.to_runtime_event()

    assert event.action_code == runtime_action
    assert event.flags == 0
    assert event.parameter == 0x1234

    # The inverse driver's precedence first uses the direct action-code class
    # table, then linearly scans the 104-pair table. Test its chosen encoding.
    encoded = event.to_eeprom_record()
    if runtime_action in {
        0x10, 0x11, 0x12, 0x5B, 0x5C, 0xA0, 0xA1, 0xA2,
        0xA3, 0xA4, 0xA5, 0xF0, 0xF1, 0xF2, 0xF3, 0xF4,
    }:
        assert encoded.kind in (0, 4)
    else:
        first_key = next(
            key for key, action in MACRO_KEY_CODE_PAIRS
            if action == runtime_action
        )
        assert encoded.kind == 1
        assert encoded.action_byte == first_key
    canonical_action = 0x5B if runtime_action == 0x5C else runtime_action
    assert encoded.to_runtime_event().action_code == canonical_action


def test_direct_action_aliases_follow_inverse_classification_canonicalization():
    expected = {
        0x10: 0xA0,
        0x11: 0xA2,
        0x12: 0xA4,
        0x5B: 0x5B,
        0x5C: 0x5B,
        0xA0: 0xA0,
        0xA1: 0xA1,
        0xA2: 0xA2,
        0xA3: 0xA3,
        0xA4: 0xA4,
        0xA5: 0xA5,
        0xF0: 0xF0,
        0xF1: 0xF1,
        0xF2: 0xF2,
        0xF3: 0xF3,
        0xF4: 0xF4,
    }
    for action_code, canonical in expected.items():
        event = MacroRuntimeEvent(
            action_code.to_bytes(2, "little") + b"\x00\x00" + bytes(4)
        )
        encoded = event.to_eeprom_record()
        assert encoded.to_runtime_event().action_code == canonical


def test_lookup_table_shape_is_104_pairs_with_unique_record_keys():
    assert len(MACRO_KEY_CODE_PAIRS) == 104
    keys = [key for key, _ in MACRO_KEY_CODE_PAIRS]
    assert len(set(keys)) == 104
    assert [action for key, action in MACRO_KEY_CODE_PAIRS].count(0x0D) == 2


def test_kind_one_mapping_is_not_bijective_for_duplicate_runtime_code():
    # The ordered driver table contains both 0x28 -> 0x0D and 0x58 -> 0x0D.
    # Inverse lookup scans from the beginning and therefore chooses 0x28.
    for key in (0x28, 0x58):
        event = MacroEventRecord(bytes((0x41, key, 0, 0, 0))).to_runtime_event()
        assert event.action_code == 0x0D
        encoded = event.to_eeprom_record()
        assert encoded.action_byte == 0x28


def test_kind_one_mapping_uses_direct_class_precedence_for_e0_to_e7():
    # These eight entries exist in the pair table, but their runtime action
    # codes are classified directly by the inverse converter and canonicalize
    # to kind 0 instead of returning to their original kind-1 representation.
    expected = (0xA2, 0xA0, 0xA4, 0x5B, 0xA3, 0xA1, 0xA5, 0x5C)
    for key, runtime_action in zip(range(0xE0, 0xE8), expected, strict=True):
        event = MacroEventRecord(bytes((0x41, key, 0, 0, 0))).to_runtime_event()
        assert event.action_code == runtime_action
        encoded = event.to_eeprom_record()
        assert encoded.kind == 0
        expected_action_byte = (0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x08)[key - 0xE0]
        assert encoded.action_byte == expected_action_byte
        canonical_action = 0x5B if runtime_action == 0x5C else runtime_action
        assert encoded.to_runtime_event().action_code == canonical_action


def test_macro_record_state_selector_maps_to_runtime_alternate_state():
    first = MacroEventRecord(bytes((0x41, 0x29, 0, 0, 1))).to_runtime_event()
    second = MacroEventRecord(bytes((0x81, 0x29, 0, 0, 1))).to_runtime_event()
    assert first.flags == 0
    assert second.flags == 1
    assert first.parameter == second.parameter == 1


def test_invalid_state_selector_follows_zero_initialized_driver_default():
    # The original code logs unexpected selectors but leaves the zeroed
    # runtime flags field unchanged.
    record = MacroEventRecord(bytes((0x01, 0x29, 0, 0, 0)))
    assert record.to_runtime_event().flags == 0


def test_non_special_record_parameter_is_big_endian_and_extension_is_ignored():
    a = MacroEventRecord(bytes.fromhex("41 29 00 12 34"))
    b = MacroEventRecord(bytes.fromhex("41 29 FE 12 34"))
    assert a.to_runtime_event().data == b.to_runtime_event().data
    assert a.to_runtime_event().parameter == 0x1234


def test_special_kind_five_preserves_little_endian_code_and_sets_flag_two():
    record = MacroEventRecord(bytes.fromhex("85 34 12 12 34"))
    event = record.to_runtime_event()
    assert event.action_code == 0x1234
    assert event.flags == 0x0002
    assert event.parameter == 0x1234

    inverse = event.to_eeprom_record()
    assert inverse.data == bytes.fromhex("05 34 12 12 34")


def test_runtime_event_parameter_serialization_uses_low_sixteen_bits():
    event = MacroRuntimeEvent(
        (0xA2).to_bytes(2, "little")
        + b"\x00\x00"
        + (0x12345678).to_bytes(4, "little")
    )
    assert event.to_eeprom_record().parameter_bytes == bytes.fromhex("56 78")


def test_kind_four_rejects_unsupported_one_hot_value():
    with pytest.raises(ValueError, match="unsupported macro record"):
        MacroEventRecord(bytes((0x44, 0x18, 0, 0, 0))).to_runtime_event()


def test_kind_zero_rejects_non_one_hot_or_unknown_value():
    with pytest.raises(ValueError, match="unsupported macro record"):
        MacroEventRecord(bytes((0x40, 0x03, 0, 0, 0))).to_runtime_event()


def test_unknown_kind_is_not_guessed():
    with pytest.raises(ValueError, match="unsupported macro record"):
        MacroEventRecord(bytes((0x42, 0x01, 0, 0, 0))).to_runtime_event()


def test_unknown_runtime_action_is_not_encoded_as_fake_mapping():
    event = MacroRuntimeEvent(b"\x34\x12\x00\x00\x00\x00\x00\x00")
    with pytest.raises(ValueError, match="unsupported runtime macro action"):
        event.to_eeprom_record()


def test_runtime_conversion_method_matches_explicit_decoder():
    record = MacroEventRecord(bytes.fromhex("41 29 00 AB CD"))
    runtime = record.to_runtime_event()
    assert runtime == decode_macro_event_record(record)
    assert runtime.to_eeprom_record().to_runtime_event() == runtime
