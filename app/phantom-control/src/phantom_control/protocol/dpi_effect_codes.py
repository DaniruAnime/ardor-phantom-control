"""Known value encodings for the OEM DPI Effect controls.

The original CAdvDlg combo contains only mode codes 1 (Steady), 2
(Breathing), and 0 (OFF). The OEM light slider exposes ten positions whose
EEPROM encodings are stored in the lookup table at 0x005DB560. The speed
control is copied to/from EEPROM as an unscaled byte; its useful UI range and
units have not been established.
"""

from __future__ import annotations

DPI_EFFECT_MODE_LABELS: dict[int, str] = {
    1: "Стабильная",
    2: "Дыхание",
    0: "Выкл.",
}

# Exact 10-byte OEM lookup table at 0x005DB560.
DPI_EFFECT_LIGHT_CODES: tuple[int, ...] = (
    0x10,
    0x1E,
    0x3C,
    0x5A,
    0x80,
    0x96,
    0xB4,
    0xD2,
    0xE6,
    0xFF,
)


def dpi_effect_mode_label(code: int) -> str:
    """Return the verified OEM label or an explicit unknown-code label."""
    return DPI_EFFECT_MODE_LABELS.get(code, f"Неизвестный режим · 0x{code:02X}")


def dpi_effect_light_index(raw_code: int) -> int | None:
    """Decode the EEPROM light byte to the OEM 1-based slider position."""
    try:
        return DPI_EFFECT_LIGHT_CODES.index(raw_code) + 1
    except ValueError:
        return None


def dpi_effect_light_code(index: int) -> int:
    """Encode a 1-based OEM light slider position to its EEPROM byte."""
    if isinstance(index, bool) or not isinstance(index, int):
        raise TypeError("DPI Effect light index must be an integer")
    if not 1 <= index <= len(DPI_EFFECT_LIGHT_CODES):
        raise ValueError("DPI Effect light index must be in range 1..10")
    return DPI_EFFECT_LIGHT_CODES[index - 1]


__all__ = [
    "DPI_EFFECT_LIGHT_CODES",
    "DPI_EFFECT_MODE_LABELS",
    "dpi_effect_light_code",
    "dpi_effect_light_index",
    "dpi_effect_mode_label",
]
