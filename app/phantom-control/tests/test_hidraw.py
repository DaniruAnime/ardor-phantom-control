import struct
from pathlib import Path

import pytest

from phantom_control.device import HidrawDevice
from phantom_control.transport.hidraw import (
    HIDIOCGRAWINFO,
    HIDIOCGRDESCSIZE,
    HIDIOCGRDESC,
    HID_MAX_DESCRIPTOR_SIZE,
    HidrawTransport,
    _ioc,
    _IOC_READ,
    _IOC_WRITE,
    decode_raw_info,
    hidio_cgfeature_request,
    hidio_csfeature_request,
)


def test_hidraw_ioctl_request():
    expected = _ioc(
        _IOC_READ,
        "H",
        0x03,
        8,
    )

    assert HIDIOCGRAWINFO == expected


def test_decode_raw_info():
    raw = struct.pack(
        "=Ihh",
        0x0003,
        0x25A7,
        0xFA7B - 0x10000,
    )

    result = decode_raw_info(raw)

    assert result.bus_type == 0x0003
    assert result.vendor_id == 0x25A7
    assert result.product_id == 0xFA7B


def test_decode_raw_info_invalid_size():
    with pytest.raises(ValueError):
        decode_raw_info(b"\x00\x01")


def test_feature_ioctl_requests():
    direction = _IOC_READ | _IOC_WRITE

    assert hidio_csfeature_request(17) == _ioc(
        direction, "H", 0x06, 17
    )

    assert hidio_cgfeature_request(8) == _ioc(
        direction, "H", 0x07, 8
    )


def test_feature_ioctl_invalid_length():
    with pytest.raises(ValueError):
        hidio_csfeature_request(0)

    with pytest.raises(ValueError):
        hidio_cgfeature_request(0)


def make_transport() -> HidrawTransport:
    device = HidrawDevice(
        path=Path("/dev/hidraw4"),
        vendor_id=0x25A7,
        product_id=0xFA7B,
        interface_number=1,
        name="Compx 2.4G Dual Mode Mouse",
        sysfs_path=Path("/sys"),
        accessible=True,
    )

    transport = HidrawTransport(device)
    transport._fd = 123

    return transport


def test_eeprom_write_transport_method_is_not_exposed():
    transport = make_transport()

    assert not hasattr(transport, "send_eeprom_write_request")
    assert not hasattr(transport, "write_eeprom")


def test_raw_feature_report_transmission_is_disabled_even_for_check_psd(monkeypatch):
    transport = make_transport()

    def unexpected_ioctl(*args, **kwargs):
        raise AssertionError("raw CheckPsd report must not be transmitted")

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        unexpected_ioctl,
    )

    with pytest.raises(PermissionError, match="Raw Feature Reports are disabled"):
        transport.send_read_only_feature_report(bytes(17))


def test_typed_check_psd_request_is_sent_with_exact_report_and_checksum(monkeypatch):
    from phantom_control.protocol.check_psd import CheckPsdRequest

    transport = make_transport()
    request = CheckPsdRequest(bytes((1, 2, 50, 100)))
    captured = {}

    def fake_ioctl(fd, ioctl_request, payload, mutate):
        captured["fd"] = fd
        captured["ioctl"] = ioctl_request
        captured["report"] = bytes(payload)
        captured["mutate"] = mutate
        return 0

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        fake_ioctl,
    )

    assert transport.send_check_psd_request(request) == 0
    assert captured["fd"] == 123
    assert captured["ioctl"] == hidio_csfeature_request(17)
    assert captured["report"] == request.to_feature_report()
    assert captured["report"][1] == 0x01
    assert captured["report"][5] == 0x08
    assert captured["mutate"] is True


def test_typed_check_psd_rejects_invalid_request_type_without_ioctl(monkeypatch):
    transport = make_transport()

    def unexpected_ioctl(*args, **kwargs):
        raise AssertionError("invalid request must never reach ioctl")

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        unexpected_ioctl,
    )

    with pytest.raises(TypeError, match="CheckPsdRequest"):
        transport.send_check_psd_request(bytes(17))


@pytest.mark.parametrize("report", [
    b"",
    bytes([0x08, 0x09]) + bytes(15),
    bytes([0x08, 0x08]) + bytes(15),
    bytes([0x08, 0x01]) + bytes(15),
])
def test_raw_feature_report_transmission_is_disabled(monkeypatch, report):
    transport = make_transport()

    def unexpected_ioctl(*args, **kwargs):
        raise AssertionError("raw feature reports must never be accepted")

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        unexpected_ioctl,
    )

    with pytest.raises(PermissionError, match="Raw Feature Reports are disabled"):
        transport.send_read_only_feature_report(report)


def test_get_feature_report(monkeypatch):
    transport = make_transport()

    def fake_ioctl(fd, request, buffer, mutate):
        assert fd == 123
        assert request == hidio_cgfeature_request(8)
        assert buffer[0] == 0x06
        assert mutate is True

        buffer[:] = bytes.fromhex("06 01 02 03 04 05 06 07")

        return 8

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        fake_ioctl,
    )

    result = transport.get_feature_report(
        report_id=0x06,
        length=8,
    )

    assert result == bytes.fromhex("06 01 02 03 04 05 06 07")



def test_get_feature_report_rejects_unknown_report_id():
    transport = make_transport()

    with pytest.raises(ValueError, match="Unsupported Feature Report ID"):
        transport.get_feature_report(report_id=0x09, length=17)


def test_get_feature_report_rejects_wrong_report_length():
    transport = make_transport()

    with pytest.raises(ValueError, match="must be 17 bytes"):
        transport.get_feature_report(report_id=0x08, length=8)

def test_transport_rejects_input_interface():
    device = HidrawDevice(
        path=Path("/dev/hidraw3"),
        vendor_id=0x25A7,
        product_id=0xFA7B,
        interface_number=0,
        name="Compx 2.4G Dual Mode Mouse",
        sysfs_path=Path("/sys"),
        accessible=False,
    )

    with pytest.raises(ValueError):
        HidrawTransport(device)

def test_descriptor_ioctl_requests():
    assert HIDIOCGRDESCSIZE == _ioc(
        _IOC_READ, "H", 0x01, 4
    )

    assert HIDIOCGRDESC == _ioc(
        _IOC_READ,
        "H",
        0x02,
        4 + HID_MAX_DESCRIPTOR_SIZE,
    )

def test_get_report_descriptor(monkeypatch):
    transport = make_transport()

    expected = bytes.fromhex(
        "05 01 09 06 A1 01 C0"
    )

    def fake_ioctl(fd, request, buffer, mutate):
        assert fd == 123
        assert mutate is True

        if request == HIDIOCGRDESCSIZE:
            struct.pack_into("=I", buffer, 0, len(expected))
            return 0

        if request == HIDIOCGRDESC:
            buffer[4:4 + len(expected)] = expected
            return 0

        raise AssertionError(f"Unexpected ioctl: {request}")

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        fake_ioctl,
    )

    assert transport.get_report_descriptor() == expected


def test_get_report_descriptor_rejects_invalid_size(monkeypatch):
    transport = make_transport()

    def fake_ioctl(fd, request, buffer, mutate):
        struct.pack_into(
            "=I",
            buffer,
            0,
            HID_MAX_DESCRIPTOR_SIZE + 1,
        )
        return 0

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        fake_ioctl,
    )

    with pytest.raises(RuntimeError):
        transport.get_report_descriptor()


def test_send_eeprom_read_request_uses_typed_request_only(monkeypatch):
    from phantom_control.protocol.read_plan import build_eeprom_read_plan

    transport = make_transport()
    captured = {}
    request_object = build_eeprom_read_plan().requests[0]

    def fake_ioctl(fd, request, buffer, mutate):
        captured["fd"] = fd
        captured["ioctl"] = request
        captured["report"] = bytes(buffer)
        captured["mutate"] = mutate
        return 0

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        fake_ioctl,
    )

    assert transport.send_eeprom_read_request(request_object) == 0
    assert captured["fd"] == 123
    assert captured["ioctl"] == hidio_csfeature_request(17)
    assert captured["report"] == request_object.to_feature_report()
    assert captured["report"][1] == 0x08
    assert captured["mutate"] is True


def test_send_eeprom_read_request_rejects_undocumented_typed_range(monkeypatch):
    from phantom_control.protocol.eeprom import EepromReadRequest

    transport = make_transport()

    def unexpected_ioctl(*args, **kwargs):
        raise AssertionError("undocumented EEPROM ranges must be rejected")

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        unexpected_ioctl,
    )

    with pytest.raises(PermissionError, match="outside the documented"):
        transport.send_eeprom_read_request(EepromReadRequest(0x0200, 10))


def test_send_eeprom_read_request_rejects_raw_bytes_before_ioctl(monkeypatch):
    transport = make_transport()

    def unexpected_ioctl(*args, **kwargs):
        raise AssertionError("raw feature reports must not be accepted")

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        unexpected_ioctl,
    )

    with pytest.raises(TypeError, match="EepromReadRequest"):
        transport.send_eeprom_read_request(bytes(17))
