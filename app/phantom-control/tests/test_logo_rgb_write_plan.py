from __future__ import annotations

from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.write_plans import build_logo_rgb_write_plan


def test_logo_active_plan_writes_only_the_independent_logo_block():
    snapshot = {
        "logo_rgb": bytes.fromhex("11 22 33 EF 02 53 2D 28 A7 AE"),
    }
    draft = LightingSettingsDraft(
        logo_mode_code=3,
        logo_color_hex="#A1B2C3",
        logo_light_index=4,
        logo_speed_index=4,
    )

    plan = build_logo_rgb_write_plan(draft, snapshot=snapshot)

    assert plan.label == "Logo RGB"
    assert len(plan.write_requests) == 1
    request = plan.write_requests[0]
    assert request.address == 0x54
    # Byte +6 uses the brightness table (index 4 -> 0xBE at 0x5DB590);
    # byte +8 is the raw speed code (4). Complements recomputed.
    assert request.data == bytes.fromhex("A1 B2 C3 3F 03 52 BE 97 04 51")
    assert all(0x54 <= item.address and item.address + item.length <= 0x5E for item in plan.write_requests)
