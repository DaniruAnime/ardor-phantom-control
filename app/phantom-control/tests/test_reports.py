import pytest

from phantom_control.protocol.reports import (
    INPUT_REPORT_LENGTHS,
    FEATURE_REPORT_LENGTHS,
    calculate_checksum,
    parse_vendor_response,
)


CHECK_PSD_RESPONSE = bytes.fromhex(
    "09 01 00 00 00 08 5C 5B 58 77 "
    "2C 04 00 00 00 00 8D"
)


def test_report_lengths():
    assert INPUT_REPORT_LENGTHS == {
        0x02: 8,
        0x09: 17,
    }

    assert FEATURE_REPORT_LENGTHS == {
        0x06: 8,
        0x08: 17,
    }


def test_calculate_checksum():
    assert calculate_checksum(
        CHECK_PSD_RESPONSE[:-1]
    ) == 0x8D


def test_parse_check_psd_response():
    response = parse_vendor_response(
        CHECK_PSD_RESPONSE
    )

    assert response.report_id == 0x09
    assert response.command_id == 0x01
    assert response.checksum == 0x8D

    assert response.payload == bytes.fromhex(
        "00 00 00 08 5C 5B 58 77 "
        "2C 04 00 00 00 00"
    )


def test_reject_invalid_checksum():
    invalid = bytearray(CHECK_PSD_RESPONSE)
    invalid[-1] ^= 0x01

    with pytest.raises(ValueError, match="checksum"):
        parse_vendor_response(bytes(invalid))


def test_reject_invalid_report_id():
    invalid = bytes([0x02]) + CHECK_PSD_RESPONSE[1:]

    with pytest.raises(ValueError, match="Report ID"):
        parse_vendor_response(invalid)


def test_reject_invalid_length():
    with pytest.raises(ValueError, match="length"):
        parse_vendor_response(CHECK_PSD_RESPONSE[:-1])
