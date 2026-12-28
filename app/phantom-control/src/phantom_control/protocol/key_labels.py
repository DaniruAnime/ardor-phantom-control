"""Conservative, statically verified UI labels for KeyMatrix actions.

The original driver builds the selectable action list by pairing runtime
major/minor descriptors with localized strings loaded from text.xml. This
module records only pairs for which both the descriptor and resource key are
visible in the corresponding list-building code.

The strings are copied from the original Russian and English text.xml files.
Unknown/context-dependent descriptors deliberately have no label.
"""

from __future__ import annotations

from dataclasses import dataclass
from types import MappingProxyType
from typing import Final

from phantom_control.protocol.key_actions import DecodedKeyAction, KeyActionDecodeKind


@dataclass(frozen=True, slots=True)
class KeyActionLabel:
    """Localized UI name tied to a confirmed runtime descriptor."""

    major_code: int
    minor_code: int
    resource_key: str
    russian: str
    english: str
    evidence: str

    def display_name(self, language: str = "en") -> str:
        """Return the bundled label for ``ru`` or ``en`` language selection."""
        normalized = language.replace("_", "-").lower()
        if normalized in {"ru", "ru-ru"}:
            return self.russian
        if normalized in {"en", "en-us", "en-gb"}:
            return self.english
        raise ValueError("language must be 'ru' or 'en'")


# The descriptor tuple is (major, minor/category), matching the driver's
# runtime descriptor—not the raw 32-bit DWORD stored in KeyMatrix EEPROM.
_LABELS: dict[tuple[int, int], KeyActionLabel] = {
    (0x11, 0x01): KeyActionLabel(
        0x11, 0x01, "tc_click", "Левая клавиша", "Left button",
        "UI list builder 0x00413640 pairs descriptor 0x01000011 with tc_click.",
    ),
    (0x13, 0x01): KeyActionLabel(
        0x13, 0x01, "tc_menu", "Правая клавиша", "Right button",
        "UI list builder 0x00413640 pairs descriptor 0x01000013 with tc_menu.",
    ),
    (0x12, 0x01): KeyActionLabel(
        0x12, 0x01, "tc_middle", "Средняя клавиша", "Middle button",
        "UI list builder 0x00413640 pairs descriptor 0x01000012 with tc_middle.",
    ),
    (0x14, 0x01): KeyActionLabel(
        0x14, 0x01, "tc_forward", 'Кнопка "Вперед"', "Forward",
        "UI list builder 0x00413640 pairs descriptor 0x01000014 with tc_forward.",
    ),
    (0x15, 0x01): KeyActionLabel(
        0x15, 0x01, "tc_back", 'Кнопка "Назад"', "Back",
        "UI list builder 0x00413640 pairs descriptor 0x01000015 with tc_back.",
    ),
    (0xA1, 0x02): KeyActionLabel(
        0xA1, 0x02, "tc_combokey", "Назначение клавиш", "Key combination",
        "UI list builder 0x00413640 pairs descriptor 0x020000A1 with tc_combokey.",
    ),
    (0xA2, 0x08): KeyActionLabel(
        0xA2, 0x08, "tc_key_off", "Отключить", "Disable",
        "UI list builder 0x00413640 pairs descriptor 0x080000A2 with tc_key_off.",
    ),
    (0xA4, 0x08): KeyActionLabel(
        0xA4, 0x08, "tc_three", "Тройной клик", "Three click",
        "UI list builder 0x00413640 pairs descriptor 0x080000A4 with tc_three; the reverse decoder exposes a parameter.",
    ),
    (0xA7, 0x08): KeyActionLabel(
        0xA7, 0x08, "tc_fire", 'Кнопка "Огонь"', "Fire key",
        "UI list builder 0x00413640 pairs descriptor 0x080000A7 with tc_fire.",
    ),
    (0xA8, 0x08): KeyActionLabel(
        0xA8, 0x08, "tc_dpiadd", "DPI +", "DPI +",
        "UI list builder 0x00414640 adds descriptor 0x080000A8 with tc_dpiadd.",
    ),
    (0xA9, 0x08): KeyActionLabel(
        0xA9, 0x08, "tc_dpisub", "DPI -", "DPI -",
        "UI list builder 0x00414640 adds descriptor 0x080000A9 with tc_dpisub.",
    ),
    (0xAA, 0x08): KeyActionLabel(
        0xAA, 0x08, "tc_dpiloop", "Цикл DPI", "DPI Loop",
        "UI list builder 0x00414640 adds descriptor 0x080000AA with tc_dpiloop.",
    ),
    (0xAC, 0x08): KeyActionLabel(
        0xAC, 0x08, "tc_reportsw", "Переключение частоты опроса", "Polling rate switch",
        "UI list builder 0x00413640 pairs descriptor 0x080000AC with tc_reportsw.",
    ),
    (0xB0, 0x08): KeyActionLabel(
        0xB0, 0x08, "tc_prosw", "Переключение профилей", "Profile Switch",
        "UI list builder 0x00413640 pairs descriptor 0x080000B0 with tc_prosw.",
    ),
    # The inverse converter returns (major=0, minor=5) for hardware DWORDs
    # routed through macro lookup (low byte 0x06). This is a category label;
    # it does not identify or decode the macro slot/body.
    (0x00, 0x05): KeyActionLabel(
        0x00, 0x05, "tc_mac_def", "Макрос", "Macro",
        "The inverse converter routes low-byte 0x06 through macro lookup; the UI has the tc_mac_def label.",
    ),
}

KEY_ACTION_LABELS: Final = MappingProxyType(_LABELS)


def label_for_descriptor(major_code: int, minor_code: int) -> KeyActionLabel | None:
    """Return a label only when the runtime descriptor is explicitly mapped."""
    if not 0 <= major_code <= 0xFFFFFF:
        raise ValueError("major_code must fit in 24 bits")
    if not 0 <= minor_code <= 0xFF:
        raise ValueError("minor_code must fit in 8 bits")
    return KEY_ACTION_LABELS.get((major_code, minor_code))


def label_for_decoded_action(action: DecodedKeyAction) -> KeyActionLabel | None:
    """Resolve a decoded EEPROM action without guessing ambiguous actions.

    In particular, hardware code 0x05 remains unlabeled because its meaning
    depends on the per-slot context even though the UI separately exposes a
    Key combination option.
    """
    if action.kind not in {
        KeyActionDecodeKind.STATIC,
        KeyActionDecodeKind.PARAMETERIZED,
        KeyActionDecodeKind.MACRO,
    }:
        return None
    if action.major_code is None or action.minor_code is None:
        return None
    return label_for_descriptor(action.major_code, action.minor_code)
