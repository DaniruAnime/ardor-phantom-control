"""Read-only EEPROM profile models for ARDOR GAMING Phantom PRO.

This module intentionally contains parsers only. It does not serialize profile
writes or communicate with a HID device. Unknown EEPROM structures stay opaque
until their field layout is established from the original driver.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import IntEnum

from phantom_control.protocol.dpi_effect_codes import (
    dpi_effect_light_index,
    dpi_effect_mode_label,
)
from phantom_control.protocol.eeprom import (
    EepromReadResponse,
    collect_eeprom_readback_range,
)


EEPROM_SIZE = 0x10000
EEPROM_CHECKSUM_SEED = 0x55


def _validate_read_response(
    response: EepromReadResponse,
    *,
    region: EepromRegion,
) -> bytes:
    """Validate status/address/length before interpreting response data."""
    if response.vendor_response.report_id != 0x09:
        raise ValueError(
            f"Unexpected EEPROM Input Report ID: "
            f"0x{response.vendor_response.report_id:02X}"
        )
    if response.vendor_response.command_id != 0x08:
        raise ValueError(
            f"Unexpected EEPROM response command: "
            f"0x{response.vendor_response.command_id:02X}"
        )
    if not response.succeeded:
        raise ValueError(
            f"EEPROM read failed with status 0x{response.status:02X}"
        )
    if response.address != region.address:
        raise ValueError(
            f"{region.name} address mismatch: received 0x{response.address:04X}, "
            f"expected 0x{region.address:04X}"
        )
    if response.length != region.length:
        raise ValueError(
            f"{region.name} length mismatch: received {response.length}, "
            f"expected {region.length}"
        )
    if len(response.data) != region.length:
        raise ValueError(
            f"{region.name} data length mismatch: received {len(response.data)}, "
            f"expected {region.length}"
        )
    return response.data


def _assemble_read_responses(
    responses: tuple[EepromReadResponse, ...] | list[EepromReadResponse],
    *,
    region: EepromRegion,
) -> bytes:
    """Join contiguous EEPROM read chunks into one documented region.

    The original driver reads in chunks no larger than 10 bytes. Responses
    must arrive in ascending address order with no gaps, overlaps, or excess
    bytes; this helper does not perform I/O.
    """
    if not responses:
        raise ValueError(f"No EEPROM responses supplied for {region.name}")

    expected_address = region.address
    assembled = bytearray()
    for response in responses:
        if response.vendor_response.report_id != 0x09:
            raise ValueError("Unexpected EEPROM Input Report ID")
        if response.vendor_response.command_id != 0x08:
            raise ValueError("Unexpected EEPROM response command")
        if not response.succeeded:
            raise ValueError(
                f"EEPROM read failed with status 0x{response.status:02X}"
            )
        if response.address != expected_address:
            raise ValueError(
                f"EEPROM chunk address mismatch: received 0x{response.address:04X}, "
                f"expected 0x{expected_address:04X}"
            )
        if not 1 <= response.length <= 10:
            raise ValueError("EEPROM chunk length must be between 1 and 10 bytes")
        if len(response.data) != response.length:
            raise ValueError("EEPROM chunk data length does not match its header")
        if len(assembled) + response.length > region.length:
            raise ValueError(f"EEPROM chunks exceed {region.name} region length")

        assembled.extend(response.data)
        expected_address += response.length

    if len(assembled) != region.length:
        raise ValueError(
            f"Incomplete {region.name} region: received {len(assembled)} bytes, "
            f"expected {region.length}"
        )
    return bytes(assembled)


@dataclass(frozen=True, slots=True)
class EepromRegion:
    """A documented EEPROM span; `evidence` records why its size is known."""

    name: str
    address: int
    length: int
    evidence: str

    def __post_init__(self) -> None:
        if not self.name.strip():
            raise ValueError("EEPROM region name must not be empty")
        if not 0 <= self.address < EEPROM_SIZE:
            raise ValueError("EEPROM region address is outside 0x0000..0xFFFF")
        if self.length <= 0:
            raise ValueError("EEPROM region length must be positive")
        if self.address + self.length > EEPROM_SIZE:
            raise ValueError("EEPROM region exceeds the address space")

    @property
    def end_address(self) -> int:
        """Exclusive end address."""
        return self.address + self.length

    def parse_opaque(self, data: bytes) -> "OpaqueEepromBlock":
        """Preserve a region whose internal field layout is not yet known."""
        if len(data) != self.length:
            raise ValueError(
                f"{self.name} requires {self.length} bytes, received {len(data)}"
            )
        return OpaqueEepromBlock(region=self, data=bytes(data))


# The spans below are based on the original driver's profile labels and/or
# concrete ReadEEPROM calls. They do not imply that every byte is understood.
EEPROM_REGIONS: dict[str, EepromRegion] = {
    "polling_rate": EepromRegion(
        name="Polling rate",
        address=0x0000,
        length=0x02,
        evidence=(
            "Writer 0x0044F6C0 stores a selector at 0x00 and 0x55-selector "
            "at 0x01; loader 0x0040E1B0 maps selectors 1/2/4/8 to 1000/500/250/125"
        ),
    ),
    "dpi_stage_count": EepromRegion(
        name="DPI stage count",
        address=0x0002,
        length=0x02,
        evidence=(
            "The driver's 0x0040E1B0 loader uses EEPROM image byte 0x02 as "
            "the loop bound; apply path 0x00410361..0x00410388 writes a two-byte "
            "value/complement pair at address 0x02"
        ),
    ),
    "lod": EepromRegion(
        name="LOD state",
        address=0x000A,
        length=0x02,
        evidence=(
            "Apply path 0x004103E4..0x00410414 writes the state byte and "
            "0x55-state at EEPROM address 0x0A; values 1 and 2 are produced by UI mapping"
        ),
    ),
    "dpi_selection": EepromRegion(
        name="DPI selection",
        address=0x0004,
        length=0x02,
        evidence=(
            "Read/write call sites use address 0x04 and a 2-byte block; "
            "the second byte is written as 0x55 minus the selected index"
        ),
    ),
    "dpi_settings": EepromRegion(
        name="DPI settings",
        address=0x000C,
        length=0x20,
        evidence=(
            "GetProfile label 0x0C..0x2B and decoder 0x0040E687..0x0040E790: "
            "eight 4-byte X/Y/packed/CRC records"
        ),
    ),
    "dpi_colors": EepromRegion(
        name="DPI colors",
        address=0x002C,
        length=0x20,
        evidence=(
            "GetProfile label 0x2C..0x4B and writer 0x0044F1D0: "
            "eight 4-byte RGB/checksum records"
        ),
    ),
    "dpi_effect_profile": EepromRegion(
        name="DPI effect profile",
        address=0x004C,
        length=0x06,
        evidence=(
            "Apply path 0x00410072..0x004100D7 writes three value/complement "
            "pairs (6 bytes); OnDeviceBehavior LPARAM=6 calls ReadEEPROM at "
            "0x4C with length 0x06. The broader GetProfile text label "
            "0x4C..0x53 is not used as a read/write length by these paths."
        ),
    ),
    "logo_rgb": EepromRegion(
        name="Logo RGB",
        address=0x0054,
        length=0x0A,
        evidence="OnDeviceBehavior re-reads 10 bytes from EEPROM address 0x54",
    ),
    "logo_rgb_mode_overlay": EepromRegion(
        name="Logo RGB mode overlay",
        address=0x0058,
        length=0x02,
        evidence=(
            "Apply path 0x00410141..0x00410158 writes mode=0 and complement "
            "at 0x58 when Logo RGB is turned off; these are bytes +4..+5 of "
            "the 10-byte Logo RGB block at 0x54, not a separate EEPROM region"
        ),
    ),
    "key_matrix": EepromRegion(
        name="KeyMatrix",
        address=0x0060,
        length=0x40,
        evidence=(
            "GetProfile label 0x60..0x9F; loader iterates 16 little-endian DWORD "
            "hardware-code slots and routes low-byte 0x06 through macro lookup"
        ),
    ),
    "main_rgb": EepromRegion(
        name="Main RGB",
        address=0x00A0,
        length=0x08,
        evidence="OnDeviceBehavior re-reads 8 bytes from EEPROM address 0xA0",
    ),
    "debounce": EepromRegion(
        name="Debounce",
        address=0x00A9,
        length=0x02,
        evidence="Apply path 0x004104BA..0x004104E0 writes value/complement at 0xA9",
    ),
    "motion_sync": EepromRegion(
        name="Motion Sync",
        address=0x00AB,
        length=0x02,
        evidence=(
            "High-confidence driver cross-reference: Cfg.ini key ShowMotionSync "
            "gates control ID 0xAB; its state is copied to profile field +0x77C; "
            "the change handler sets apply flag 0x2000; apply path "
            "0x004105BD..0x004105E3 writes that field and its 0x55 complement "
            "to EEPROM 0xAB. No direct PAW3395 register mapping is established."
        ),
    ),
    "sleep_time": EepromRegion(
        name="Sleep timeout",
        address=0x00AD,
        length=0x02,
        evidence=(
            "Apply path 0x004104FE..0x00410535 writes input divided by 10 "
            "and its complement at 0xAD"
        ),
    ),
    "fix_line": EepromRegion(
        name="FixLine / Angle Snapping",
        address=0x00AF,
        length=0x02,
        evidence="Apply path 0x00410432..0x00410458 writes value/complement at 0xAF",
    ),
    "ripple": EepromRegion(
        name="Ripple Control",
        address=0x00B1,
        length=0x02,
        evidence="Apply path 0x00410476..0x0041049C writes value/complement at 0xB1",
    ),
    "light_off_on_move": EepromRegion(
        name="Turn off light on moving",
        address=0x00B3,
        length=0x02,
        evidence="Apply path 0x00410579..0x0041059F writes value/complement at 0xB3",
    ),
}


def calculate_eeprom_checksum(data: bytes) -> int:
    """Calculate the byte checksum used by identified EEPROM sub-blocks."""
    return (EEPROM_CHECKSUM_SEED - sum(data)) & 0xFF


@dataclass(frozen=True, slots=True)
class OpaqueEepromBlock:
    """An EEPROM span preserved byte-for-byte without guessing its fields."""

    region: EepromRegion
    data: bytes

    def __post_init__(self) -> None:
        if len(self.data) != self.region.length:
            raise ValueError(
                f"{self.region.name} requires {self.region.length} bytes, "
                f"received {len(self.data)}"
            )

    @property
    def address(self) -> int:
        return self.region.address


# Lookup tables used by the original RGB profile decoder/encoder.
MAIN_RGB_BRIGHTNESS_CODES_STANDARD = (
    0xFF, 0xE6, 0xD2, 0xBE, 0xAA, 0x96, 0x82, 0x6E, 0x46, 0x28,
)
MAIN_RGB_BRIGHTNESS_CODES_MODE_0 = (
    10, 9, 8, 7, 6, 5, 4, 3, 2, 1,
)
MAIN_RGB_SPEED_CODES_STANDARD = (
    0x2D, 0x32, 0x4B, 0x64, 0x7D, 0x96, 0xAF, 0xC8, 0xE1, 0xFF,
)
MAIN_RGB_SPEED_CODES_MODE_0 = (
    0x48, 0x5C, 0x70, 0x84, 0x98, 0xAC, 0xC0, 0xD4, 0xE8, 0xFC,
)


class MainRgbMode(IntEnum):
    """EEPROM mode codes for Main RGB (raw EEPROM byte 0)."""

    MODE_1 = 0x02
    MODE_2 = 0x01
    MODE_3 = 0x00
    MODE_4 = 0x03
    MODE_5 = 0x05
    MODE_6 = 0x07
    OFF = 0x04

    def localized_label(self, locale: str = "ru") -> str:
        """Return the driver's localized label from Russian/en text.xml.

        Labels are only established for Main RGB modes. Logo RGB has a
        different mode domain and is intentionally not mapped here.
        """
        language = _normalize_locale(locale)
        return _MAIN_RGB_MODE_LABELS[language][self]


def _normalize_locale(locale: str) -> str:
    normalized = locale.replace("_", "-").split("-", 1)[0].lower()
    if normalized not in ("ru", "en"):
        raise ValueError(f"Unsupported locale {locale!r}; use 'ru' or 'en'")
    return normalized


_MAIN_RGB_MODE_LABELS = {
    "ru": {
        MainRgbMode.MODE_1: "Стабильная",
        MainRgbMode.MODE_2: "Дыхание",
        MainRgbMode.MODE_3: "Поток",
        MainRgbMode.MODE_4: "Неон",
        MainRgbMode.MODE_5: "Бег",
        MainRgbMode.MODE_6: "Цветное дыхание",
        MainRgbMode.OFF: "Выкл.",
    },
    "en": {
        MainRgbMode.MODE_1: "Steady",
        MainRgbMode.MODE_2: "Breathing",
        MainRgbMode.MODE_3: "Streaming",
        MainRgbMode.MODE_4: "Neon",
        MainRgbMode.MODE_5: "Single color flow",
        MainRgbMode.MODE_6: "Colorful breathing",
        MainRgbMode.OFF: "OFF",
    },
}


_MAIN_RGB_UI_MODE_INDEX = {
    MainRgbMode.MODE_1: 1,
    MainRgbMode.MODE_2: 2,
    MainRgbMode.MODE_3: 3,
    MainRgbMode.MODE_4: 4,
    MainRgbMode.MODE_5: 5,
    MainRgbMode.MODE_6: 6,
    MainRgbMode.OFF: 0,
}


@dataclass(frozen=True, slots=True)
class LedParamDefaults:
    """Six-field LEDParam default from Cfg.ini.

    The driver parses six comma-separated values into globals at 0x602848:
    mode, speed selection, brightness selection, red, green, blue.
    These are UI defaults, not a live EEPROM snapshot.
    """

    mode_index: int
    speed_index: int
    brightness_index: int
    red: int
    green: int
    blue: int

    @classmethod
    def parse(cls, value: str) -> "LedParamDefaults":
        parts = [part.strip() for part in value.split(",")]
        if len(parts) != 6:
            raise ValueError("LEDParam must contain exactly 6 comma-separated values")
        try:
            values = tuple(int(part, 0) for part in parts)
        except ValueError as exc:
            raise ValueError("LEDParam values must be valid integers") from exc
        return cls(*values)

    def __post_init__(self) -> None:
        if not 0 <= self.mode_index <= 6:
            raise ValueError("LEDParam mode index must be in range 0..6")
        if not 1 <= self.speed_index <= 10:
            raise ValueError("LEDParam speed index must be in range 1..10")
        if not 1 <= self.brightness_index <= 10:
            raise ValueError("LEDParam brightness index must be in range 1..10")
        if any(not 0 <= value <= 0xFF for value in self.rgb):
            raise ValueError("LEDParam RGB components must be in range 0..255")

    @property
    def rgb(self) -> tuple[int, int, int]:
        return self.red, self.green, self.blue


@dataclass(frozen=True, slots=True)
class MainRgbProfile:
    """Decoded 8-byte Main RGB block at EEPROM address 0xA0.

    Layout confirmed by EEPROM_To_MainRGB (0x0040EB80) and the profile apply
    path (0x0040FFA8..0x00410018): mode, R, G, B, brightness code, speed code,
    checksum, one reserved/unknown byte.
    """

    mode_code: int
    red: int
    green: int
    blue: int
    brightness_code: int
    speed_code: int
    checksum: int
    reserved: int
    raw: bytes

    @classmethod
    def from_eeprom_response(cls, response: EepromReadResponse) -> "MainRgbProfile":
        data = _validate_read_response(
            response,
            region=EEPROM_REGIONS["main_rgb"],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_eeprom_responses(
        cls,
        responses: tuple[EepromReadResponse, ...] | list[EepromReadResponse],
    ) -> "MainRgbProfile":
        """Build the eight-byte profile from bounded, possibly wider read chunks.

        The canonical profile read plan obtains 0x00A0..0x00A7 from the tail of
        0x009C+10 and the 0x00A6+2 request. This method extracts that exact range
        by address, validates response correlation/status/checksums, then
        applies the Main RGB block checksum validation.
        """
        data = collect_eeprom_readback_range(0x00A0, 8, responses)
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "MainRgbProfile":
        if len(data) != EEPROM_REGIONS["main_rgb"].length:
            raise ValueError("Main RGB block must contain exactly 8 bytes")

        expected = calculate_eeprom_checksum(data[:6])
        if data[6] != expected:
            raise ValueError(
                f"Invalid Main RGB checksum: received 0x{data[6]:02X}, "
                f"expected 0x{expected:02X}"
            )

        return cls(
            mode_code=data[0],
            red=data[1],
            green=data[2],
            blue=data[3],
            brightness_code=data[4],
            speed_code=data[5],
            checksum=data[6],
            reserved=data[7],
            raw=bytes(data),
        )

    @property
    def rgb(self) -> tuple[int, int, int]:
        return (self.red, self.green, self.blue)

    @property
    def hex_color(self) -> str:
        return "#{:02X}{:02X}{:02X}".format(*self.rgb)

    @property
    def mode(self) -> MainRgbMode | None:
        try:
            return MainRgbMode(self.mode_code)
        except ValueError:
            return None

    @property
    def ui_mode_index(self) -> int | None:
        mode = self.mode
        return _MAIN_RGB_UI_MODE_INDEX.get(mode) if mode is not None else None

    @property
    def brightness_index(self) -> int | None:
        """One-based GUI selection decoded from EEPROM byte 4.

        Raw mode 0 uses the descending 10..1 table. Modes 1/3/5/7 use the
        common byte table. Raw mode 2 uses the driver's fixed UI default 1 and
        does not decode byte 4. Raw mode 4 is the special OFF mode.
        """
        if self.mode_code == MainRgbMode.MODE_1:
            return 1
        if self.mode_code == MainRgbMode.MODE_3:
            table = MAIN_RGB_BRIGHTNESS_CODES_MODE_0
        elif self.mode_code in (
            MainRgbMode.MODE_2,
            MainRgbMode.MODE_4,
            MainRgbMode.MODE_5,
            MainRgbMode.MODE_6,
        ):
            table = MAIN_RGB_BRIGHTNESS_CODES_STANDARD
        else:
            return None
        try:
            return table.index(self.brightness_code) + 1
        except ValueError:
            return None

    @property
    def speed_index(self) -> int | None:
        """One-based speed selection using the EEPROM loader's lookup table.

        The original loader (``0x0040EB80``) uses the alternate table at
        ``0x005DB56C`` only for raw mode ``0x00`` (Streaming). Raw mode
        ``0x01`` (Breathing), like the other active modes, uses the standard
        table at ``0x005DB590``. This matches the table selected by the apply
        writer for every active mode.
        """
        if self.mode_code == MainRgbMode.MODE_3:
            table = MAIN_RGB_SPEED_CODES_MODE_0
        elif self.mode_code in (
            MainRgbMode.MODE_1,
            MainRgbMode.MODE_2,
            MainRgbMode.MODE_4,
            MainRgbMode.MODE_5,
            MainRgbMode.MODE_6,
        ):
            table = MAIN_RGB_SPEED_CODES_STANDARD
        else:
            return None
        try:
            return table.index(self.speed_code) + 1
        except ValueError:
            return None


@dataclass(frozen=True, slots=True)
class LogoRgbModeSetting:
    """Two-byte mode overlay at 0x58..0x59 (Logo RGB bytes +4..+5).

    The apply path writes ``00 55`` to this overlay when disabling Logo RGB.
    Nonzero modes are written as part of the complete 10-byte profile at
    0x54. The model deliberately exposes the raw mode instead of assigning
    unverified user-facing names to Logo RGB effects.
    """

    mode_code: int
    complement: int
    raw: bytes

    @classmethod
    def from_eeprom_response(cls, response: EepromReadResponse) -> "LogoRgbModeSetting":
        data = _validate_read_response(
            response,
            region=EEPROM_REGIONS["logo_rgb_mode_overlay"],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "LogoRgbModeSetting":
        if len(data) != 2:
            raise ValueError("Logo RGB mode overlay must contain exactly 2 bytes")
        return cls(mode_code=data[0], complement=data[1], raw=bytes(data))

    @property
    def complement_valid(self) -> bool:
        return self.complement == ((0x55 - self.mode_code) & 0xFF)

    @property
    def is_off(self) -> bool:
        return self.mode_code == 0

    @property
    def mode_supported(self) -> bool:
        return 1 <= self.mode_code <= 5


@dataclass(frozen=True, slots=True)
class LogoRgbProfile:
    """Decoded 10-byte Logo RGB block at EEPROM address 0x54.

    Layout (encoder 0x0041016B..0x004101DB, decoder 0x0040EDF0):
    RGB, RGB complement/check, mode, mode complement, light code, light
    complement, speed code, speed complement.

    * Byte +6 is the light/brightness code. The encoder stores
      ``MAIN_RGB_BRIGHTNESS_CODES_STANDARD[light_index - 1]`` (table at
      0x5DB590). The decoder inverts that table only for modes 1..3; for
      modes 4..5 it stores the raw byte + 1 instead (original asymmetry).
    * Byte +8 is the speed code, stored raw. The decoder validates it as
      1..5 (log string "mode=%x, speed=%x, light=%x, ...") and zeroes it
      outside that range.

    Complement bytes are exposed as validation properties but are not
    rejected because the original loader does not validate them.
    """

    red: int
    green: int
    blue: int
    rgb_check: int
    mode_code: int
    mode_complement: int
    light_code: int
    light_complement: int
    speed_code: int
    speed_complement: int
    raw: bytes

    @classmethod
    def from_eeprom_response(cls, response: EepromReadResponse) -> "LogoRgbProfile":
        data = _validate_read_response(
            response,
            region=EEPROM_REGIONS["logo_rgb"],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "LogoRgbProfile":
        if len(data) != EEPROM_REGIONS["logo_rgb"].length:
            raise ValueError("Logo RGB block must contain exactly 10 bytes")

        return cls(
            red=data[0],
            green=data[1],
            blue=data[2],
            rgb_check=data[3],
            mode_code=data[4],
            mode_complement=data[5],
            light_code=data[6],
            light_complement=data[7],
            speed_code=data[8],
            speed_complement=data[9],
            raw=bytes(data),
        )

    @property
    def rgb(self) -> tuple[int, int, int]:
        return (self.red, self.green, self.blue)

    @property
    def hex_color(self) -> str:
        return "#{:02X}{:02X}{:02X}".format(*self.rgb)

    @property
    def mode_supported(self) -> bool:
        return 1 <= self.mode_code <= 5

    @property
    def is_off(self) -> bool:
        """The writer stores mode 0 when disabling Logo RGB."""
        return self.mode_code == 0

    @property
    def mode_state(self) -> "LogoRgbModeSetting":
        """Return the mode/complement overlay at EEPROM 0x58..0x59."""
        return LogoRgbModeSetting.from_bytes(self.raw[4:6])

    @property
    def light_index(self) -> int | None:
        """Return the driver's decoded one-based light (brightness) selection.

        For modes 1..3 the loader (0x0040EDF0) looks EEPROM byte +6 up in
        the shared brightness table at 0x5DB590 and stores index + 1;
        an unknown byte logs "Unkown Bri" and stores 1. For modes 4..5 it
        skips the lookup and stores the raw byte + 1.
        """
        if self.mode_code in (1, 2, 3):
            try:
                return MAIN_RGB_BRIGHTNESS_CODES_STANDARD.index(self.light_code) + 1
            except ValueError:
                return 1
        if self.mode_code in (4, 5):
            return self.light_code + 1
        return None

    @property
    def speed_index(self) -> int | None:
        """Return the driver's decoded Logo speed selection (EEPROM byte +8).

        The decoder validates byte +8 as 1..5 ("Unkown Speed" otherwise)
        for every active mode; the value is stored raw, without +1.
        """
        if 1 <= self.speed_code <= 5:
            return self.speed_code
        return None

    @property
    def rgb_check_valid(self) -> bool:
        return self.rgb_check == calculate_eeprom_checksum(bytes(self.rgb))

    @property
    def mode_complement_valid(self) -> bool:
        return self.mode_complement == ((0x55 - self.mode_code) & 0xFF)

    @property
    def light_complement_valid(self) -> bool:
        return self.light_complement == ((0x55 - self.light_code) & 0xFF)

    @property
    def speed_complement_valid(self) -> bool:
        return self.speed_complement == ((0x55 - self.speed_code) & 0xFF)

    @property
    def complements_valid(self) -> bool:
        return all((
            self.rgb_check_valid,
            self.mode_complement_valid,
            self.light_complement_valid,
            self.speed_complement_valid,
        ))


@dataclass(frozen=True, slots=True)
class DpiEffectProfile:
    """DPI LED Effect block at EEPROM 0x4C..0x51 (6 bytes).

    The apply path writes exactly three value/complement pairs, and the
    asynchronous refresh path requests exactly six bytes from 0x4C. The
    resource label ``0x4C..0x53`` is a broader profile label, not evidence
    that these paths read or write the final two bytes.

    ``value_0`` is the effect mode (0=OFF, 1=Steady, 2=Breathing).
    ``value_1`` is an encoded light level from the OEM ten-entry lookup table
    at 0x005DB560. ``value_2`` is the raw speed byte. The original UI labels
    its corresponding control ``ptDpiSpeed``, but the accepted speed range
    and units are not recovered.
    """

    value_0: int
    complement_0: int
    value_1: int
    complement_1: int
    value_2: int
    complement_2: int
    raw: bytes

    @classmethod
    def from_eeprom_response(cls, response: EepromReadResponse) -> "DpiEffectProfile":
        data = _validate_read_response(
            response,
            region=EEPROM_REGIONS["dpi_effect_profile"],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "DpiEffectProfile":
        if len(data) != EEPROM_REGIONS["dpi_effect_profile"].length:
            raise ValueError("DPI Effect block must contain exactly 6 bytes")
        return cls(
            value_0=data[0],
            complement_0=data[1],
            value_1=data[2],
            complement_1=data[3],
            value_2=data[4],
            complement_2=data[5],
            raw=bytes(data),
        )

    @property
    def complement_validity(self) -> tuple[bool, bool, bool]:
        return tuple(
            complement == ((0x55 - value) & 0xFF)
            for value, complement in (
                (self.value_0, self.complement_0),
                (self.value_1, self.complement_1),
                (self.value_2, self.complement_2),
            )
        )

    @property
    def effect_mode_label(self) -> str:
        return dpi_effect_mode_label(self.value_0)

    @property
    def light_index(self) -> int | None:
        return dpi_effect_light_index(self.value_1)

    @property
    def speed_code(self) -> int:
        return self.value_2


@dataclass(frozen=True, slots=True)
class DpiSelection:
    """Selected DPI stage stored at EEPROM 0x04 (index + checksum)."""

    index: int
    checksum: int
    raw: bytes

    @classmethod
    def from_eeprom_response(
        cls,
        response: EepromReadResponse,
        *,
        stage_count: int | None = None,
    ) -> "DpiSelection":
        data = _validate_read_response(
            response,
            region=EEPROM_REGIONS["dpi_selection"],
        )
        return cls.from_bytes(data, stage_count=stage_count)

    @classmethod
    def from_bytes(
        cls,
        data: bytes,
        *,
        stage_count: int | None = None,
    ) -> "DpiSelection":
        if len(data) != 2:
            raise ValueError("DPI selection block must contain exactly 2 bytes")

        expected = calculate_eeprom_checksum(data[:1])
        if data[1] != expected:
            raise ValueError(
                f"Invalid DPI selection checksum: received 0x{data[1]:02X}, "
                f"expected 0x{expected:02X}"
            )

        index = data[0]
        if stage_count is not None:
            if stage_count <= 0:
                raise ValueError("stage_count must be positive")
            if index >= stage_count:
                raise ValueError(
                    f"DPI index {index} is outside 0..{stage_count - 1}"
                )

        return cls(index=index, checksum=data[1], raw=bytes(data))


@dataclass(frozen=True, slots=True)
class DpiStageCount:
    """DPI-stage count at 0x02, stored as value plus complement.

    The profile loader uses the first byte as the loop bound for the eight
    available hardware stages. The settings-apply path writes two bytes:
    count and ``0x55 - count``. The original loader does not explicitly check
    the complement; this model validates it to detect corrupted captures.
    """

    count: int
    checksum: int
    raw: bytes

    @classmethod
    def from_eeprom_response(cls, response: EepromReadResponse) -> "DpiStageCount":
        data = _validate_read_response(
            response,
            region=EEPROM_REGIONS["dpi_stage_count"],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "DpiStageCount":
        if len(data) != 2:
            raise ValueError("DPI stage count block must contain exactly 2 bytes")
        count, checksum = data
        if count > 8:
            raise ValueError(f"DPI stage count {count} exceeds the 8 hardware slots")
        expected = calculate_eeprom_checksum(bytes((count,)))
        if checksum != expected:
            raise ValueError(
                f"Invalid DPI stage count checksum: received 0x{checksum:02X}, "
                f"expected 0x{expected:02X}"
            )
        return cls(count=count, checksum=checksum, raw=bytes(data))


@dataclass(frozen=True, slots=True)
class DpiHardwareStage:
    """One 4-byte hardware DPI record from EEPROM 0x0C..0x2B.

    Layout: X-low, Y-low, packed X/Y extension+mode flags, and a fourth byte
    called `crc` by the driver's profile log. The recovered writer emits the
    fourth byte as ``(0x55 - sum(first three)) & 0xFF``; it is retained as raw
    data and exposed for checksum validation by write planners.

    Sensor 0x3395 conversion is implemented from fcn.0040BA20. Other sensor
    conversions intentionally remain unsupported.
    """

    x_raw: int
    y_raw: int
    packed: int
    crc_byte: int
    raw: bytes

    @classmethod
    def from_bytes(cls, data: bytes) -> "DpiHardwareStage":
        if len(data) != 4:
            raise ValueError("A hardware DPI stage must contain exactly 4 bytes")

        x_low, y_low, packed, crc_byte = data
        x_raw = x_low | ((packed & 0x0C) << 6)
        y_raw = y_low | ((packed & 0xC0) << 2)
        return cls(
            x_raw=x_raw,
            y_raw=y_raw,
            packed=packed,
            crc_byte=crc_byte,
            raw=bytes(data),
        )

    @property
    def x_mode(self) -> int:
        """Two-bit X mode passed by the driver to its sensor decoder."""
        return self.packed & 0x03

    @property
    def y_mode(self) -> int:
        """Two-bit Y mode passed by the driver to its sensor decoder."""
        return (self.packed >> 4) & 0x03

    @property
    def expected_crc_byte(self) -> int:
        return calculate_eeprom_checksum(self.raw[:3])

    @property
    def checksum_valid(self) -> bool:
        return self.crc_byte == self.expected_crc_byte

    @staticmethod
    def _decode_3395(raw_value: int, mode: int) -> int:
        # fcn.0040BA20: ((raw + 1) * 0x32), doubled when BL bit 0 is set.
        value = (raw_value + 1) * 50
        return value * (2 if mode & 0x01 else 1)

    def dpi_x(self, sensor_id: int) -> int:
        """Decode X DPI for a sensor with a statically confirmed formula."""
        if sensor_id != 0x3395:
            raise NotImplementedError(
                f"DPI conversion for sensor 0x{sensor_id:04X} is not implemented"
            )
        return self._decode_3395(self.x_raw, self.x_mode)

    def dpi_y(self, sensor_id: int) -> int:
        """Decode Y DPI for a sensor with a statically confirmed formula."""
        if sensor_id != 0x3395:
            raise NotImplementedError(
                f"DPI conversion for sensor 0x{sensor_id:04X} is not implemented"
            )
        return self._decode_3395(self.y_raw, self.y_mode)


@dataclass(frozen=True, slots=True)
class DpiHardwareProfile:
    """The eight-slot DPI settings block at EEPROM address 0x0C."""

    stages: tuple[DpiHardwareStage, ...]
    unused_records: tuple[bytes, ...]
    stage_count: int
    raw: bytes

    @classmethod
    def from_eeprom_responses(
        cls,
        responses: tuple[EepromReadResponse, ...] | list[EepromReadResponse],
        *,
        stage_count: int,
    ) -> "DpiHardwareProfile":
        data = _assemble_read_responses(
            responses,
            region=EEPROM_REGIONS["dpi_settings"],
        )
        return cls.from_bytes(data, stage_count=stage_count)

    @classmethod
    def from_bytes(
        cls,
        data: bytes,
        *,
        stage_count: int,
    ) -> "DpiHardwareProfile":
        if len(data) != EEPROM_REGIONS["dpi_settings"].length:
            raise ValueError("DPI settings block must contain exactly 32 bytes")
        if not 0 <= stage_count <= 8:
            raise ValueError("stage_count must be between 0 and 8")

        records = tuple(data[i : i + 4] for i in range(0, 32, 4))
        stages = tuple(
            DpiHardwareStage.from_bytes(records[i]) for i in range(stage_count)
        )
        unused = tuple(bytes(record) for record in records[stage_count:])
        return cls(
            stages=stages,
            unused_records=unused,
            stage_count=stage_count,
            raw=bytes(data),
        )


@dataclass(frozen=True, slots=True)
class DpiColorRecord:
    """One DPI LED color record: red, green, blue, checksum."""

    red: int
    green: int
    blue: int
    checksum: int
    raw: bytes

    @classmethod
    def from_bytes(cls, data: bytes) -> "DpiColorRecord":
        if len(data) != 4:
            raise ValueError("A DPI color record must contain exactly 4 bytes")
        return cls(
            red=data[0],
            green=data[1],
            blue=data[2],
            checksum=data[3],
            raw=bytes(data),
        )

    @property
    def rgb(self) -> tuple[int, int, int]:
        return (self.red, self.green, self.blue)

    @property
    def expected_checksum(self) -> int:
        return calculate_eeprom_checksum(bytes(self.rgb))

    @property
    def checksum_valid(self) -> bool:
        """Whether the stored checksum matches the driver's write formula."""
        return self.checksum == self.expected_checksum


@dataclass(frozen=True, slots=True)
class DpiColorTable:
    """Eight 4-byte DPI color records from EEPROM address 0x2C."""

    colors: tuple[DpiColorRecord, ...]
    raw: bytes

    @classmethod
    def from_eeprom_responses(
        cls,
        responses: tuple[EepromReadResponse, ...] | list[EepromReadResponse],
    ) -> "DpiColorTable":
        data = _assemble_read_responses(
            responses,
            region=EEPROM_REGIONS["dpi_colors"],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "DpiColorTable":
        if len(data) != EEPROM_REGIONS["dpi_colors"].length:
            raise ValueError("DPI color table must contain exactly 32 bytes")
        colors = tuple(
            DpiColorRecord.from_bytes(data[i : i + 4])
            for i in range(0, 32, 4)
        )
        return cls(colors=colors, raw=bytes(data))


KEY_MATRIX_ENTRY_SIZE = 4
KEY_MATRIX_ENTRY_COUNT = 16
# The loader checks the low byte of each stored hardware DWORD for 0x06.
KEY_MATRIX_MACRO_MARKER = 0x06


@dataclass(frozen=True, slots=True)
class KeyMatrixEntry:
    """One four-byte KeyMatrix slot, preserved as a little-endian word.

    The runtime major/minor action descriptor is a separate, larger object
    produced by the driver's hardware-code-to-keyinfo converter. In the live
    Phantom PRO capture, byte 3 of every slot matches the EEPROM check formula
    applied to bytes 0..2. When that pattern validates, ``action_code`` exposes
    the lower 24-bit code while ``raw_code`` keeps the complete stored word.
    For other data the full-word interpretation is retained conservatively.
    """

    index: int
    raw: bytes

    def __post_init__(self) -> None:
        if not 0 <= self.index < KEY_MATRIX_ENTRY_COUNT:
            raise ValueError("KeyMatrix entry index must be in range 0..15")
        if len(self.raw) != KEY_MATRIX_ENTRY_SIZE:
            raise ValueError("KeyMatrix entry must contain exactly 4 bytes")
        object.__setattr__(self, "raw", bytes(self.raw))

    @property
    def raw_code(self) -> int:
        """The raw little-endian 32-bit hardware code stored in EEPROM."""
        return int.from_bytes(self.raw, byteorder="little", signed=False)

    @property
    def hardware_code(self) -> int:
        """Alias for the complete stored little-endian DWORD (lossless/raw)."""
        return self.raw_code

    @property
    def trailing_check_byte(self) -> int:
        """Fourth byte of the stored slot; retained even when unrecognized."""
        return self.raw[3]

    @property
    def expected_check_byte(self) -> int:
        """Candidate check byte derived from the first three stored bytes."""
        return calculate_eeprom_checksum(self.raw[:3])

    @property
    def check_byte_valid(self) -> bool:
        """Whether byte 3 matches the pattern seen in the live EEPROM capture.

        The pattern is emitted by the recovered KeyMatrix writer
        ``fcn.0044f580`` for each stored four-byte record.
        """
        return self.trailing_check_byte == self.expected_check_byte

    @property
    def action_code(self) -> int:
        """Code passed to the action mapper, excluding a validated check byte.

        If the trailing-byte pattern does not validate, return the original
        32-bit value rather than silently discarding data from an unknown slot.
        """
        if self.check_byte_valid:
            return self.raw_code & 0x00FFFFFF
        return self.raw_code

    @property
    def low_byte(self) -> int:
        """Low byte of the action code."""
        return self.action_code & 0xFF

    @property
    def has_macro_marker(self) -> bool:
        """Whether the loader routes this hardware code through macro lookup."""
        return self.low_byte == KEY_MATRIX_MACRO_MARKER

    def decode_action(self):
        """Decode this slot using only statically known action mappings."""
        from phantom_control.protocol.key_actions import decode_hardware_key_code

        return decode_hardware_key_code(self.action_code)


@dataclass(frozen=True, slots=True)
class KeyMatrixProfile:
    """Read-only KeyMatrix block with sixteen losslessly preserved slots.

    `records` remains available as raw four-byte strings. Each entry is
    represented as a little-endian 32-bit stored word; when its observed
    trailing check-byte pattern validates, the action mapper uses the lower
    24 bits. The runtime major/minor descriptor is not stored verbatim here.
    """

    records: tuple[bytes, ...]
    entries: tuple[KeyMatrixEntry, ...]
    raw: bytes

    @classmethod
    def from_eeprom_responses(
        cls,
        responses: tuple[EepromReadResponse, ...] | list[EepromReadResponse],
    ) -> "KeyMatrixProfile":
        data = _assemble_read_responses(
            responses,
            region=EEPROM_REGIONS["key_matrix"],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "KeyMatrixProfile":
        region = EEPROM_REGIONS["key_matrix"]
        if len(data) != region.length:
            raise ValueError("KeyMatrix block must contain exactly 64 bytes")

        entries = tuple(
            KeyMatrixEntry(
                index=index,
                raw=bytes(data[offset : offset + KEY_MATRIX_ENTRY_SIZE]),
            )
            for index, offset in enumerate(
                range(0, region.length, KEY_MATRIX_ENTRY_SIZE)
            )
        )
        records = tuple(entry.raw for entry in entries)
        return cls(records=records, entries=entries, raw=bytes(data))

    @property
    def macro_entries(self) -> tuple[KeyMatrixEntry, ...]:
        """Slots that the Windows driver's loader sends through macro parsing."""
        return tuple(entry for entry in self.entries if entry.has_macro_marker)
