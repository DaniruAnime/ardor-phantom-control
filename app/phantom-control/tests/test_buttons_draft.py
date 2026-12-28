from __future__ import annotations

import json

import pytest

from phantom_control.protocol.buttons_draft import (
    BUTTON_DRAFT_SCHEMA,
    BUTTON_MATRIX_LENGTH,
    BUTTON_SLOT_COUNT,
    ButtonSettingsDraft,
    ButtonSlotDraft,
    available_static_actions,
    label_for_hardware_code,
)
from phantom_control.protocol.profiles import KeyMatrixProfile


def test_unknown_draft_has_sixteen_unread_slots():
    draft = ButtonSettingsDraft.unknown()
    assert len(draft.slots) == BUTTON_SLOT_COUNT
    assert draft.has_unknown_original_values
    assert draft.modified_count == 0
    assert all(slot.effective_hardware_code is None for slot in draft.slots)


def test_assign_and_restore_are_immutable():
    draft = ButtonSettingsDraft.unknown()
    updated = draft.assign(0, 0x00000101)
    assert draft.slots[0].effective_hardware_code is None
    assert updated.slots[0].effective_hardware_code == 0x00000101
    assert updated.slots[0].is_modified
    assert updated.modified_count == 1
    restored = updated.restore_slot(0)
    assert restored.slots[0].effective_hardware_code is None
    assert restored.modified_count == 0


def test_static_actions_are_confirmed_round_trip_only():
    actions = available_static_actions("ru")
    assert len(actions) == 12
    assert {item.hardware_code for item in actions} >= {
        0x00000101,
        0x00000201,
        0x00000401,
        0x00001001,
        0x00000801,
        0x00000000,
        0x00000008,
        0x00000202,
        0x00000302,
        0x00000102,
        0x00000007,
        0x00000009,
    }
    assert label_for_hardware_code(0x00000101).russian == "Левая клавиша"


def test_context_dependent_combo_and_macro_not_offered_as_static():
    codes = {item.hardware_code for item in available_static_actions()}
    assert 0x00000005 not in codes  # per-entry context required
    assert not any(item.label.resource_key == "tc_combokey" for item in available_static_actions())
    assert not any(item.label.resource_key == "tc_mac_def" for item in available_static_actions())


def test_import_from_keymatrix_preserves_original_codes():
    raw = b"".join(code.to_bytes(4, "little") for code in range(16))
    profile = KeyMatrixProfile.from_bytes(raw)
    draft = ButtonSettingsDraft.from_key_matrix(profile)
    assert draft.slots[0].original_hardware_code == 0
    assert draft.slots[15].original_hardware_code == 15
    assert draft.slots[0].effective_hardware_code == 0
    assert draft.modified_count == 0


def test_live_keymatrix_import_normalizes_action_codes_but_preserves_raw_words():
    raw = bytes.fromhex("0101005301020052010400500108004C0110004402010052040A03440800004D0700004E02020051020300500000005500000055000000550000005500000055")
    draft = ButtonSettingsDraft.from_bytes(raw)

    assert draft.slots[0].original_hardware_code == 0x53000101
    assert draft.slots[0].original_check_byte_valid is True
    assert draft.slots[0].effective_hardware_code == 0x00000101
    assert draft.slots[0].action_label.russian == "Левая клавиша"

    assert draft.slots[11].original_hardware_code == 0x55000000
    assert draft.slots[11].effective_hardware_code == 0
    assert draft.slots[11].action_label.russian == "Отключить"
    assert draft.slots[6].action_label.russian == "Тройной клик"
    assert draft.slots[6].decoded_action.parameter == 0x0A03
    assert draft.to_bytes() == raw


def test_changed_keymatrix_slot_gets_observed_check_byte_and_others_are_preserved():
    raw = bytes.fromhex("0101005301020052010400500108004C0110004402010052040A03440800004D0700004E02020051020300500000005500000055000000550000005500000055")
    draft = ButtonSettingsDraft.from_bytes(raw)
    updated = draft.assign(0, 0x00000201)

    encoded = updated.to_bytes()
    assert len(encoded) == BUTTON_MATRIX_LENGTH
    assert encoded[:4] == bytes.fromhex("01 02 00 52")
    assert encoded[4:] == raw[4:]
    assert updated.slots[0].original_hardware_code == 0x53000101
    assert updated.slots[0].effective_hardware_code == 0x00000201


def test_reselecting_imported_keymatrix_action_clears_the_proposal():
    raw = bytes.fromhex("0101005301020052010400500108004C0110004402010052040A03440800004D0700004E02020051020300500000005500000055000000550000005500000055")
    draft = ButtonSettingsDraft.from_bytes(raw)
    updated = draft.assign(0, 0x00000101)

    assert updated.modified_count == 0
    assert updated.slots[0].proposed_hardware_code is None
    assert updated.to_bytes() == raw


def test_assigning_original_code_clears_proposal():
    raw = b"".join((0x101 if i == 0 else i).to_bytes(4, "little") for i in range(16))
    draft = ButtonSettingsDraft.from_bytes(raw)
    changed = draft.assign(0, 0x201)
    assert changed.slots[0].is_modified
    restored_by_reselect = changed.assign(0, 0x101)
    assert not restored_by_reselect.slots[0].is_modified
    assert restored_by_reselect.slots[0].proposed_hardware_code is None


def test_json_round_trip_preserves_unknown_and_proposed_values():
    draft = ButtonSettingsDraft.unknown().assign(2, 0x202)
    encoded = draft.to_json()
    payload = json.loads(encoded)
    assert payload["schema"] == BUTTON_DRAFT_SCHEMA
    restored = ButtonSettingsDraft.from_json(encoded)
    assert restored == draft
    assert restored.slots[2].effective_hardware_code == 0x202
    assert restored.slots[3].effective_hardware_code is None


def test_json_requires_correct_matrix_location_and_shape():
    payload = ButtonSettingsDraft.unknown().to_dict()
    payload["matrix_address"] = "0x0064"
    with pytest.raises(ValueError, match="address"):
        ButtonSettingsDraft.from_dict(payload)

    payload = ButtonSettingsDraft.unknown().to_dict()
    payload["slots"] = payload["slots"][:-1]
    with pytest.raises(ValueError, match="exactly 16"):
        ButtonSettingsDraft.from_dict(payload)


def test_code_validation_rejects_bool_and_overflow():
    with pytest.raises(TypeError):
        ButtonSlotDraft(0, proposed_hardware_code=True)
    with pytest.raises(ValueError):
        ButtonSlotDraft(0, proposed_hardware_code=0x1_0000_0000)


def test_to_bytes_requires_all_slots_known_and_is_little_endian():
    draft = ButtonSettingsDraft.unknown()
    with pytest.raises(ValueError, match="unknown"):
        draft.to_bytes()

    raw = bytes(range(BUTTON_MATRIX_LENGTH))
    loaded = ButtonSettingsDraft.from_bytes(raw)
    assert loaded.to_bytes() == raw


def test_binary_length_must_be_exactly_sixty_four_bytes():
    with pytest.raises(ValueError, match="exactly 64"):
        ButtonSettingsDraft.from_bytes(bytes(BUTTON_MATRIX_LENGTH - 1))
