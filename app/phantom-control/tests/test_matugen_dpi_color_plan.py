from __future__ import annotations

import pytest

from phantom_control.protocol.profiles import calculate_eeprom_checksum
from phantom_control.protocol.write_plans import (
    build_matugen_dpi_color_write_plan,
    encode_dpi_color,
)


def _count_block(count: int) -> bytes:
    return bytes((count, calculate_eeprom_checksum(bytes((count,)))))


def _snapshot(count: int = 3) -> dict[str, bytes]:
    colors = b"".join(
        encode_dpi_color(f"#{index:02X}{(index + 1):02X}{(index + 2):02X}")
        for index in range(8)
    )
    return {
        "dpi_stage_count": _count_block(count),
        "dpi_colors": colors,
    }


def _region(plan, address: int) -> bytes:
    return next(region.data for region in plan.expected_regions if region.address == address)


def test_matugen_plan_changes_all_configured_dpi_colors_and_preserves_unused_slots():
    snapshot = _snapshot(count=3)

    plan = build_matugen_dpi_color_write_plan("#A1B2C3", snapshot=snapshot)

    expected_record = encode_dpi_color("#A1B2C3")
    expected = expected_record * 3 + snapshot["dpi_colors"][12:]
    assert _region(plan, 0x002C) == expected
    assert _region(plan, 0x0002) == snapshot["dpi_stage_count"]
    assert plan.label == "Matugen DPI indicator colors"
    assert plan.changed
    assert all(
        0x002C <= request.address
        and request.address + request.length <= 0x002C + 3 * 4
        for request in plan.write_requests
    )
    assert all(request.length <= 10 for request in plan.write_requests)


def test_matugen_plan_does_not_change_anything_when_color_already_matches():
    snapshot = _snapshot(count=2)
    color = "#112233"
    snapshot["dpi_colors"] = encode_dpi_color(color) * 2 + snapshot["dpi_colors"][8:]

    plan = build_matugen_dpi_color_write_plan(color, snapshot=snapshot)

    assert not plan.changed
    assert _region(plan, 0x002C) == snapshot["dpi_colors"]


@pytest.mark.parametrize("count", (0, 9))
def test_matugen_plan_refuses_invalid_configured_stage_count(count):
    with pytest.raises(ValueError):
        build_matugen_dpi_color_write_plan("#112233", snapshot=_snapshot(count=count))


def test_matugen_plan_refuses_corrupt_checksum_in_active_dpi_color():
    snapshot = _snapshot(count=2)
    broken = bytearray(snapshot["dpi_colors"])
    broken[3] ^= 0x01
    snapshot["dpi_colors"] = bytes(broken)

    with pytest.raises(ValueError, match="invalid checksum"):
        build_matugen_dpi_color_write_plan("#112233", snapshot=snapshot)


def test_matugen_plan_rejects_invalid_color_before_creating_requests():
    with pytest.raises(ValueError):
        build_matugen_dpi_color_write_plan("not-a-color", snapshot=_snapshot())
