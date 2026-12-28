from pathlib import Path

import pytest

from phantom_control.device import (
    parse_hid_id,
    parse_uevent,
    find_phantom,
    read_interface_number,
    scan_hidraw,
)


def test_parse_hid_id():
    assert parse_hid_id("0003:000025A7:0000FA7B") == (
        0x25A7,
        0xFA7B,
    )


def test_parse_hid_id_invalid():
    with pytest.raises(ValueError):
        parse_hid_id("invalid")


def test_parse_uevent():
    result = parse_uevent(
        "DRIVER=hid-generic\n"
        "HID_ID=0003:000025A7:0000FA7B\n"
        "HID_NAME=Compx 2.4G Dual Mode Mouse\n"
    )

    assert result["DRIVER"] == "hid-generic"
    assert result["HID_NAME"] == "Compx 2.4G Dual Mode Mouse"


def test_read_interface_number(tmp_path: Path):
    usb_interface = tmp_path / "1-1:1.1"
    hid_device = usb_interface / "0003:25A7:FA7B.0001"

    hid_device.mkdir(parents=True)
    (usb_interface / "bInterfaceNumber").write_text("01")

    assert read_interface_number(hid_device) == 1


def test_read_interface_number_missing(tmp_path: Path):
    assert read_interface_number(tmp_path) is None


def test_supported_product_ids_include_original_driver_pid_and_pid2(monkeypatch):
    from phantom_control import device as device_module

    devices = [
        device_module.HidrawDevice(
            path=Path(f"/dev/hidraw{index}"),
            vendor_id=0x25A7,
            product_id=product_id,
            interface_number=1,
            name="Compx 2.4G Dual Mode Mouse",
            sysfs_path=Path("/sys"),
            accessible=True,
        )
        for index, product_id in enumerate((0xFA7B, 0xFA7C, 0x1234))
    ]
    monkeypatch.setattr(device_module, "scan_hidraw", lambda: devices)

    assert [item.product_id for item in find_phantom()] == [0xFA7B, 0xFA7C]
