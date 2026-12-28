"""Local-only RGB lighting drafts for ARDOR GAMING Phantom PRO.

This module models user proposals and importable driver defaults. It never
sends HID reports. Its Main RGB encoder is a pure offline transformation that
produces the seven EEPROM data bytes recovered from the original driver; it
does not wrap them in a Feature Report or transmit them. Main RGB and Logo RGB
remain separate because their firmware layouts and supported mode domains
differ.
"""

from __future__ import annotations

import json
import re
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Any, Mapping, Sequence

from phantom_control.driver_config import DriverConfiguration, DriverLedDefaults, load_driver_ini
from phantom_control.protocol.eeprom import (
    EepromReadResponse,
    EepromReadRequest,
    EepromWriteRequest,
    collect_eeprom_readback_range,
)
from phantom_control.protocol.read_plan import (
    EepromReadPlan,
    build_eeprom_range_readback_plan,
)
from phantom_control.protocol.profiles import (
    LogoRgbProfile,
    MainRgbMode,
    MainRgbProfile,
    MAIN_RGB_BRIGHTNESS_CODES_MODE_0,
    MAIN_RGB_BRIGHTNESS_CODES_STANDARD,
    MAIN_RGB_SPEED_CODES_MODE_0,
    MAIN_RGB_SPEED_CODES_STANDARD,
    calculate_eeprom_checksum,
)

LIGHTING_DRAFT_SCHEMA = "phantom-control-lighting-draft"
LIGHTING_DRAFT_VERSION = 1
_COLOR_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")

_MAIN_UI_INDEX_TO_MODE = {
    0: MainRgbMode.OFF,
    1: MainRgbMode.MODE_1,
    2: MainRgbMode.MODE_2,
    3: MainRgbMode.MODE_3,
    4: MainRgbMode.MODE_4,
    5: MainRgbMode.MODE_5,
    6: MainRgbMode.MODE_6,
}


def encode_main_rgb_write_block(
    draft: "LightingSettingsDraft",
    *,
    current_profile: MainRgbProfile | None = None,
) -> bytes:
    """Encode the seven Main RGB EEPROM bytes without performing I/O.

    The regular driver path (`0x0040FFA8..0x00410018`) writes
    ``mode, R, G, B, brightness, speed, checksum`` at `0xA0`. Mode `0x00`
    uses its dedicated brightness/speed lookup tables; the other active modes
    use the common tables. Mode `0x02` (Steady) has a fixed brightness
    selection of 1 in the driver UI.

    OFF (`0x04`) is a read-modify-write operation in the original driver:
    it reads the existing seven-byte block, changes only the mode byte, and
    recalculates the checksum. Therefore ``current_profile`` is mandatory
    for OFF and its RGB/brightness/speed values are preserved.

    The returned bytes are only an offline data block. No HID report is built
    and no device is opened or modified.
    """
    if not isinstance(draft, LightingSettingsDraft):
        raise TypeError("draft must be a LightingSettingsDraft")

    mode = draft.main_mode
    if mode is None:
        raise ValueError("Main RGB mode is not selected")

    if mode is MainRgbMode.OFF:
        if current_profile is None:
            raise ValueError("OFF mode requires the current Main RGB EEPROM block")
        if not isinstance(current_profile, MainRgbProfile):
            raise TypeError("current_profile must be a MainRgbProfile")
        # Re-parse the raw snapshot so a hand-constructed dataclass cannot
        # bypass the original block length/checksum validation.
        current = MainRgbProfile.from_bytes(current_profile.raw)
        data = bytearray(current.raw[:7])
        data[0] = int(MainRgbMode.OFF)
        data[6] = calculate_eeprom_checksum(bytes(data[:6]))
        return bytes(data)

    if draft.main_color_hex is None:
        raise ValueError("Main RGB color is not selected")
    if draft.main_speed_index is None:
        raise ValueError("Main RGB speed is not selected")

    rgb = bytes.fromhex(draft.main_color_hex[1:])
    if mode is MainRgbMode.MODE_1:
        # The original profile loader does not decode brightness in Steady
        # mode and presents the control at its fixed first position.
        if draft.main_brightness_index not in (None, 1):
            raise ValueError("Steady mode uses fixed brightness selection 1")
        brightness_index = 1
    else:
        if draft.main_brightness_index is None:
            raise ValueError("Main RGB brightness is not selected")
        brightness_index = draft.main_brightness_index

    if mode is MainRgbMode.MODE_3:
        brightness_table = MAIN_RGB_BRIGHTNESS_CODES_MODE_0
        speed_table = MAIN_RGB_SPEED_CODES_MODE_0
    else:
        brightness_table = MAIN_RGB_BRIGHTNESS_CODES_STANDARD
        speed_table = MAIN_RGB_SPEED_CODES_STANDARD

    data = bytearray((
        int(mode),
        *rgb,
        brightness_table[brightness_index - 1],
        speed_table[draft.main_speed_index - 1],
    ))
    data.append(calculate_eeprom_checksum(bytes(data)))
    assert len(data) == 7
    return bytes(data)


def build_main_rgb_write_request(
    draft: "LightingSettingsDraft",
    *,
    current_profile: MainRgbProfile | None = None,
) -> EepromWriteRequest:
    """Build an offline Main RGB EEPROM request for address ``0x00A0``.

    The encoder preserves the driver's seven-byte Main RGB layout. For OFF,
    ``current_profile`` is required so the existing color/brightness/speed
    fields are retained. The returned object only serializes a report; no
    transport method sends it.
    """
    return EepromWriteRequest(
        address=0x00A0,
        data=encode_main_rgb_write_block(
            draft,
            current_profile=current_profile,
        ),
    )


@dataclass(frozen=True, slots=True)
class MainRgbReadbackAssessment:
    """Offline comparison of an entire eight-byte Main RGB profile snapshot.

    The writer changes bytes 0xA0..0xA6. Byte 0xA7 is reserved/unknown and is
    not written, but the canonical post-write read-back also checks that it
    remains equal to the pre-write snapshot.
    """

    expected_profile: bytes
    actual_profile: bytes
    address: int = 0x00A0

    def __post_init__(self) -> None:
        if not isinstance(self.expected_profile, (bytes, bytearray, memoryview)):
            raise TypeError("expected_profile must be bytes-like")
        if not isinstance(self.actual_profile, (bytes, bytearray, memoryview)):
            raise TypeError("actual_profile must be bytes-like")
        expected = bytes(self.expected_profile)
        actual = bytes(self.actual_profile)
        if len(expected) != 8 or len(actual) != 8:
            raise ValueError("Main RGB read-back profiles must contain exactly 8 bytes")
        if self.address != 0x00A0:
            raise ValueError("Main RGB read-back address must be 0x00A0")
        object.__setattr__(self, "expected_profile", expected)
        object.__setattr__(self, "actual_profile", actual)

    @property
    def matches(self) -> bool:
        """Whether all seven written bytes and the reserved byte match."""
        return self.expected_profile == self.actual_profile

    @property
    def first_mismatch_address(self) -> int | None:
        """First differing absolute EEPROM address, or None when identical."""
        for offset, (expected, actual) in enumerate(
            zip(self.expected_profile, self.actual_profile)
        ):
            if expected != actual:
                return self.address + offset
        return None

    @property
    def checksum_valid(self) -> bool:
        """Whether the actual read-back checksum matches bytes 0..5."""
        return self.actual_profile[6] == calculate_eeprom_checksum(
            self.actual_profile[:6]
        )

    @property
    def reserved_byte_preserved(self) -> bool:
        """Whether EEPROM byte 0xA7 remains equal to the pre-write snapshot."""
        return self.actual_profile[7] == self.expected_profile[7]

    @property
    def verified(self) -> bool:
        """Data verification status; a write ACK alone cannot set this flag."""
        return self.matches and self.checksum_valid and self.reserved_byte_preserved


@dataclass(frozen=True, slots=True)
class MainRgbReadModifyWritePlan:
    """Offline plan for a complete Main RGB read-modify-write transaction.

    A valid eight-byte pre-write profile is mandatory. The resulting write is
    exactly seven bytes at 0x00A0; the unknown byte at 0x00A7 is preserved and
    excluded from the write. Post-write verification covers all eight bytes
    using canonical, already-approved EEPROM read requests.

    This plan does not send the write or issue the read-back requests.
    """

    current_profile: MainRgbProfile
    write_request: EepromWriteRequest
    expected_profile: bytes
    readback_requests: tuple[EepromReadRequest, ...]

    def __post_init__(self) -> None:
        if not isinstance(self.current_profile, MainRgbProfile):
            raise TypeError("current_profile must be a MainRgbProfile")
        current = MainRgbProfile.from_bytes(self.current_profile.raw)
        object.__setattr__(self, "current_profile", current)

        if not isinstance(self.write_request, EepromWriteRequest):
            raise TypeError("write_request must be an EepromWriteRequest")
        if self.write_request.address != 0x00A0 or self.write_request.length != 7:
            raise ValueError("Main RGB write request must cover 7 bytes at 0x00A0")

        if not isinstance(self.expected_profile, (bytes, bytearray, memoryview)):
            raise TypeError("expected_profile must be bytes-like")
        expected = bytes(self.expected_profile)
        if len(expected) != 8:
            raise ValueError("expected Main RGB profile must contain exactly 8 bytes")
        if expected[:7] != self.write_request.data:
            raise ValueError("expected profile does not match the seven-byte write")
        if expected[7] != current.reserved:
            raise ValueError("expected profile must preserve the reserved byte")
        MainRgbProfile.from_bytes(expected)
        object.__setattr__(self, "expected_profile", expected)

        try:
            requests = tuple(self.readback_requests)
        except TypeError as exc:
            raise TypeError("readback_requests must be a sequence") from exc
        if not requests or any(
            not isinstance(item, EepromReadRequest) for item in requests
        ):
            raise TypeError("readback_requests must contain EepromReadRequest values")
        object.__setattr__(self, "readback_requests", requests)

        # Prove at construction time that the selected canonical reads cover
        # every byte, including the untouched reserved byte at 0x00A7.
        cursor = 0x00A0
        for request in sorted(requests, key=lambda item: item.address):
            request_end = request.address + request.length
            if request_end <= cursor:
                continue
            if request.address > cursor:
                break
            cursor = max(cursor, request_end)
            if cursor >= 0x00A8:
                break
        if cursor < 0x00A8:
            raise ValueError(
                "read-back requests must cover the complete Main RGB profile "
                "0x00A0..0x00A7"
            )

    def assess_readback(
        self,
        responses: EepromReadResponse | Sequence[EepromReadResponse],
    ) -> MainRgbReadbackAssessment:
        """Compare independent post-write responses against the full profile."""
        if isinstance(responses, EepromReadResponse):
            items = (responses,)
        else:
            try:
                items = tuple(responses)
            except TypeError as exc:
                raise TypeError(
                    "responses must be an EepromReadResponse or a sequence of them"
                ) from exc
        allowed = {
            (request.address, request.length)
            for request in self.readback_requests
        }
        selected_items: list[EepromReadResponse] = []
        for item in items:
            if not isinstance(item, EepromReadResponse):
                raise TypeError("all read-back items must be EepromReadResponse values")
            if (
                isinstance(item.address, bool)
                or not isinstance(item.address, int)
                or isinstance(item.length, bool)
                or not isinstance(item.length, int)
            ):
                raise TypeError("read-back response address and length must be integers")
            if (item.address, item.length) in allowed:
                selected_items.append(item)
                continue
            overlaps_main_rgb = (
                item.address < 0x00A8
                and item.address + item.length > 0x00A0
            )
            if overlaps_main_rgb:
                raise ValueError(
                    "Main RGB read-back response does not match a selected canonical request"
                )
            # Full-device read captures may contain other canonical chunks; they
            # are unrelated to this profile range and are ignored by the verifier.
        actual = collect_eeprom_readback_range(0x00A0, 8, selected_items)
        return MainRgbReadbackAssessment(
            expected_profile=self.expected_profile,
            actual_profile=actual,
        )


def build_main_rgb_read_modify_write_plan(
    draft: "LightingSettingsDraft",
    *,
    current_profile: MainRgbProfile,
    read_plan: EepromReadPlan | None = None,
) -> MainRgbReadModifyWritePlan:
    """Build a safe, offline full-profile update and independent read-back plan.

    The current snapshot is re-parsed to validate its exact size and checksum.
    For active modes, omitted draft fields inherit their decoded UI values from
    the snapshot; supplied fields override them. The inherited UI indexes are
    re-encoded through the destination mode's lookup tables. If the current
    snapshot cannot decode a required selector, the caller must supply it.
    OFF changes only mode/checksum. The eighth reserved byte is retained in the
    expected profile but never written. Canonical post-write reads cover all 8 bytes.
    """
    if not isinstance(draft, LightingSettingsDraft):
        raise TypeError("draft must be a LightingSettingsDraft")
    if not isinstance(current_profile, MainRgbProfile):
        raise TypeError("current_profile must be a MainRgbProfile")

    current = MainRgbProfile.from_bytes(current_profile.raw)
    mode = draft.main_mode if draft.main_mode is not None else current.mode
    if mode is None:
        raise ValueError(
            "current Main RGB mode is unknown; select a supported mode explicitly"
        )

    if mode is MainRgbMode.OFF:
        if any((draft.main_color_hex, draft.main_brightness_index, draft.main_speed_index)):
            raise ValueError(
                "Main RGB OFF cannot apply color/brightness/speed edits; select an active mode"
            )
        # The original OFF path preserves all six current profile bytes except
        # mode/checksum.
        resolved_draft = LightingSettingsDraft(
            main_mode_code=int(MainRgbMode.OFF),
            source=draft.source,
        )
    else:
        color = draft.main_color_hex or current.hex_color
        if mode is MainRgbMode.MODE_1:
            brightness_index = 1
        else:
            brightness_index = (
                draft.main_brightness_index
                if draft.main_brightness_index is not None
                else current.brightness_index
            )
            if brightness_index is None:
                raise ValueError(
                    "current Main RGB brightness is unknown; select brightness explicitly"
                )
        speed_index = (
            draft.main_speed_index
            if draft.main_speed_index is not None
            else current.speed_index
        )
        if speed_index is None:
            raise ValueError(
                "current Main RGB speed is unknown; select speed explicitly"
            )
        resolved_draft = LightingSettingsDraft(
            main_mode_code=int(mode),
            main_color_hex=color,
            main_brightness_index=brightness_index,
            main_speed_index=speed_index,
            source=draft.source,
        )

    write_request = build_main_rgb_write_request(
        resolved_draft,
        current_profile=current,
    )
    expected_profile = write_request.data + bytes((current.reserved,))
    # Validate that the planned eight-byte profile is internally consistent.
    MainRgbProfile.from_bytes(expected_profile)
    readback_requests = build_eeprom_range_readback_plan(
        0x00A0,
        8,
        plan=read_plan,
    )
    return MainRgbReadModifyWritePlan(
        current_profile=current,
        write_request=write_request,
        expected_profile=expected_profile,
        readback_requests=readback_requests,
    )


def _optional_index(value: int | None, name: str) -> None:
    if value is None:
        return
    if isinstance(value, bool) or not isinstance(value, int):
        raise TypeError(f"{name} must be an integer or None")
    if not 1 <= value <= 10:
        raise ValueError(f"{name} must be between 1 and 10")


def _optional_color(value: str | None, name: str) -> None:
    if value is None:
        return
    if not isinstance(value, str) or not _COLOR_RE.fullmatch(value):
        raise ValueError(f"{name} must use #RRGGBB format or be None")


@dataclass(frozen=True, slots=True)
class LightingSettingsDraft:
    """Independent Main RGB and Logo RGB settings, always local-only.

    ``None`` means unknown/not selected. It never implies a live device value.
    Logo mode labels are intentionally generic because the original driver
    mode domain 1..5 has been found, but all five effect names have not.
    """

    main_mode_code: int | None = None
    main_color_hex: str | None = None
    main_brightness_index: int | None = None
    main_speed_index: int | None = None
    logo_mode_code: int | None = None
    logo_color_hex: str | None = None
    logo_light_index: int | None = None
    logo_speed_index: int | None = None
    source: str = "manual-draft"

    def __post_init__(self) -> None:
        if self.main_mode_code is not None:
            if isinstance(self.main_mode_code, bool) or not isinstance(self.main_mode_code, int):
                raise TypeError("main_mode_code must be an integer or None")
            try:
                MainRgbMode(self.main_mode_code)
            except ValueError as exc:
                raise ValueError("unsupported Main RGB mode code") from exc
        if self.logo_mode_code is not None:
            if isinstance(self.logo_mode_code, bool) or not isinstance(self.logo_mode_code, int):
                raise TypeError("logo_mode_code must be an integer or None")
            if not 0 <= self.logo_mode_code <= 5:
                raise ValueError("Logo RGB mode code must be between 0 and 5")

        _optional_color(self.main_color_hex, "main_color_hex")
        _optional_color(self.logo_color_hex, "logo_color_hex")
        _optional_index(self.main_brightness_index, "main_brightness_index")
        _optional_index(self.main_speed_index, "main_speed_index")
        _optional_index(self.logo_light_index, "logo_light_index")
        _optional_index(self.logo_speed_index, "logo_speed_index")
        if self.main_mode_code == int(MainRgbMode.MODE_1) and self.main_brightness_index not in (None, 1):
            raise ValueError("Main RGB steady mode uses fixed brightness level 1")
        if self.logo_speed_index is not None and not 1 <= self.logo_speed_index <= 5:
            raise ValueError("Logo RGB speed index must be between 1 and 5")
        if not isinstance(self.source, str) or not self.source.strip():
            raise ValueError("source must be a non-empty string")

    @classmethod
    def unknown(cls) -> "LightingSettingsDraft":
        """Start with no values claimed as read from the mouse."""
        return cls(source="unknown-not-read-from-device")

    @classmethod
    def from_led_defaults(
        cls,
        defaults: DriverLedDefaults,
        *,
        source: str = "driver-cfg-ledparam-template",
    ) -> "LightingSettingsDraft":
        """Import the original [OPT].LEDParam values as a Main RGB template.

        LEDParam mode is the driver's UI index (0=off, 1..6=effect index).
        Speed/brightness are one-based UI selections. Logo RGB has no
        corresponding LEDParam in the currently recovered configuration and
        therefore remains unknown.
        """
        if not isinstance(defaults, DriverLedDefaults):
            raise TypeError("defaults must be DriverLedDefaults")
        mode = _MAIN_UI_INDEX_TO_MODE.get(defaults.mode)
        if mode is None:
            raise ValueError(f"unsupported LEDParam mode index: {defaults.mode}")
        if not 1 <= defaults.speed <= 10:
            raise ValueError("LEDParam speed index must be between 1 and 10")
        if not 1 <= defaults.brightness <= 10:
            raise ValueError("LEDParam brightness index must be between 1 and 10")
        color = "#{:02X}{:02X}{:02X}".format(defaults.red, defaults.green, defaults.blue)
        return cls(
            main_mode_code=int(mode),
            main_color_hex=color,
            main_brightness_index=(1 if mode == MainRgbMode.MODE_1 else defaults.brightness),
            main_speed_index=defaults.speed,
            source=source,
        )

    @classmethod
    def from_driver_configuration(
        cls,
        configuration: DriverConfiguration,
    ) -> "LightingSettingsDraft":
        defaults = configuration.options.led_defaults
        if defaults is None:
            raise ValueError("Cfg.ini does not contain [OPT].LEDParam")
        return cls.from_led_defaults(defaults)

    @classmethod
    def from_driver_ini(cls, path: str | Path) -> "LightingSettingsDraft":
        return cls.from_driver_configuration(load_driver_ini(path))

    @classmethod
    def from_profiles(
        cls,
        *,
        main: MainRgbProfile | None = None,
        logo: LogoRgbProfile | None = None,
        source: str = "eeprom-capture",
    ) -> "LightingSettingsDraft":
        """Create a draft from already parsed profile objects (no device I/O)."""
        if main is not None and not isinstance(main, MainRgbProfile):
            raise TypeError("main must be MainRgbProfile or None")
        if logo is not None and not isinstance(logo, LogoRgbProfile):
            raise TypeError("logo must be LogoRgbProfile or None")
        return cls(
            main_mode_code=int(main.mode) if main is not None and main.mode is not None else None,
            main_color_hex=main.hex_color if main is not None else None,
            main_brightness_index=main.brightness_index if main is not None else None,
            main_speed_index=main.speed_index if main is not None else None,
            logo_mode_code=logo.mode_code if logo is not None and 0 <= logo.mode_code <= 5 else None,
            logo_color_hex=logo.hex_color if logo is not None else None,
            # For Logo modes 4..5 the OEM decoder does not invert the light
            # lookup table; it exposes raw EEPROM byte + 1. That value is not
            # a safe 1..10 selection to feed back into the encoder, which
            # always performs the lookup. Preserve those source bytes instead.
            logo_light_index=(
                logo.light_index
                if (
                    logo is not None
                    and logo.mode_code in (1, 2, 3)
                    and logo.light_index is not None
                    and logo.light_index <= 10
                )
                else None
            ),
            logo_speed_index=logo.speed_index if logo is not None else None,
            source=source,
        )

    @property
    def main_mode(self) -> MainRgbMode | None:
        return MainRgbMode(self.main_mode_code) if self.main_mode_code is not None else None

    @property
    def main_mode_label(self) -> str | None:
        mode = self.main_mode
        return mode.localized_label("ru") if mode is not None else None

    @property
    def logo_mode_label(self) -> str | None:
        if self.logo_mode_code is None:
            return None
        if self.logo_mode_code == 0:
            return "Выкл."
        return f"Режим {self.logo_mode_code} (название не восстановлено)"

    def to_dict(self) -> dict[str, Any]:
        return {
            "schema": LIGHTING_DRAFT_SCHEMA,
            "version": LIGHTING_DRAFT_VERSION,
            "device": {
                "model": "ARDOR GAMING Phantom PRO",
                "vid": "25A7",
                "pid": "FA7B",
                "sensor": "PAW3395",
            },
            "source": self.source,
            "state": "local-draft-not-read-from-device",
            "main_rgb": {
                "mode_code": self.main_mode_code,
                "color_hex": self.main_color_hex,
                "brightness_index": self.main_brightness_index,
                "speed_index": self.main_speed_index,
            },
            "logo_rgb": {
                "mode_code": self.logo_mode_code,
                "color_hex": self.logo_color_hex,
                "light_index": self.logo_light_index,
                "speed_index": self.logo_speed_index,
            },
        }

    def to_json(self, *, indent: int = 2) -> str:
        return json.dumps(self.to_dict(), ensure_ascii=False, indent=indent) + "\n"

    @classmethod
    def from_dict(cls, payload: Mapping[str, Any]) -> "LightingSettingsDraft":
        if not isinstance(payload, Mapping):
            raise TypeError("lighting draft must be a JSON object")
        if payload.get("schema") != LIGHTING_DRAFT_SCHEMA:
            raise ValueError("unsupported lighting draft schema")
        if payload.get("version") != LIGHTING_DRAFT_VERSION:
            raise ValueError("unsupported lighting draft version")
        main = payload.get("main_rgb")
        logo = payload.get("logo_rgb")
        if not isinstance(main, Mapping) or not isinstance(logo, Mapping):
            raise ValueError("lighting draft must contain main_rgb and logo_rgb objects")
        if set(main) != {"mode_code", "color_hex", "brightness_index", "speed_index"}:
            raise ValueError("main_rgb has missing or unknown fields")
        if set(logo) not in (
            {"mode_code", "color_hex", "speed_index"},
            {"mode_code", "color_hex", "light_index", "speed_index"},
        ):
            raise ValueError("logo_rgb has missing or unknown fields")
        return cls(
            main_mode_code=main["mode_code"],
            main_color_hex=main["color_hex"],
            main_brightness_index=main["brightness_index"],
            main_speed_index=main["speed_index"],
            logo_mode_code=logo["mode_code"],
            logo_color_hex=logo["color_hex"],
            logo_light_index=logo.get("light_index"),
            logo_speed_index=logo["speed_index"],
            source=str(payload.get("source", "json-import")),
        )

    @classmethod
    def from_json(cls, text: str) -> "LightingSettingsDraft":
        try:
            payload = json.loads(text)
        except json.JSONDecodeError as exc:
            raise ValueError(f"invalid lighting draft JSON: {exc.msg}") from exc
        return cls.from_dict(payload)

    def save_json(self, path: str | Path) -> Path:
        destination = Path(path).expanduser()
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(self.to_json(), encoding="utf-8")
        return destination.resolve()

    @classmethod
    def load_json(cls, path: str | Path) -> "LightingSettingsDraft":
        return cls.from_json(Path(path).expanduser().read_text(encoding="utf-8"))


__all__ = [
    "LIGHTING_DRAFT_SCHEMA",
    "LIGHTING_DRAFT_VERSION",
    "LightingSettingsDraft",
    "encode_main_rgb_write_block",
]
