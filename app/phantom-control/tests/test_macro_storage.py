import pytest

from phantom_control.protocol.eeprom import (
    EepromReadRequest,
    parse_eeprom_read_response,
)
from phantom_control.protocol.macro_storage import (
    COMBO_KEY_DATA_LENGTH,
    COMBO_KEY_SLOT_STRIDE,
    KEY_SLOT_COUNT,
    MACRO_BODY_LENGTH,
    MACRO_HEADER_LENGTH,
    MACRO_DRIVER_MAX_RECORD_COUNT,
    MACRO_MAX_RECORDS_BY_BUFFER,
    MACRO_RECORD_SIZE,
    MacroEventRecord,
    MacroRuntimeEvent,
    MACRO_SLOT_STRIDE,
    ComboKeyDataSlot,
    MacroHeaderMarker,
    MacroProgram,
    MacroSlot,
    MacroSlotHeader,
    build_chunked_eeprom_read_requests,
    combo_key_slot_address,
    combo_key_slot_read_requests,
    is_macro_hardware_code,
    macro_body_read_requests,
    macro_header_read_requests,
    macro_slot_address,
)
from phantom_control.protocol.reports import calculate_checksum


def _make_response(address: int, data: bytes):
    if not 1 <= len(data) <= 10:
        raise ValueError("test fixture chunks must be 1..10 bytes")
    report = bytearray(17)
    report[0] = 0x09
    report[1] = 0x08
    report[2] = 0
    report[3:5] = address.to_bytes(2, "big")
    report[5] = len(data)
    report[6 : 6 + len(data)] = data
    report[16] = calculate_checksum(bytes(report[:16]))
    return parse_eeprom_read_response(bytes(report))


def _responses(address: int, data: bytes):
    result = []
    offset = 0
    while offset < len(data):
        chunk = data[offset : offset + 10]
        result.append(_make_response(address + offset, chunk))
        offset += len(chunk)
    return tuple(result)


def test_combo_key_slot_geometry_matches_loader_loop():
    assert KEY_SLOT_COUNT == 16
    assert COMBO_KEY_DATA_LENGTH == 0x14
    assert COMBO_KEY_SLOT_STRIDE == 0x20
    assert combo_key_slot_address(0) == 0x0100
    assert combo_key_slot_address(15) == 0x02E0


def test_combo_key_slot_reads_only_first_twenty_bytes():
    requests = combo_key_slot_read_requests(0)
    assert [(item.address, item.length) for item in requests] == [
        (0x0100, 10),
        (0x010A, 10),
    ]

    data = bytes(range(20))
    slot = ComboKeyDataSlot.from_responses(0, _responses(0x0100, data))
    assert slot.data == data
    assert slot.unread_tail_address == 0x0114
    assert slot.unread_tail_length == 12


def test_last_combo_key_slot_does_not_cross_its_stride():
    requests = combo_key_slot_read_requests(15)
    assert [(item.address, item.length) for item in requests] == [
        (0x02E0, 10),
        (0x02EA, 10),
    ]
    assert requests[-1].address + requests[-1].length == 0x02F4


@pytest.mark.parametrize("slot_index", [-1, 16, 256])
def test_reject_out_of_range_macro_and_combo_slot_index(slot_index):
    with pytest.raises(ValueError, match="slot_index"):
        combo_key_slot_address(slot_index)
    with pytest.raises(ValueError, match="slot_index"):
        macro_slot_address(slot_index)


def test_generic_chunk_builder_uses_ten_byte_maximum():
    requests = build_chunked_eeprom_read_requests(0x2000, 23)
    assert [(item.address, item.length) for item in requests] == [
        (0x2000, 10),
        (0x200A, 10),
        (0x2014, 3),
    ]


def test_macro_slot_header_and_body_addresses():
    assert macro_slot_address(0) == 0x0301
    assert macro_slot_address(15) == 0x1981

    first_header = macro_header_read_requests(0)
    assert [(item.address, item.length) for item in first_header] == [
        (0x0301, 10),
        (0x030B, 10),
        (0x0315, 10),
    ]

    last_header = macro_header_read_requests(15)
    assert [(item.address, item.length) for item in last_header] == [
        (0x1981, 10),
        (0x198B, 10),
        (0x1995, 10),
    ]


def test_macro_body_read_spans_353_bytes_in_chunks_of_ten():
    requests = macro_body_read_requests(0)
    assert len(requests) == 36
    assert requests[0] == EepromReadRequest(0x031F, 10)
    assert requests[-1] == EepromReadRequest(0x047D, 3)
    assert sum(item.length for item in requests) == MACRO_BODY_LENGTH

    last_slot = macro_body_read_requests(15)
    assert last_slot[0] == EepromReadRequest(0x199F, 10)
    assert last_slot[-1] == EepromReadRequest(0x1AFD, 3)
    assert last_slot[-1].address + last_slot[-1].length == 0x1B00


def test_macro_header_marker_records_callback_prefix_without_guessing_semantics():
    zero = MacroSlotHeader.from_bytes(bytes(10))
    ff = MacroSlotHeader.from_bytes(bytes([0xFF, 0xFF]) + bytes(8))
    other = MacroSlotHeader.from_bytes(bytes.fromhex("01 00") + bytes(28))

    assert zero.marker is MacroHeaderMarker.ZERO_PREFIX
    assert ff.marker is MacroHeaderMarker.FF_PREFIX
    assert other.marker is MacroHeaderMarker.OTHER
    assert not zero.fully_read
    assert not ff.fully_read
    assert other.fully_read
    # Marker values are descriptive only; none is declared "empty".




def test_macro_header_marker_causes_driver_short_circuit_after_first_chunk():
    header = MacroSlotHeader.from_bytes(bytes(10))
    assert header.marker is MacroHeaderMarker.ZERO_PREFIX
    assert header.fully_read is False

    slot = MacroSlot.from_responses(
        0,
        header_responses=(_make_response(0x0301, bytes(10)),),
        body_responses=(_make_response(0x031F, bytes(10)),),
    )
    assert slot.header.data == bytes(10)
    assert slot.header.fully_read is False


def test_macro_header_rejects_more_chunks_after_short_circuit_marker():
    responses = _responses(0x0301, bytes(30))
    with pytest.raises(ValueError, match="stop after marker chunk"):
        MacroSlot.from_responses(
            0,
            header_responses=responses,
            body_responses=_responses(0x031F, bytes(MACRO_BODY_LENGTH)),
        )


def test_macro_program_parses_count_and_raw_five_byte_records():
    body = bytearray(MACRO_BODY_LENGTH)
    body[0] = 2
    body[1:6] = bytes.fromhex("01 02 03 04 05")
    body[6:11] = bytes.fromhex("10 20 30 40 50")

    program = MacroProgram.from_bytes(bytes(body))
    assert program.declared_record_count == 2
    assert len(program.records) == 2
    assert [record.data for record in program.records] == [
        bytes.fromhex("01 02 03 04 05"),
        bytes.fromhex("10 20 30 40 50"),
    ]
    assert len(program.trailing_data) == MACRO_BODY_LENGTH - 11
    assert program.raw == bytes(body)


def test_macro_program_converts_all_supported_records_to_runtime_events():
    body = bytearray(MACRO_BODY_LENGTH)
    body[0] = 3
    body[1:6] = bytes.fromhex("40 01 00 12 34")  # kind 0 -> A2
    body[6:11] = bytes.fromhex("41 29 00 00 64")  # kind 1 -> 1B
    body[11:16] = bytes.fromhex("44 10 00 00 C8")  # kind 4 -> F3

    program = MacroProgram.from_bytes(bytes(body))
    events = program.to_runtime_events()

    assert tuple(event.action_code for event in events) == (0xA2, 0x1B, 0xF3)
    assert tuple(event.parameter for event in events) == (0x1234, 0x64, 0xC8)


def test_macro_program_conversion_propagates_unknown_action():
    body = bytearray(MACRO_BODY_LENGTH)
    body[0] = 1
    body[1:6] = bytes.fromhex("42 01 00 00 00")
    program = MacroProgram.from_bytes(bytes(body))

    with pytest.raises(ValueError, match="unsupported macro record"):
        program.to_runtime_events()


def test_macro_program_accepts_maximum_records_from_body_capacity():
    assert MACRO_MAX_RECORDS_BY_BUFFER == 70
    assert MACRO_DRIVER_MAX_RECORD_COUNT == 70
    body = bytes([MACRO_MAX_RECORDS_BY_BUFFER]) + bytes(
        MACRO_MAX_RECORDS_BY_BUFFER * MACRO_RECORD_SIZE
    ) + b"\xA5\x5A"
    program = MacroProgram.from_bytes(body)
    assert len(program.records) == MACRO_MAX_RECORDS_BY_BUFFER == 70
    assert program.trailing_data == b"\xA5\x5A"


def test_macro_program_preserves_oversized_count_and_caps_to_buffer_capacity():
    body = bytes([71]) + bytes(MACRO_BODY_LENGTH - 1)
    program = MacroProgram.from_bytes(body)

    assert program.declared_record_count == 71
    assert len(program.records) == MACRO_MAX_RECORDS_BY_BUFFER == 70
    assert program.count_limited_by_buffer is True
    assert len(program.trailing_data) == 2
    assert program.raw == body


def test_macro_program_rejects_unexpected_partial_body_length():
    with pytest.raises(ValueError, match="either 10 or 353"):
        MacroProgram.from_bytes(bytes(MACRO_BODY_LENGTH - 1))


def test_macro_program_accepts_driver_zero_prefix_short_circuit():
    body_probe = bytes(10)
    program = MacroProgram.from_bytes(body_probe)

    assert program.short_circuited is True
    assert program.fully_read is False
    assert program.declared_record_count is None
    assert program.records == ()
    assert program.trailing_data == body_probe
    assert program.raw == body_probe


def test_macro_program_rejects_full_read_when_zero_prefix_callback_should_stop():
    with pytest.raises(ValueError, match="should have short-circuited"):
        MacroProgram.from_bytes(bytes(MACRO_BODY_LENGTH))


def test_macro_program_rejects_ten_byte_probe_without_zero_prefix():
    with pytest.raises(ValueError, match="requires a zero"):
        MacroProgram.from_bytes(b"\x01" + bytes(9))


def test_macro_event_record_decodes_confirmed_fields_and_special_code():
    record = MacroEventRecord(bytes.fromhex("85 34 12 12 34"))
    assert record.type_byte == 0x85
    assert record.kind == 5
    assert record.state_selector == 2
    assert record.preserved_middle_bits == 0
    assert record.action_byte == 0x34
    assert record.extension_byte == 0x12
    assert record.special_action_code == 0x1234
    assert record.parameter_bytes == bytes.fromhex("12 34")
    assert record.parameter == 0x1234


def test_kind_five_macro_record_maps_to_runtime_event_layout():
    record = MacroEventRecord(bytes.fromhex("05 34 12 12 34"))
    runtime = record.to_runtime_event()

    assert isinstance(runtime, MacroRuntimeEvent)
    assert runtime.data == bytes.fromhex("34 12 02 00 34 12 00 00")
    assert runtime.action_code == 0x1234
    assert runtime.flags == 0x0002
    assert runtime.is_special_action is True
    assert runtime.alternate_state is False
    assert runtime.parameter == 0x1234


def test_macro_kind_four_uses_recovered_lookup_table():
    record = MacroEventRecord(bytes.fromhex("44 10 00 12 34"))
    assert record.kind == 4
    assert record.state_selector == 1
    assert record.special_action_code is None
    assert record.parameter == 0x1234
    assert record.to_runtime_event().action_code == 0xF3


def test_macro_kind_four_unknown_action_remains_unsupported():
    record = MacroEventRecord(bytes.fromhex("44 1A 00 12 34"))
    with pytest.raises(ValueError, match="unsupported macro record"):
        record.to_runtime_event()


def test_runtime_macro_event_parses_eight_byte_in_memory_layout():
    event = MacroRuntimeEvent(bytes.fromhex("34 12 03 00 78 56 34 12"))
    assert event.action_code == 0x1234
    assert event.flags == 0x0003
    assert event.is_special_action is True
    assert event.alternate_state is True
    assert event.parameter == 0x12345678


def test_macro_slot_assembles_separate_header_and_body_reads():
    header = bytes.fromhex("01 02") + bytes(range(28))
    body = bytearray(MACRO_BODY_LENGTH)
    body[0] = 1
    body[1:6] = bytes.fromhex("AA BB CC DD EE")

    slot = MacroSlot.from_responses(
        3,
        header_responses=_responses(macro_slot_address(3), header),
        body_responses=_responses(macro_slot_address(3) + 0x1E, bytes(body)),
    )

    assert slot.slot_index == 3
    assert slot.address == 0x0301 + 3 * MACRO_SLOT_STRIDE
    assert slot.body_address == slot.address + 0x1E
    assert slot.header.data == header
    assert slot.header.marker is MacroHeaderMarker.OTHER
    assert slot.header.fully_read is True
    assert slot.program.declared_record_count == 1
    assert slot.program.records[0].data == bytes.fromhex("AA BB CC DD EE")
    assert slot.reserved_unread_byte_address == slot.address + 0x17F
    assert slot.reserved_unread_byte_length == 1


def test_macro_slot_assembles_short_circuited_header_and_body_probes():
    slot = MacroSlot.from_responses(
        0,
        header_responses=(_make_response(0x0301, bytes(10)),),
        body_responses=(_make_response(0x031F, bytes(10)),),
    )

    assert slot.header.fully_read is False
    assert slot.program.short_circuited is True
    assert slot.program.fully_read is False
    assert slot.reserved_unread_byte_address == 0x0480
    assert slot.reserved_unread_byte_length == 1


def test_macro_slot_rejects_noncontiguous_or_wrong_address_responses():
    header = bytes.fromhex("01 02") + bytes(28)
    responses = list(_responses(macro_slot_address(0), header))
    # Corrupt the second response's expected address by replacing it with a
    # valid response for a different EEPROM address.
    responses[1] = _make_response(0x030C, bytes(10))

    with pytest.raises(ValueError, match="expected chunk"):
        MacroSlot.from_responses(
            0,
            header_responses=responses,
            body_responses=_responses(0x031F, bytes(MACRO_BODY_LENGTH)),
        )


def test_macro_slot_rejects_failed_status_response():
    failed = bytearray(17)
    failed[0] = 0x09
    failed[1] = 0x08
    failed[2] = 0x01
    failed[3:5] = (0x0301).to_bytes(2, "big")
    failed[5] = 10
    failed[16] = calculate_checksum(bytes(failed[:16]))
    failed_response = parse_eeprom_read_response(bytes(failed))

    with pytest.raises(ValueError, match="status"):
        ComboKeyDataSlot.from_responses(
            0,
            (failed_response, _make_response(0x030B, bytes(10))),
        )


def test_macro_code_detection_uses_only_low_byte_06():
    assert is_macro_hardware_code(0x12345606)
    assert is_macro_hardware_code(0x00000006)
    assert not is_macro_hardware_code(0x12345605)
    assert not is_macro_hardware_code(0x12345607)


@pytest.mark.parametrize("value", [-1, 0x100000000])
def test_macro_code_detection_checks_u32_range(value):
    with pytest.raises(ValueError, match="32 bits"):
        is_macro_hardware_code(value)
