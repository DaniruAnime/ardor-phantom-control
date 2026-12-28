from pathlib import Path

import pytest

from phantom_control.device import HidrawDevice
from phantom_control.protocol.check_psd import (
    CHECK_PSD_COMMAND,
    CheckPsdError,
    CheckPsdRequest,
    CheckPsdStatusError,
    CheckPsdTimeout,
    DeviceIdentity,
    parse_check_psd_response,
    query_device_identity,
)
from phantom_control.protocol.reports import (
    calculate_checksum,
    parse_vendor_response,
)
from phantom_control.transport.hidraw import HidrawInfo


CHECK_PSD_RESPONSE = bytes.fromhex(
    "09 01 00 00 00 08 5C 5B 58 77 "
    "2C 04 00 00 00 00 8D"
)


def make_response(*, status: int = 0, cid: int = 0x2C, mid: int = 0x04) -> bytes:
    report = bytearray(CHECK_PSD_RESPONSE)
    report[2] = status
    report[10] = cid
    report[11] = mid
    report[-1] = calculate_checksum(bytes(report[:-1]))
    return bytes(report)


def test_check_psd_command_id_is_read_only_driver_command():
    assert CHECK_PSD_COMMAND == 0x01


def test_build_check_psd_request_matches_driver_layout():
    request = CheckPsdRequest(bytes((1, 25, 50, 100)))
    report = request.to_feature_report()

    assert report == bytes.fromhex(
        "08 01 00 00 00 08 01 19 32 64 "
        "00 00 00 00 00 00 94"
    )
    assert len(report) == 17
    assert report[-1] == calculate_checksum(report[:-1])


def test_random_check_psd_nonce_matches_driver_value_range():
    for _ in range(100):
        request = CheckPsdRequest.create()
        assert len(request.nonce) == 4
        assert all(1 <= value <= 100 for value in request.nonce)


@pytest.mark.parametrize(
    "nonce",
    [b"", b"\x01\x02\x03", b"\x00\x01\x02\x03", b"\x01\x02\x03\x65"],
)
def test_reject_invalid_check_psd_nonce(nonce):
    with pytest.raises(ValueError):
        CheckPsdRequest(nonce)


def test_parse_check_psd_response_from_bytes():
    identity = parse_check_psd_response(CHECK_PSD_RESPONSE)

    assert isinstance(identity, DeviceIdentity)
    assert identity.status == 0x00
    assert identity.cid == 0x2C
    assert identity.mid == 0x04
    assert identity.response.command_id == 0x01


def test_parse_check_psd_response_from_vendor_response():
    response = parse_vendor_response(CHECK_PSD_RESPONSE)
    identity = parse_check_psd_response(response)

    assert identity.response is response
    assert identity.cid == 0x2C
    assert identity.mid == 0x04


def test_reject_wrong_check_psd_response_code():
    report = bytearray(CHECK_PSD_RESPONSE)
    report[1] = 0x02
    report[-1] = calculate_checksum(bytes(report[:-1]))

    with pytest.raises(ValueError, match="CheckPsd response code"):
        parse_check_psd_response(bytes(report))


def test_reject_short_check_psd_payload():
    from phantom_control.protocol.reports import VendorResponse

    response = VendorResponse(
        report_id=0x09,
        command_id=0x01,
        payload=b"\x00" * 9,
        checksum=0,
    )

    with pytest.raises(ValueError, match="too short"):
        parse_check_psd_response(response)


class FakeTransport:
    def __init__(self, reports, *, product_id: int = 0xFA7B, interface_number: int = 1):
        self.device = HidrawDevice(
            path=Path("/dev/hidraw4"),
            vendor_id=0x25A7,
            product_id=product_id,
            interface_number=interface_number,
            name="Compx 2.4G Dual Mode Mouse",
            sysfs_path=Path("/sys"),
            accessible=True,
        )
        self.info = HidrawInfo(bus_type=3, vendor_id=0x25A7, product_id=product_id)
        self.reports = list(reports)
        self.sent = []

    def send_check_psd_request(self, request):
        self.sent.append(request)
        return 0

    def read_input_report(self, timeout=1.0, max_length=64):
        if self.reports:
            return self.reports.pop(0)
        return None


def test_query_device_identity_sends_typed_request_and_skips_noise():
    notification = bytes.fromhex("09 0A 00 00 00 00 00 00 00 00 00 00 00 00 00 00 45")
    transport = FakeTransport([
        bytes.fromhex("02 00 00 00 00 00 00 00"),
        notification,
        CHECK_PSD_RESPONSE,
    ])

    identity = query_device_identity(transport, timeout=0.1)

    assert len(transport.sent) == 1
    assert isinstance(transport.sent[0], CheckPsdRequest)
    assert identity.cid == 0x2C
    assert identity.mid == 0x04


def test_query_device_identity_accepts_secondary_pid():
    transport = FakeTransport([CHECK_PSD_RESPONSE], product_id=0xFA7C)
    identity = query_device_identity(transport, timeout=0.1)
    assert identity.cid == 0x2C


@pytest.mark.parametrize(
    "transport",
    [
        FakeTransport([], product_id=0x1234),
        FakeTransport([], interface_number=0),
    ],
)
def test_query_device_identity_rejects_unverified_device(transport):
    with pytest.raises(CheckPsdError):
        query_device_identity(transport, timeout=0.01)
    assert transport.sent == []


def test_query_device_identity_rejects_mismatched_open_identity():
    transport = FakeTransport([CHECK_PSD_RESPONSE])
    transport.info = HidrawInfo(bus_type=3, vendor_id=0x25A7, product_id=0xFA7C)

    with pytest.raises(CheckPsdError, match="unexpected VID/PID"):
        query_device_identity(transport, timeout=0.1)
    assert transport.sent == []


def test_query_device_identity_rejects_nonzero_status():
    transport = FakeTransport([make_response(status=2)])

    with pytest.raises(CheckPsdStatusError, match="status 0x02"):
        query_device_identity(transport, timeout=0.1)


def test_query_device_identity_times_out_without_response():
    transport = FakeTransport([])

    with pytest.raises(CheckPsdTimeout):
        query_device_identity(transport, timeout=0.01)


def test_query_device_identity_rejects_nonpositive_timeout():
    with pytest.raises(ValueError, match="finite positive"):
        query_device_identity(FakeTransport([]), timeout=0)
