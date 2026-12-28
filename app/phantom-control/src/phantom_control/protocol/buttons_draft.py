"""Local-only KeyMatrix button assignment drafts.

This module deliberately does not know which EEPROM slot corresponds to a
physical shell button. It models the sixteen DWORDs in EEPROM 0x60..0x9F and
only offers actions whose forward and inverse mappings are both statically
confirmed by the reverse-engineered Windows driver.

No HID transport or EEPROM write operation is exposed here.
"""

from __future__ import annotations

import json
from dataclasses import dataclass, replace
from pathlib import Path
from typing import Any, Mapping

from phantom_control.protocol.key_actions import (
    DecodedKeyAction,
    KeyActionDecodeKind,
    decode_hardware_key_code,
    encode_static_key_action,
)
from phantom_control.protocol.key_labels import KEY_ACTION_LABELS, KeyActionLabel
from phantom_control.protocol.profiles import KeyMatrixProfile, calculate_eeprom_checksum

BUTTON_DRAFT_SCHEMA = "phantom-control-button-draft"
BUTTON_DRAFT_VERSION = 1
BUTTON_SLOT_COUNT = 16
BUTTON_MATRIX_ADDRESS = 0x0060
BUTTON_MATRIX_LENGTH = BUTTON_SLOT_COUNT * 4


@dataclass(frozen=True, slots=True)
class ButtonActionOption:
    """One action with a confirmed lossless static hardware-code mapping."""

    major_code: int
    minor_code: int
    hardware_code: int
    label: KeyActionLabel

    @property
    def descriptor(self) -> tuple[int, int]:
        return self.major_code, self.minor_code

    def display_name(self, language: str = "ru") -> str:
        return self.label.display_name(language)


def available_static_actions(language: str = "ru") -> tuple[ButtonActionOption, ...]:
    """Return only action descriptors that round-trip exactly through tables.

    Context-dependent combinations, macro references and parameterized
    actions are intentionally excluded until their extended payload formats
    are fully reconstructed.
    """
    options: list[ButtonActionOption] = []
    for label in KEY_ACTION_LABELS.values():
        code = encode_static_key_action(label.major_code, label.minor_code)
        if code is None:
            continue
        decoded = decode_hardware_key_code(code)
        if decoded.kind is not KeyActionDecodeKind.STATIC:
            continue
        if (decoded.major_code, decoded.minor_code) != (
            label.major_code,
            label.minor_code,
        ):
            continue
        options.append(
            ButtonActionOption(
                major_code=label.major_code,
                minor_code=label.minor_code,
                hardware_code=code,
                label=label,
            )
        )
    options.sort(key=lambda item: (item.major_code, item.minor_code))
    return tuple(options)


def decode_button_action(hardware_code: int | None) -> DecodedKeyAction | None:
    """Decode an optional stored/proposed hardware DWORD."""
    if hardware_code is None:
        return None
    return decode_hardware_key_code(hardware_code)


def label_for_hardware_code(hardware_code: int | None) -> KeyActionLabel | None:
    """Return a label only when the inverse mapping and label are confirmed."""
    decoded = decode_button_action(hardware_code)
    if decoded is None:
        return None
    if decoded.kind not in (
        KeyActionDecodeKind.STATIC,
        KeyActionDecodeKind.PARAMETERIZED,
        KeyActionDecodeKind.MACRO,
    ):
        return None
    if decoded.major_code is None or decoded.minor_code is None:
        return None
    return KEY_ACTION_LABELS.get((decoded.major_code, decoded.minor_code))


def _validate_code(value: int | None, name: str) -> None:
    if value is None:
        return
    if isinstance(value, bool) or not isinstance(value, int):
        raise TypeError(f"{name} must be an integer or None")
    if not 0 <= value <= 0xFFFFFFFF:
        raise ValueError(f"{name} must fit in an unsigned 32-bit value")


def _hex_or_none(value: int | None) -> str | None:
    return None if value is None else f"0x{value:08X}"


def _parse_hex_or_none(value: Any, name: str) -> int | None:
    if value is None:
        return None
    if not isinstance(value, str) or not value.startswith("0x"):
        raise ValueError(f"{name} must be a hexadecimal string or null")
    try:
        parsed = int(value, 16)
    except ValueError as exc:
        raise ValueError(f"{name} is not valid hexadecimal") from exc
    _validate_code(parsed, name)
    return parsed


@dataclass(frozen=True, slots=True)
class ButtonSlotDraft:
    """Original raw DWORD plus an optional proposed replacement for a slot."""

    slot_index: int
    original_hardware_code: int | None = None
    proposed_hardware_code: int | None = None

    def __post_init__(self) -> None:
        if isinstance(self.slot_index, bool) or not isinstance(self.slot_index, int):
            raise TypeError("slot_index must be an integer")
        if not 0 <= self.slot_index < BUTTON_SLOT_COUNT:
            raise ValueError("slot_index must be in range 0..15")
        _validate_code(self.original_hardware_code, "original_hardware_code")
        _validate_code(self.proposed_hardware_code, "proposed_hardware_code")

    @property
    def original_check_byte_valid(self) -> bool | None:
        """Whether the captured slot matches the observed trailing-byte pattern.

        ``None`` means there is no original device value. A false result does
        not discard or rewrite the stored word; it only disables 24-bit
        normalization for action lookup.
        """
        if self.original_hardware_code is None:
            return None
        raw = self.original_hardware_code.to_bytes(4, byteorder="little")
        return raw[3] == calculate_eeprom_checksum(raw[:3])

    @property
    def original_action_code(self) -> int | None:
        """Return the normalized action code when the trailing byte validates."""
        if self.original_hardware_code is None:
            return None
        if self.original_check_byte_valid:
            return self.original_hardware_code & 0x00FFFFFF
        return self.original_hardware_code

    @property
    def effective_hardware_code(self) -> int | None:
        """Logical action code; the unmodified raw DWORD remains stored separately."""
        if self.proposed_hardware_code is not None:
            return self.proposed_hardware_code
        return self.original_action_code

    @property
    def is_modified(self) -> bool:
        return (
            self.proposed_hardware_code is not None
            and self.proposed_hardware_code != self.original_action_code
        )

    @property
    def decoded_action(self) -> DecodedKeyAction | None:
        return decode_button_action(self.effective_hardware_code)

    @property
    def action_label(self) -> KeyActionLabel | None:
        return label_for_hardware_code(self.effective_hardware_code)

    def assign(self, hardware_code: int) -> "ButtonSlotDraft":
        _validate_code(hardware_code, "hardware_code")
        assert hardware_code is not None
        proposed = None if hardware_code == self.original_action_code else hardware_code
        return replace(self, proposed_hardware_code=proposed)

    def restore_original(self) -> "ButtonSlotDraft":
        return replace(self, proposed_hardware_code=None)

    def to_dict(self) -> dict[str, Any]:
        return {
            "slot_index": self.slot_index,
            "original_hardware_code": _hex_or_none(self.original_hardware_code),
            "proposed_hardware_code": _hex_or_none(self.proposed_hardware_code),
        }

    @classmethod
    def from_dict(cls, payload: Mapping[str, Any]) -> "ButtonSlotDraft":
        if not isinstance(payload, Mapping):
            raise TypeError("button slot must be a JSON object")
        expected = {
            "slot_index",
            "original_hardware_code",
            "proposed_hardware_code",
        }
        if set(payload) != expected:
            raise ValueError("button slot has missing or unknown fields")
        return cls(
            slot_index=payload["slot_index"],
            original_hardware_code=_parse_hex_or_none(
                payload["original_hardware_code"], "original_hardware_code"
            ),
            proposed_hardware_code=_parse_hex_or_none(
                payload["proposed_hardware_code"], "proposed_hardware_code"
            ),
        )


@dataclass(frozen=True, slots=True)
class ButtonSettingsDraft:
    """Sixteen-slot KeyMatrix proposal with lossless unknown-code handling."""

    slots: tuple[ButtonSlotDraft, ...]
    source: str = "manual-draft"

    def __post_init__(self) -> None:
        if not isinstance(self.slots, tuple):
            object.__setattr__(self, "slots", tuple(self.slots))
        if len(self.slots) != BUTTON_SLOT_COUNT:
            raise ValueError(f"button draft must contain exactly {BUTTON_SLOT_COUNT} slots")
        if any(not isinstance(slot, ButtonSlotDraft) for slot in self.slots):
            raise TypeError("slots must contain ButtonSlotDraft values")
        if tuple(slot.slot_index for slot in self.slots) != tuple(range(BUTTON_SLOT_COUNT)):
            raise ValueError("button slots must be ordered from index 0 through 15")
        if not isinstance(self.source, str) or not self.source.strip():
            raise ValueError("source must be a non-empty string")

    @classmethod
    def unknown(cls) -> "ButtonSettingsDraft":
        """Create an explicit empty draft; no device values are assumed."""
        return cls(
            slots=tuple(ButtonSlotDraft(index) for index in range(BUTTON_SLOT_COUNT)),
            source="not-read-from-device",
        )

    @classmethod
    def from_key_matrix(
        cls,
        profile: KeyMatrixProfile,
        *,
        source: str = "offline-keymatrix-import",
    ) -> "ButtonSettingsDraft":
        return cls(
            slots=tuple(
                ButtonSlotDraft(
                    slot_index=entry.index,
                    original_hardware_code=entry.hardware_code,
                )
                for entry in profile.entries
            ),
            source=source,
        )

    @classmethod
    def from_bytes(
        cls,
        data: bytes,
        *,
        source: str = "offline-keymatrix-binary",
    ) -> "ButtonSettingsDraft":
        if len(data) != BUTTON_MATRIX_LENGTH:
            raise ValueError(
                f"KeyMatrix binary must contain exactly {BUTTON_MATRIX_LENGTH} bytes"
            )
        return cls.from_key_matrix(KeyMatrixProfile.from_bytes(data), source=source)

    @property
    def modified_count(self) -> int:
        return sum(slot.is_modified for slot in self.slots)

    @property
    def has_unknown_original_values(self) -> bool:
        return any(slot.original_hardware_code is None for slot in self.slots)

    def assign(self, slot_index: int, hardware_code: int) -> "ButtonSettingsDraft":
        if isinstance(slot_index, bool) or not isinstance(slot_index, int):
            raise TypeError("slot_index must be an integer")
        if not 0 <= slot_index < BUTTON_SLOT_COUNT:
            raise ValueError("slot_index must be in range 0..15")
        updated = list(self.slots)
        updated[slot_index] = updated[slot_index].assign(hardware_code)
        return replace(self, slots=tuple(updated))

    def restore_slot(self, slot_index: int) -> "ButtonSettingsDraft":
        if isinstance(slot_index, bool) or not isinstance(slot_index, int):
            raise TypeError("slot_index must be an integer")
        if not 0 <= slot_index < BUTTON_SLOT_COUNT:
            raise ValueError("slot_index must be in range 0..15")
        updated = list(self.slots)
        updated[slot_index] = updated[slot_index].restore_original()
        return replace(self, slots=tuple(updated))

    def restore_all(self) -> "ButtonSettingsDraft":
        return replace(
            self,
            slots=tuple(slot.restore_original() for slot in self.slots),
        )

    def to_dict(self) -> dict[str, Any]:
        return {
            "schema": BUTTON_DRAFT_SCHEMA,
            "version": BUTTON_DRAFT_VERSION,
            "device": {
                "model": "ARDOR GAMING Phantom PRO",
                "vid": "25A7",
                "pid": "FA7B",
            },
            "source": self.source,
            "state": "local-draft-not-applied",
            "matrix_address": f"0x{BUTTON_MATRIX_ADDRESS:04X}",
            "matrix_length": BUTTON_MATRIX_LENGTH,
            "slot_count": BUTTON_SLOT_COUNT,
            "slots": [slot.to_dict() for slot in self.slots],
        }

    def to_json(self, *, indent: int = 2) -> str:
        return json.dumps(self.to_dict(), ensure_ascii=False, indent=indent) + "\n"

    @classmethod
    def from_dict(cls, payload: Mapping[str, Any]) -> "ButtonSettingsDraft":
        if not isinstance(payload, Mapping):
            raise TypeError("button draft must be a JSON object")
        if payload.get("schema") != BUTTON_DRAFT_SCHEMA:
            raise ValueError("unsupported button draft schema")
        if payload.get("version") != BUTTON_DRAFT_VERSION:
            raise ValueError("unsupported button draft version")
        if payload.get("matrix_address") != f"0x{BUTTON_MATRIX_ADDRESS:04X}":
            raise ValueError("button draft EEPROM address does not match KeyMatrix")
        if payload.get("matrix_length") != BUTTON_MATRIX_LENGTH:
            raise ValueError("button draft KeyMatrix length is invalid")
        if payload.get("slot_count") != BUTTON_SLOT_COUNT:
            raise ValueError("button draft slot count is invalid")
        raw_slots = payload.get("slots")
        if not isinstance(raw_slots, list):
            raise ValueError("button draft slots must be an array")
        slots = tuple(ButtonSlotDraft.from_dict(item) for item in raw_slots)
        return cls(
            slots=slots,
            source=str(payload.get("source", "json-import")),
        )

    @classmethod
    def from_json(cls, text: str) -> "ButtonSettingsDraft":
        try:
            payload = json.loads(text)
        except json.JSONDecodeError as exc:
            raise ValueError(f"invalid button draft JSON: {exc.msg}") from exc
        return cls.from_dict(payload)

    def save_json(self, path: str | Path) -> Path:
        destination = Path(path).expanduser()
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(self.to_json(), encoding="utf-8")
        return destination.resolve()

    @classmethod
    def load_json(cls, path: str | Path) -> "ButtonSettingsDraft":
        return cls.from_json(Path(path).expanduser().read_text(encoding="utf-8"))

    def to_bytes(self) -> bytes:
        """Serialize a complete KeyMatrix for offline use only.

        Unchanged slots are copied byte-for-byte from their original stored
        DWORD. A changed action code is encoded in the lower three bytes and
        receives the trailing check byte pattern observed in the live capture.
        This serializer is not a HID report and its output is never sent to the
        mouse by this model.
        """
        records: list[bytes] = []
        for slot in self.slots:
            if slot.proposed_hardware_code is None:
                if slot.original_hardware_code is None:
                    raise ValueError(
                        "cannot serialize KeyMatrix: one or more slot values are unknown"
                    )
                records.append(slot.original_hardware_code.to_bytes(4, "little"))
                continue

            code = slot.proposed_hardware_code
            if code > 0x00FFFFFF:
                raise ValueError(
                    "proposed KeyMatrix action code must fit in the lower 24 bits"
                )
            payload = code.to_bytes(3, byteorder="little")
            check_byte = calculate_eeprom_checksum(payload)
            records.append(payload + bytes((check_byte,)))

        return b"".join(records)


__all__ = [
    "BUTTON_DRAFT_SCHEMA",
    "BUTTON_DRAFT_VERSION",
    "BUTTON_MATRIX_ADDRESS",
    "BUTTON_MATRIX_LENGTH",
    "BUTTON_SLOT_COUNT",
    "ButtonActionOption",
    "ButtonSettingsDraft",
    "ButtonSlotDraft",
    "available_static_actions",
    "decode_button_action",
    "label_for_hardware_code",
]
