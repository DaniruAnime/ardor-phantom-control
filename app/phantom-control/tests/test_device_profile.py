import json
from pathlib import Path

import pytest

from phantom_control.protocol.device_profile import (
    PROFILE_FORMAT,
    PROFILE_SCHEMA_VERSION,
    DeviceProfile,
    ProfileIdentity,
)
from phantom_control.protocol.profiles import EEPROM_REGIONS
from phantom_control.protocol.reports import VendorResponse, calculate_checksum
from phantom_control.protocol.eeprom import EepromReadResponse


def _complement(value: int) -> int:
    return (0x55 - value) & 0xFF


def make_regions() -> dict[str, bytes]:
    dpi_colors = bytearray()
    for index in range(8):
        rgb = bytes((index * 10, index * 5, index * 3))
        dpi_colors.extend(rgb)
        dpi_colors.append((0x55 - sum(rgb)) & 0xFF)

    return {
        "polling_rate": bytes((0x02, _complement(0x02))),
        "dpi_stage_count": bytes((6, _complement(6))),
        "dpi_selection": bytes((2, _complement(2))),
        "lod": bytes((1, _complement(1))),
        "dpi_settings": bytes(32),
        "dpi_colors": bytes(dpi_colors),
        "dpi_effect_profile": bytes((1, _complement(1), 2, _complement(2), 0, _complement(0))),
        "logo_rgb": bytes((0x11, 0x22, 0x33, _complement(0x11 + 0x22 + 0x33), 1, _complement(1), 0x2D, _complement(0x2D), 0, _complement(0))),
        "key_matrix": bytes(64),
        "main_rgb": bytes.fromhex("02 88 39 EF FF 32 72 00"),
        "debounce": bytes((5, _complement(5))),
        "motion_sync": bytes((1, _complement(1))),
        "sleep_time": bytes((3, _complement(3))),
        "fix_line": bytes((1, _complement(1))),
        "ripple": bytes((0, _complement(0))),
        "light_off_on_move": bytes((1, _complement(1))),
    }


def make_response(address: int, data: bytes, *, status: int = 0) -> EepromReadResponse:
    if len(data) > 10:
        raise ValueError("test response chunks are limited to 10 bytes")
    payload = bytearray(14)
    payload[0] = status
    payload[1:3] = address.to_bytes(2, "big")
    payload[3] = len(data)
    payload[4:4 + len(data)] = data
    report_without_checksum = bytes((0x09, 0x08)) + bytes(payload)
    checksum = calculate_checksum(report_without_checksum)
    vendor = VendorResponse(
        report_id=0x09,
        command_id=0x08,
        payload=bytes(payload),
        checksum=checksum,
    )
    return EepromReadResponse(
        status=status,
        address=address,
        length=len(data),
        data=data,
        padding=bytes(payload[4 + len(data):]),
        checksum=checksum,
        vendor_response=vendor,
    )


def test_device_profile_decodes_all_known_regions():
    profile = DeviceProfile.from_region_bytes(make_regions())
    decoded, errors = profile.decode()

    assert not errors
    assert decoded["polling_rate"].rate.hz == 500
    assert decoded["dpi_stage_count"].count == 6
    assert decoded["dpi_selection"].index == 2
    assert decoded["dpi_settings"].stage_count == 6
    assert len(decoded["dpi_colors"].colors) == 8
    assert decoded["logo_rgb"].hex_color == "#112233"
    assert decoded["logo_rgb_mode_overlay"].mode_code == 1
    assert decoded["main_rgb"].hex_color == "#8839EF"
    assert decoded["lod"].driver_ui_checkbox is True
    assert decoded["motion_sync"].enabled is True
    assert decoded["sleep_time"].seconds == 30
    assert decoded["debounce"].milliseconds == 5
    assert decoded["key_matrix"].entries[0].raw_code == 0


def test_device_profile_preserves_raw_data_when_decoder_rejects_checksum():
    regions = make_regions()
    broken = bytearray(regions["main_rgb"])
    broken[6] ^= 0x01
    regions["main_rgb"] = bytes(broken)

    profile = DeviceProfile.from_region_bytes(regions)
    decoded, errors = profile.decode()

    assert "main_rgb" not in decoded
    assert "main_rgb" in errors
    assert profile.raw_regions["main_rgb"] == bytes(broken)


def test_device_profile_json_round_trip_is_lossless():
    identity = ProfileIdentity(cid=0x2C, mid=0x04, sensor_id=0x3395)
    profile = DeviceProfile.from_region_bytes(make_regions(), identity=identity)

    restored = DeviceProfile.from_json(profile.to_json())

    assert restored.identity == identity
    assert dict(restored.raw_regions) == make_regions()
    assert restored.to_dict()["format"] == PROFILE_FORMAT
    assert restored.to_dict()["schema_version"] == PROFILE_SCHEMA_VERSION


def test_device_profile_file_save_and_load_are_lossless(tmp_path: Path):
    profile = DeviceProfile.from_region_bytes(make_regions())
    target = tmp_path / "profiles" / "phantom.json"

    profile.save_json(target)
    restored = DeviceProfile.load_json(target)

    assert target.is_file()
    assert dict(restored.raw_regions) == make_regions()


def test_device_profile_from_read_responses_reassembles_regions():
    regions = make_regions()
    responses = [
        make_response(0x0000, regions["polling_rate"]),
        make_response(0x0002, regions["dpi_stage_count"]),
        make_response(0x0004, regions["dpi_selection"]),
    ]

    profile = DeviceProfile.from_eeprom_responses(
        responses,
        region_keys=("polling_rate", "dpi_stage_count", "dpi_selection"),
    )

    assert dict(profile.raw_regions) == {
        "polling_rate": regions["polling_rate"],
        "dpi_stage_count": regions["dpi_stage_count"],
        "dpi_selection": regions["dpi_selection"],
    }


def test_device_profile_from_read_responses_accepts_chunked_region():
    data = bytes(range(32))
    responses = [
        make_response(0x000C, data[:10]),
        make_response(0x0016, data[10:20]),
        make_response(0x0020, data[20:30]),
        make_response(0x002A, data[30:]),
    ]

    profile = DeviceProfile.from_eeprom_responses(
        responses,
        region_keys=("dpi_settings",),
    )

    assert profile.raw_regions["dpi_settings"] == data


def test_device_profile_rejects_incomplete_capture_by_default():
    with pytest.raises(ValueError, match="incomplete"):
        DeviceProfile.from_eeprom_responses(
            [make_response(0x0000, b"\x02\x53")],
            region_keys=("polling_rate", "dpi_stage_count"),
        )


def test_device_profile_can_keep_only_complete_regions_from_partial_capture():
    profile = DeviceProfile.from_eeprom_responses(
        [make_response(0x0000, b"\x02\x53")],
        region_keys=("polling_rate", "dpi_stage_count"),
        require_all=False,
    )

    assert tuple(profile.raw_regions) == ("polling_rate",)
    assert profile.missing_regions


def test_device_profile_rejects_overlapping_response_chunks():
    with pytest.raises(ValueError, match="Overlapping EEPROM response"):
        DeviceProfile.from_eeprom_responses(
            [
                make_response(0x0000, b"\x02\x53"),
                make_response(0x0001, b"\x53"),
            ],
            region_keys=("polling_rate",),
        )


def test_device_profile_rejects_invalid_outer_checksum_in_response_object():
    response = make_response(0x0000, b"\x02\x53")
    corrupted_vendor = VendorResponse(
        report_id=response.vendor_response.report_id,
        command_id=response.vendor_response.command_id,
        payload=response.vendor_response.payload,
        checksum=response.vendor_response.checksum ^ 1,
    )
    corrupted = EepromReadResponse(
        status=response.status,
        address=response.address,
        length=response.length,
        data=response.data,
        padding=response.padding,
        checksum=response.checksum,
        vendor_response=corrupted_vendor,
    )
    with pytest.raises(ValueError, match="outer response checksum"):
        DeviceProfile.from_eeprom_responses(
            [corrupted],
            region_keys=("polling_rate",),
        )


def test_device_profile_rejects_unknown_region_name():
    with pytest.raises(ValueError, match="Unknown EEPROM region"):
        DeviceProfile.from_region_bytes({"not_real": b"\x00"})


def test_device_profile_rejects_wrong_region_length():
    with pytest.raises(ValueError, match="requires 2 bytes"):
        DeviceProfile.from_region_bytes({"polling_rate": b"\x00"})


def test_device_profile_rejects_overlapping_logo_overlay_as_separate_region():
    with pytest.raises(ValueError, match="overlaps the Logo RGB"):
        DeviceProfile.from_region_bytes({"logo_rgb_mode_overlay": b"\x00\x55"})


def test_device_profile_rejects_unknown_schema_version():
    document = DeviceProfile.from_region_bytes({"polling_rate": b"\x02\x53"}).to_dict()
    document["schema_version"] = 999
    with pytest.raises(ValueError, match="schema version"):
        DeviceProfile.from_dict(document)


def test_device_profile_rejects_unknown_format():
    document = DeviceProfile.from_region_bytes({"polling_rate": b"\x02\x53"}).to_dict()
    document["format"] = "other"
    with pytest.raises(ValueError, match="format"):
        DeviceProfile.from_dict(document)


def test_device_profile_rejects_wrong_region_address_in_json():
    document = DeviceProfile.from_region_bytes({"polling_rate": b"\x02\x53"}).to_dict()
    document["regions"]["polling_rate"]["address"] = "0x0001"
    with pytest.raises(ValueError, match="address must be"):
        DeviceProfile.from_dict(document)


def test_device_profile_json_does_not_trust_serialized_decoded_values():
    profile = DeviceProfile.from_region_bytes({"polling_rate": b"\x02\x53"})
    document = profile.to_dict()
    document["decoded"]["polling_rate"]["rate"] = "FAKE"

    restored = DeviceProfile.from_dict(document)
    decoded, errors = restored.decode()

    assert decoded["polling_rate"].rate.hz == 500
    assert not errors


def test_profile_json_is_valid_json():
    profile = DeviceProfile.from_region_bytes({"main_rgb": bytes.fromhex("02 88 39 EF FF 32 72 00")})
    document = json.loads(profile.to_json())
    assert document["regions"]["main_rgb"]["data_hex"] == "028839EFFF327200"


def test_device_profile_rejects_mismatched_response_padding():
    response = make_response(0x0000, b"\x02\x53")
    corrupted = EepromReadResponse(
        status=response.status,
        address=response.address,
        length=response.length,
        data=response.data,
        padding=b"\xA5" * len(response.padding),
        checksum=response.checksum,
        vendor_response=response.vendor_response,
    )
    with pytest.raises(ValueError, match="padding does not match"):
        DeviceProfile.from_eeprom_responses(
            [corrupted], region_keys=("polling_rate",)
        )


def test_device_profile_rejects_mismatched_checksum_field():
    response = make_response(0x0000, b"\x02\x53")
    corrupted = EepromReadResponse(
        status=response.status,
        address=response.address,
        length=response.length,
        data=response.data,
        padding=response.padding,
        checksum=response.checksum ^ 1,
        vendor_response=response.vendor_response,
    )
    with pytest.raises(ValueError, match="checksum field"):
        DeviceProfile.from_eeprom_responses(
            [corrupted], region_keys=("polling_rate",)
        )
