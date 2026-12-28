import pytest

from phantom_control.protocol.eeprom import EepromReadRequest, EepromWriteRequest
from phantom_control.protocol.profiles import EEPROM_REGIONS
from phantom_control.protocol.read_plan import (
    EepromReadPlan,
    DEFAULT_PROFILE_REGION_KEYS,
    build_eeprom_read_plan,
    build_eeprom_readback_plan,
    build_eeprom_range_readback_plan,
)


def test_default_read_plan_is_sorted_bounded_and_non_overlapping():
    plan = build_eeprom_read_plan()

    assert plan.region_keys == DEFAULT_PROFILE_REGION_KEYS
    assert plan.requests
    assert plan.total_bytes == sum(
        EEPROM_REGIONS[key].length for key in DEFAULT_PROFILE_REGION_KEYS
    )

    previous_end = -1
    for request in plan.requests:
        assert 1 <= request.length <= 10
        assert request.address >= previous_end
        previous_end = request.address + request.length


def test_default_plan_does_not_read_logo_overlay_twice():
    plan = build_eeprom_read_plan()
    covered = {
        address
        for request in plan.requests
        for address in range(request.address, request.address + request.length)
    }

    logo = EEPROM_REGIONS["logo_rgb"]
    assert all(address in covered for address in range(logo.address, logo.end_address))
    overlay = EEPROM_REGIONS["logo_rgb_mode_overlay"]
    assert all(address in covered for address in range(overlay.address, overlay.end_address))
    assert "logo_rgb_mode_overlay" not in plan.region_keys


def test_selected_adjacent_regions_are_merged_before_chunking():
    plan = build_eeprom_read_plan(("polling_rate", "dpi_stage_count", "dpi_selection"))

    assert [(r.address, r.length) for r in plan.requests] == [(0x0000, 6)]


def test_region_plan_uses_configured_chunk_limit():
    plan = build_eeprom_read_plan(("dpi_settings",), max_chunk_size=7)

    assert [request.length for request in plan.requests] == [7, 7, 7, 7, 4]
    assert plan.total_bytes == 32


@pytest.mark.parametrize("chunk_size", [0, 11, -1])
def test_plan_rejects_unverified_chunk_sizes(chunk_size):
    with pytest.raises(ValueError, match="max_chunk_size"):
        build_eeprom_read_plan(("polling_rate",), max_chunk_size=chunk_size)


def test_plan_rejects_unknown_region():
    with pytest.raises(ValueError, match="Unknown EEPROM region"):
        build_eeprom_read_plan(("invented_region",))


def test_plan_rejects_duplicate_regions():
    with pytest.raises(ValueError, match="unique"):
        build_eeprom_read_plan(("polling_rate", "polling_rate"))


def test_plan_rejects_empty_region_selection():
    with pytest.raises(ValueError, match="At least one"):
        build_eeprom_read_plan(())


def test_default_plan_covers_exact_union_without_unselected_bytes():
    plan = build_eeprom_read_plan()
    actual = {
        address
        for request in plan.requests
        for address in range(request.address, request.address + request.length)
    }
    expected = {
        address
        for key in DEFAULT_PROFILE_REGION_KEYS
        for address in range(
            EEPROM_REGIONS[key].address, EEPROM_REGIONS[key].end_address
        )
    }

    assert actual == expected
    assert len(actual) == 172

def test_main_rgb_readback_uses_existing_canonical_chunks():
    write = EepromWriteRequest(0x00A0, bytes.fromhex("00 FF 00 FF 03 FC 58"))

    requests = build_eeprom_readback_plan(write)

    assert [(request.address, request.length) for request in requests] == [
        (0x009C, 10),
        (0x00A6, 2),
    ]

def test_readback_plan_rejects_uncovered_write_range():
    write = EepromWriteRequest(0x00A0, bytes.fromhex("00 FF 00 FF 03 FC 58"))
    partial = build_eeprom_read_plan(("main_rgb",), max_chunk_size=3)
    # The three-byte chunks leave no gaps for this profile region, so restrict
    # the plan to a deliberately incomplete single request.
    incomplete = type(partial)(
        region_keys=partial.region_keys,
        requests=(partial.requests[0],),
        max_chunk_size=partial.max_chunk_size,
    )

    with pytest.raises(ValueError, match="does not cover write range"):
        build_eeprom_readback_plan(write, plan=incomplete)



def test_full_main_rgb_profile_readback_plan_includes_untouched_reserved_byte():
    requests = build_eeprom_range_readback_plan(0x00A0, 8)

    assert [(request.address, request.length) for request in requests] == [
        (0x009C, 10),
        (0x00A6, 2),
    ]


def test_range_readback_plan_rejects_a_gap_before_the_end_of_the_range():
    partial = EepromReadPlan(
        region_keys=("main_rgb",),
        requests=(EepromReadRequest(0x00A0, 7),),
        max_chunk_size=10,
    )

    with pytest.raises(ValueError, match="does not cover range.*0x00A7"):
        build_eeprom_range_readback_plan(0x00A0, 8, plan=partial)
