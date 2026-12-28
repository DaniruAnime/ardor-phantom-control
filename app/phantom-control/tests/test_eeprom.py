import pytest

from phantom_control.protocol.eeprom import (
    EEPROM_READ_COMMAND,
    EEPROM_WRITE_COMMAND,
    EepromReadRequest,
    EepromWriteAttempt,
    EepromWriteAttemptOutcome,
    EepromWriteChunkAssessment,
    EepromWriteChunkDisposition,
    EepromWriteRequest,
    build_eeprom_read_report,
    build_eeprom_write_plan,
    build_eeprom_write_report,
    compare_eeprom_write_readback,
    parse_eeprom_read_response,
    parse_eeprom_write_response,
)
from phantom_control.protocol.reports import calculate_checksum


def test_build_known_main_rgb_read_request():
    report = build_eeprom_read_report(0x00A0, 8)

    assert len(report) == 17
    assert report[:6] == bytes.fromhex("08 08 00 00 A0 08")
    assert report[6:16] == bytes(10)
    assert report[-1] == calculate_checksum(report[:-1])
    assert report[-1] == 0x9D



def test_build_main_rgb_write_report_matches_recovered_packet_layout():
    data = bytes.fromhex("00 FF 00 FF 03 FC 58")
    report = build_eeprom_write_report(0x00A0, data)

    assert len(report) == 17
    assert report == bytes.fromhex(
        "08 07 00 00 A0 07 00 FF 00 FF 03 FC 58 00 00 00 4A"
    )
    assert report[0] == 0x08
    assert report[1] == EEPROM_WRITE_COMMAND
    assert report[2] == 0x00
    assert report[3:5] == bytes.fromhex("00 A0")
    assert report[5] == len(data)
    assert report[6:13] == data
    assert report[13:16] == bytes(3)
    assert report[16] == calculate_checksum(report[:16])
    assert sum(report) & 0xFF == 0x55


def test_write_request_is_immutable_and_accepts_bytes_like_data():
    source = bytearray.fromhex("AA BB CC")
    request = EepromWriteRequest(0x1234, source)
    source[0] = 0x00

    assert request.data == bytes.fromhex("AA BB CC")
    assert request.length == 3


def test_write_plan_splits_data_into_ten_byte_chunks():
    data = bytes(range(22))
    chunks = build_eeprom_write_plan(0x00A0, data)

    assert [(item.address, item.data) for item in chunks] == [
        (0x00A0, data[:10]),
        (0x00AA, data[10:20]),
        (0x00B4, data[20:]),
    ]
    assert all(1 <= item.length <= 10 for item in chunks)


def test_write_plan_supports_smaller_caller_selected_chunks():
    chunks = build_eeprom_write_plan(0x0010, bytes(range(7)), max_chunk_size=4)

    assert [(item.address, item.data) for item in chunks] == [
        (0x0010, bytes.fromhex("00 01 02 03")),
        (0x0014, bytes.fromhex("04 05 06")),
    ]


def test_write_plan_rejects_chunk_sizes_above_payload_capacity():
    with pytest.raises(ValueError, match="max_chunk_size"):
        build_eeprom_write_plan(0, b"\x01", max_chunk_size=11)


def test_write_request_rejects_empty_or_oversized_data():
    with pytest.raises(ValueError, match="1..10"):
        EepromWriteRequest(0x0000, b"")
    with pytest.raises(ValueError, match="1..10"):
        EepromWriteRequest(0x0000, bytes(11))


def test_write_request_rejects_invalid_address_and_address_wrap():
    with pytest.raises(ValueError, match="address"):
        EepromWriteRequest(0x10000, b"\x01")
    with pytest.raises(ValueError, match="exceed"):
        EepromWriteRequest(0xFFFF, b"\x01\x02")


def test_write_plan_rejects_empty_payload_and_address_wrap():
    with pytest.raises(ValueError, match="empty"):
        build_eeprom_write_plan(0, b"")
    with pytest.raises(ValueError, match="exceed"):
        build_eeprom_write_plan(0xFFFE, b"\x01\x02\x03")


def test_write_builder_requires_bytes_like_payload():
    with pytest.raises(TypeError, match="bytes-like"):
        build_eeprom_write_report(0x0000, "not bytes")  # type: ignore[arg-type]


def _make_input_report(command_id: int, payload: bytes) -> bytes:
    assert len(payload) == 14
    report = bytearray((0x09, command_id))
    report.extend(payload)
    report.append(calculate_checksum(bytes(report)))
    return bytes(report)


def _make_eeprom_read_response(
    address: int,
    data: bytes,
    *,
    status: int = 0,
) -> bytes:
    assert 1 <= len(data) <= 10
    payload = bytearray((status,))
    payload.extend(address.to_bytes(2, "big"))
    payload.append(len(data))
    payload.extend(data)
    payload.extend(bytes(10 - len(data)))
    return _make_input_report(EEPROM_READ_COMMAND, bytes(payload))


def test_parse_eeprom_write_success_response_preserves_unknown_payload():
    unknown_tail = bytes.fromhex("10 20 30 40 50 60 70 80 90 A0 B0 C0 D0")
    report = _make_input_report(EEPROM_WRITE_COMMAND, bytes((0x00,)) + unknown_tail)

    response = parse_eeprom_write_response(report)

    assert response.status == 0
    assert response.succeeded is True
    assert response.uninterpreted_payload == unknown_tail
    assert response.checksum == report[-1]
    assert response.vendor_response.command_id == EEPROM_WRITE_COMMAND


def test_parse_eeprom_write_nonzero_status_is_failure():
    report = _make_input_report(EEPROM_WRITE_COMMAND, bytes((0x02,)) + bytes(13))

    response = parse_eeprom_write_response(report)

    assert response.status == 0x02
    assert response.succeeded is False
    assert response.uninterpreted_payload == bytes(13)


def test_parse_eeprom_write_rejects_wrong_command():
    report = _make_input_report(EEPROM_READ_COMMAND, bytes(14))

    with pytest.raises(ValueError, match="write response command"):
        parse_eeprom_write_response(report)


def test_parse_eeprom_write_rejects_invalid_checksum():
    report = bytearray(_make_input_report(EEPROM_WRITE_COMMAND, bytes(14)))
    report[-1] ^= 0x01

    with pytest.raises(ValueError, match="checksum"):
        parse_eeprom_write_response(bytes(report))


def test_compare_write_request_with_covering_eeprom_readback():
    readback = parse_eeprom_read_response(MAIN_RGB_EEPROM_RESPONSE)
    request = EepromWriteRequest(0x00A0, readback.data[:7])

    comparison = compare_eeprom_write_readback(request, readback)

    assert comparison.address == 0x00A0
    assert comparison.expected == readback.data[:7]
    assert comparison.actual == readback.data[:7]
    assert comparison.matches is True
    assert comparison.first_mismatch_address is None


def test_compare_main_rgb_write_to_live_profile_block_snapshot():
    # The eight data bytes are from the user's live EEPROM capture at 0x00A0.
    # Only the outer Input Report wrapper is synthesized for this offline test.
    captured_main_rgb = bytes.fromhex("00 FF 00 FF 03 FC 58 00")
    readback = parse_eeprom_read_response(
        _make_eeprom_read_response(0x00A0, captured_main_rgb)
    )
    request = EepromWriteRequest(0x00A0, captured_main_rgb[:7])

    comparison = compare_eeprom_write_readback(request, readback)

    assert comparison.matches is True
    assert comparison.expected == bytes.fromhex("00 FF 00 FF 03 FC 58")
    assert comparison.actual == comparison.expected


def test_compare_main_rgb_readback_from_two_canonical_chunks():
    expected = bytes.fromhex("00 FF 00 FF 03 FC 58")
    # Match the exact canonical plan chunks: 0x009C + 10 and 0x00A6 + 2.
    # The first four bytes belong to the tail of KeyMatrix; the six following
    # bytes are the first six bytes of Main RGB.
    first = parse_eeprom_read_response(
        _make_eeprom_read_response(
            0x009C,
            bytes.fromhex("00 00 00 55") + expected[:6],
        )
    )
    second = parse_eeprom_read_response(
        _make_eeprom_read_response(0x00A6, bytes.fromhex("58 00"))
    )
    request = EepromWriteRequest(0x00A0, expected)

    comparison = compare_eeprom_write_readback(request, (first, second))

    assert comparison.matches is True
    assert comparison.actual == expected
    assert comparison.first_mismatch_address is None


def test_multi_chunk_readback_rejects_a_gap():
    expected = bytes.fromhex("00 FF 00 FF 03 FC 58")
    first = parse_eeprom_read_response(
        _make_eeprom_read_response(0x00A0, expected[:5])
    )
    last = parse_eeprom_read_response(
        _make_eeprom_read_response(0x00A6, b"\x58")
    )
    request = EepromWriteRequest(0x00A0, expected)

    with pytest.raises(ValueError, match="first missing address is 0x00A5"):
        compare_eeprom_write_readback(request, (first, last))


def test_multi_chunk_readback_rejects_conflicting_overlap():
    expected = bytes.fromhex("00 FF 00 FF 03 FC 58")
    first = parse_eeprom_read_response(
        _make_eeprom_read_response(0x00A0, expected[:6])
    )
    conflicting = parse_eeprom_read_response(
        _make_eeprom_read_response(0x00A5, b"\x00\x58")
    )
    request = EepromWriteRequest(0x00A0, expected)

    with pytest.raises(ValueError, match="conflicting.*0x00A5"):
        compare_eeprom_write_readback(request, (first, conflicting))


def test_compare_write_readback_handles_a_covering_range_with_prefix():
    expected = bytes.fromhex("00 FF 00 FF 03 FC 58")
    readback = parse_eeprom_read_response(
        _make_eeprom_read_response(0x009F, b"\xA5" + expected)
    )
    request = EepromWriteRequest(0x00A0, expected)

    comparison = compare_eeprom_write_readback(request, readback)

    assert comparison.matches is True
    assert comparison.actual == expected


def test_compare_write_readback_reports_first_mismatch_address():
    readback = parse_eeprom_read_response(MAIN_RGB_EEPROM_RESPONSE)
    expected = bytearray(readback.data[:7])
    expected[3] ^= 0xFF
    request = EepromWriteRequest(0x00A0, bytes(expected))

    comparison = compare_eeprom_write_readback(request, readback)

    assert comparison.matches is False
    assert comparison.first_mismatch_address == 0x00A3


def test_compare_write_readback_rejects_nonzero_read_status():
    report = bytearray(MAIN_RGB_EEPROM_RESPONSE)
    report[2] = 0x01
    report[-1] = calculate_checksum(bytes(report[:-1]))
    readback = parse_eeprom_read_response(bytes(report))
    request = EepromWriteRequest(0x00A0, readback.data[:7])

    with pytest.raises(ValueError, match="read-back failed"):
        compare_eeprom_write_readback(request, readback)


def test_compare_write_readback_rejects_uncovered_range():
    report = bytearray(MAIN_RGB_EEPROM_RESPONSE)
    report[3:5] = bytes.fromhex("00 A1")
    report[5] = 7
    report[6:13] = bytes.fromhex("88 39 EF FF 32 72 00")
    report[13:16] = bytes(3)
    report[-1] = calculate_checksum(bytes(report[:-1]))
    readback = parse_eeprom_read_response(bytes(report))
    request = EepromWriteRequest(0x00A0, bytes.fromhex("02 88 39 EF FF 32 72"))

    with pytest.raises(ValueError, match="does not cover write range"):
        compare_eeprom_write_readback(request, readback)


def test_build_small_dpi_index_read_request():
    report = build_eeprom_read_report(0x0004, 2)

    assert report[:6] == bytes.fromhex("08 08 00 00 04 02")
    assert report[-1] == calculate_checksum(report[:-1])


def test_address_is_encoded_big_endian():
    report = build_eeprom_read_report(0x1234, 10)

    assert report[3:6] == bytes.fromhex("12 34 0A")


def test_request_has_expected_command_id():
    assert EEPROM_READ_COMMAND == 0x08
    assert EepromReadRequest(0x00A0, 8).to_feature_report()[1] == 0x08


@pytest.mark.parametrize("address", [-1, 0x10000])
def test_reject_invalid_address(address):
    with pytest.raises(ValueError, match="address"):
        EepromReadRequest(address, 1)


@pytest.mark.parametrize("length", [0, 11, 0x20, 0x100])
def test_reject_unverified_or_oversized_read_length(length):
    with pytest.raises(ValueError, match="length"):
        EepromReadRequest(0, length)


def test_reject_read_that_wraps_address_space():
    with pytest.raises(ValueError, match="exceed"):
        EepromReadRequest(0xFFFF, 2)


# 17-byte Input Report 0x09 captured during the earlier Main RGB EEPROM read.
# The driver reads 17 bytes; the previously transcribed 18-byte text had one
# additional zero byte and is not used as a fixture.
MAIN_RGB_EEPROM_RESPONSE = bytes.fromhex(
    "09 08 00 00 A0 08 02 88 39 EF FF 32 72 00 00 00 47"
)


def test_parse_main_rgb_eeprom_response():
    request = EepromReadRequest(address=0x00A0, length=8)
    response = parse_eeprom_read_response(
        MAIN_RGB_EEPROM_RESPONSE,
        request=request,
    )

    assert response.status == 0
    assert response.succeeded is True
    assert response.address == 0x00A0
    assert response.length == 8
    assert response.data == bytes.fromhex("02 88 39 EF FF 32 72 00")
    assert response.padding == bytes.fromhex("00 00")
    assert response.checksum == 0x47


def test_parse_eeprom_response_without_request_correlation():
    response = parse_eeprom_read_response(MAIN_RGB_EEPROM_RESPONSE)

    assert response.address == 0x00A0
    assert response.data[:4] == bytes.fromhex("02 88 39 EF")


def test_reject_eeprom_response_with_wrong_command_id():
    from phantom_control.protocol.reports import calculate_checksum

    report = bytearray(MAIN_RGB_EEPROM_RESPONSE)
    report[1] = 0x07
    report[-1] = calculate_checksum(bytes(report[:-1]))

    with pytest.raises(ValueError, match="command"):
        parse_eeprom_read_response(bytes(report))


def test_reject_eeprom_response_with_invalid_checksum():
    report = bytearray(MAIN_RGB_EEPROM_RESPONSE)
    report[-1] ^= 0x01

    with pytest.raises(ValueError, match="checksum"):
        parse_eeprom_read_response(bytes(report))


def test_reject_eeprom_response_with_address_mismatch():
    request = EepromReadRequest(address=0x0004, length=8)

    with pytest.raises(ValueError, match="address mismatch"):
        parse_eeprom_read_response(MAIN_RGB_EEPROM_RESPONSE, request=request)


def test_reject_eeprom_response_with_length_mismatch():
    request = EepromReadRequest(address=0x00A0, length=7)

    with pytest.raises(ValueError, match="length mismatch"):
        parse_eeprom_read_response(MAIN_RGB_EEPROM_RESPONSE, request=request)


def test_reject_eeprom_response_with_unsupported_length_field():
    from phantom_control.protocol.reports import calculate_checksum

    report = bytearray(MAIN_RGB_EEPROM_RESPONSE)
    report[5] = 11
    report[-1] = calculate_checksum(bytes(report[:-1]))

    with pytest.raises(ValueError, match="response length"):
        parse_eeprom_read_response(bytes(report))


def test_nonzero_eeprom_status_is_exposed_as_unsuccessful():
    report = bytearray(MAIN_RGB_EEPROM_RESPONSE)
    report[2] = 0x01
    report[-1] = calculate_checksum(bytes(report[:-1]))

    response = parse_eeprom_read_response(bytes(report))

    assert response.status == 0x01
    assert response.succeeded is False



def _write_ack(status: int = 0):
    return parse_eeprom_write_response(
        _make_input_report(EEPROM_WRITE_COMMAND, bytes((status,)) + bytes(13))
    )


def test_write_attempt_classifies_acknowledged_and_requires_readback():
    attempt = EepromWriteAttempt(True, _write_ack(0))
    assessment = EepromWriteChunkAssessment(
        EepromWriteRequest(0x00A0, b"\x01"), (attempt,)
    )

    assert attempt.outcome is EepromWriteAttemptOutcome.ACKNOWLEDGED
    assert assessment.disposition is EepromWriteChunkDisposition.ACKNOWLEDGED
    assert assessment.requires_readback is True


def test_write_attempt_classifies_feature_set_failure_separately():
    assessment = EepromWriteChunkAssessment(
        EepromWriteRequest(0x00A0, b"\x01"),
        (EepromWriteAttempt(False),),
    )

    assert assessment.attempts[0].outcome is EepromWriteAttemptOutcome.FEATURE_SET_FAILED
    assert assessment.disposition is EepromWriteChunkDisposition.FEATURE_SET_FAILED_ABORT


def test_write_attempt_ack_timeout_remains_retry_pending_until_limit():
    request = EepromWriteRequest(0x00A0, b"\x01")
    pending = EepromWriteChunkAssessment(
        request,
        (EepromWriteAttempt(True), EepromWriteAttempt(True)),
        ack_attempt_limit=3,
    )
    exhausted = EepromWriteChunkAssessment(
        request,
        (EepromWriteAttempt(True), EepromWriteAttempt(True), EepromWriteAttempt(True)),
        ack_attempt_limit=3,
    )

    assert pending.attempts[-1].outcome is EepromWriteAttemptOutcome.ACK_TIMEOUT
    assert pending.disposition is EepromWriteChunkDisposition.RETRY_PENDING
    assert exhausted.disposition is EepromWriteChunkDisposition.ACK_RETRIES_EXHAUSTED_CONTINUE


def test_nonzero_ack_retries_then_success_is_acknowledged():
    assessment = EepromWriteChunkAssessment(
        EepromWriteRequest(0x00A0, b"\x01"),
        (EepromWriteAttempt(True, _write_ack(2)), EepromWriteAttempt(True, _write_ack(0))),
        ack_attempt_limit=3,
    )

    assert assessment.attempts[0].outcome is EepromWriteAttemptOutcome.ACK_REJECTED
    assert assessment.disposition is EepromWriteChunkDisposition.ACKNOWLEDGED


def test_write_attempt_assessment_rejects_attempts_after_terminal_result():
    with pytest.raises(ValueError, match="cannot continue"):
        EepromWriteChunkAssessment(
            EepromWriteRequest(0x00A0, b"\x01"),
            (EepromWriteAttempt(True, _write_ack(0)), EepromWriteAttempt(True)),
        )


def test_write_attempt_assessment_rejects_more_attempts_than_limit():
    with pytest.raises(ValueError, match="exceeds"):
        EepromWriteChunkAssessment(
            EepromWriteRequest(0x00A0, b"\x01"),
            (EepromWriteAttempt(True), EepromWriteAttempt(True)),
            ack_attempt_limit=1,
        )
