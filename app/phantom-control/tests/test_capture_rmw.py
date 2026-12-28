from __future__ import annotations

import json
import os
from pathlib import Path
from typing import Any

import pytest

from phantom_control.protocol.lighting_draft import (
    LightingSettingsDraft,
    build_main_rgb_read_modify_write_plan,
)
from phantom_control.protocol.profiles import (
    MainRgbMode,
    MainRgbProfile,
    calculate_eeprom_checksum,
)


@pytest.fixture(scope="module")
def captured_main_rgb() -> tuple[dict[str, Any], MainRgbProfile]:
    """Load a real profile-inspect JSON capture without depending on a local path.

    Set PHANTOM_CAPTURE_JSON to the capture path when running this opt-in test.
    The capture contains assembled EEPROM regions, not the original HID reports.
    """
    configured_path = os.environ.get("PHANTOM_CAPTURE_JSON")
    if not configured_path:
        pytest.skip("set PHANTOM_CAPTURE_JSON to an EEPROM profile capture")

    path = Path(configured_path).expanduser()
    if not path.is_file():
        pytest.fail(f"EEPROM profile capture does not exist: {path}")

    try:
        payload = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        pytest.fail(f"could not load EEPROM profile capture {path}: {exc}")

    if not isinstance(payload, dict):
        pytest.fail("EEPROM profile capture root must be a JSON object")
    if payload.get("format") != "phantom-control-device-profile":
        pytest.fail("unsupported EEPROM profile capture format")

    device = payload.get("device")
    if not isinstance(device, dict):
        pytest.fail("EEPROM profile capture has no device object")
    if device.get("model") != "ARDOR GAMING Phantom PRO":
        pytest.fail("capture is not an ARDOR GAMING Phantom PRO profile")
    if device.get("vid", "").upper() != "0X25A7":
        pytest.fail("capture has an unexpected USB vendor ID")

    regions = payload.get("regions")
    if not isinstance(regions, dict) or not isinstance(regions.get("main_rgb"), dict):
        pytest.fail("capture does not contain regions.main_rgb")
    region = regions["main_rgb"]

    try:
        address = int(region["address"], 0)
        length = int(region["length"])
        raw = bytes.fromhex(region["data_hex"])
    except (KeyError, TypeError, ValueError) as exc:
        pytest.fail(f"invalid Main RGB region in capture: {exc}")

    if address != 0x00A0:
        pytest.fail(f"Main RGB region starts at 0x{address:04X}, expected 0x00A0")
    if length != 8 or len(raw) != 8:
        pytest.fail("Main RGB capture region must contain exactly 8 bytes")

    decoded_regions = payload.get("decoded")
    decoded_main = decoded_regions.get("main_rgb") if isinstance(decoded_regions, dict) else None
    if isinstance(decoded_main, dict) and decoded_main.get("raw", "").upper() != raw.hex().upper():
        pytest.fail("decoded.main_rgb.raw does not match regions.main_rgb.data_hex")

    try:
        profile = MainRgbProfile.from_bytes(raw)
    except (TypeError, ValueError) as exc:
        pytest.fail(f"captured Main RGB profile failed validation: {exc}")

    return payload, profile


def test_real_capture_builds_identity_main_rgb_read_modify_write_plan(
    captured_main_rgb: tuple[dict[str, Any], MainRgbProfile],
) -> None:
    """An empty draft must reproduce all seven writable bytes from the capture."""
    _payload, current = captured_main_rgb

    plan = build_main_rgb_read_modify_write_plan(
        LightingSettingsDraft(),
        current_profile=current,
    )

    assert plan.current_profile.raw == current.raw
    assert plan.write_request.address == 0x00A0
    assert plan.write_request.length == 7
    assert plan.write_request.data == current.raw[:7]
    assert plan.expected_profile == current.raw
    assert plan.expected_profile[7] == current.reserved
    assert [(request.address, request.length) for request in plan.readback_requests] == [
        (0x009C, 10),
        (0x00A6, 2),
    ]


def test_real_capture_color_only_draft_preserves_mode_selectors_and_reserved_byte(
    captured_main_rgb: tuple[dict[str, Any], MainRgbProfile],
) -> None:
    """A color-only draft inherits and re-encodes the captured UI selections."""
    _payload, current = captured_main_rgb
    assert current.mode is not None
    assert current.brightness_index is not None
    assert current.speed_index is not None

    if current.mode is MainRgbMode.OFF:
        pytest.skip("a color-only edit requires Main RGB to be active")

    plan = build_main_rgb_read_modify_write_plan(
        LightingSettingsDraft(main_color_hex="#FFB3B1"),
        current_profile=current,
    )
    result = MainRgbProfile.from_bytes(plan.expected_profile)

    assert result.mode is current.mode
    assert result.hex_color == "#FFB3B1"
    assert result.brightness_index == current.brightness_index
    assert result.speed_index == current.speed_index
    assert result.reserved == current.reserved
    assert result.checksum == calculate_eeprom_checksum(result.raw[:6])
    assert plan.write_request.data == result.raw[:7]
