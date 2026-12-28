from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path


PHANTOM_VENDOR_ID = 0x25A7
PHANTOM_PRODUCT_ID = 0xFA7B
# Both IDs are listed by the bundled original driver's Cfg.ini (PID/PID2).
# The transport still requires the dedicated IF01 control interface and
# verifies the opened HID identity before sending any typed report.
PHANTOM_SECONDARY_PRODUCT_ID = 0xFA7C
PHANTOM_PRODUCT_IDS = frozenset({
    PHANTOM_PRODUCT_ID,
    PHANTOM_SECONDARY_PRODUCT_ID,
})


@dataclass(frozen=True, slots=True)
class HidrawDevice:
    path: Path
    vendor_id: int
    product_id: int
    interface_number: int | None
    name: str
    sysfs_path: Path
    accessible: bool


def parse_hid_id(value: str) -> tuple[int, int]:
    """Extract VID and PID from Linux HID_ID."""
    parts = value.strip().split(":")

    if len(parts) != 3:
        raise ValueError(f"Invalid HID_ID: {value!r}")

    return int(parts[1], 16), int(parts[2], 16)


def parse_uevent(content: str) -> dict[str, str]:
    """Parse key-value pairs from a sysfs uevent file."""
    result: dict[str, str] = {}

    for line in content.splitlines():
        key, separator, value = line.partition("=")

        if separator:
            result[key] = value

    return result


def read_interface_number(device_path: Path) -> int | None:
    """Find USB bInterfaceNumber in the sysfs ancestor hierarchy."""
    for directory in (device_path, *device_path.parents):
        attribute = directory / "bInterfaceNumber"

        try:
            value = attribute.read_text(encoding="ascii").strip()
        except OSError:
            continue

        try:
            return int(value, 16)
        except ValueError:
            continue

    return None


def scan_hidraw(
    sysfs_root: Path = Path("/sys/class/hidraw"),
    dev_root: Path = Path("/dev"),
) -> list[HidrawDevice]:
    """Discover HID raw devices through sysfs without opening them."""
    devices: list[HidrawDevice] = []

    if not sysfs_root.is_dir():
        return devices

    for entry in sorted(sysfs_root.glob("hidraw*")):
        node = dev_root / entry.name

        try:
            device_sysfs = (entry / "device").resolve(strict=True)
            uevent_path = device_sysfs / "uevent"
            metadata = parse_uevent(
                uevent_path.read_text(encoding="utf-8")
            )

            vendor_id, product_id = parse_hid_id(metadata["HID_ID"])

        except (OSError, KeyError, ValueError):
            continue

        devices.append(
            HidrawDevice(
                path=node,
                vendor_id=vendor_id,
                product_id=product_id,
                interface_number=read_interface_number(device_sysfs),
                name=metadata.get("HID_NAME", "Unknown HID device"),
                sysfs_path=device_sysfs,
                accessible=os.access(node, os.R_OK | os.W_OK),
            )
        )

    return devices


def find_phantom() -> list[HidrawDevice]:
    """Return all HID interfaces belonging to Phantom PRO."""
    return [
        device
        for device in scan_hidraw()
        if device.vendor_id == PHANTOM_VENDOR_ID
        and device.product_id in PHANTOM_PRODUCT_IDS
    ]
