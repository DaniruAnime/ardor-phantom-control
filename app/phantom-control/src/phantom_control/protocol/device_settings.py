"""Read-only models for non-DPI Phantom PRO device settings.

All parsers in this module operate on captured/test EEPROM bytes. The local
``to_eeprom_data`` helpers only produce a two-byte value/check byte pair; they
do not build HID reports, open hidraw, or transmit anything.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from typing import ClassVar

from phantom_control.protocol.eeprom import EepromReadResponse
from phantom_control.protocol.profiles import (
    EEPROM_REGIONS,
    _validate_read_response,
    calculate_eeprom_checksum,
)


class PollingRate(Enum):
    """Polling rates and their one-hot EEPROM selector values.

    The driver maps internal UI values 0x0125/0x0250/0x0500/0x1000 to
    EEPROM selector bytes 0x08/0x04/0x02/0x01 respectively.
    """

    HZ_125 = (125, 0x08, 0x0125)
    HZ_250 = (250, 0x04, 0x0250)
    HZ_500 = (500, 0x02, 0x0500)
    HZ_1000 = (1000, 0x01, 0x1000)

    @property
    def hz(self) -> int:
        return self.value[0]

    @property
    def eeprom_selector(self) -> int:
        return self.value[1]

    @classmethod
    def from_eeprom_selector(cls, selector: int) -> "PollingRate":
        if not 0 <= selector <= 0xFF:
            raise ValueError("Polling selector must be a byte")
        for rate in cls:
            if rate.eeprom_selector == selector:
                return rate
        raise ValueError(f"Unsupported polling-rate EEPROM selector 0x{selector:02X}")

    @classmethod
    def from_driver_code(cls, driver_code: int) -> "PollingRate":
        for rate in cls:
            if driver_code == rate.driver_code:
                return rate
        raise ValueError(f"Unsupported driver polling-rate code 0x{driver_code:X}")

    @property
    def driver_code(self) -> int:
        """Internal config/UI code used by the Windows driver."""
        return self.value[2]


@dataclass(frozen=True, slots=True)
class PollingRateSetting:
    """Polling selector at EEPROM 0x00 and its complement at 0x01."""

    rate: PollingRate
    selector: int
    checksum: int
    raw: bytes

    @classmethod
    def from_eeprom_response(
        cls, response: EepromReadResponse
    ) -> "PollingRateSetting":
        data = _validate_read_response(
            response,
            region=EEPROM_REGIONS["polling_rate"],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "PollingRateSetting":
        if len(data) != 2:
            raise ValueError("Polling-rate block must contain exactly 2 bytes")
        selector, checksum = data
        expected = calculate_eeprom_checksum(bytes((selector,)))
        if checksum != expected:
            raise ValueError(
                f"Invalid polling-rate checksum: received 0x{checksum:02X}, "
                f"expected 0x{expected:02X}"
            )
        rate = PollingRate.from_eeprom_selector(selector)
        return cls(rate=rate, selector=selector, checksum=checksum, raw=bytes(data))

    @classmethod
    def from_driver_code(cls, driver_code: int) -> "PollingRateSetting":
        rate = PollingRate.from_driver_code(driver_code)
        data = bytes((rate.eeprom_selector, calculate_eeprom_checksum(bytes((rate.eeprom_selector,)))))
        return cls.from_bytes(data)

    def to_eeprom_data(self) -> bytes:
        """Return the EEPROM value/check pair locally; performs no I/O."""
        selector = self.rate.eeprom_selector
        return bytes((selector, calculate_eeprom_checksum(bytes((selector,)))))


@dataclass(frozen=True, slots=True)
class ComplementedByteSetting:
    """A byte setting stored as ``value, (0x55 - value) & 0xFF``."""

    REGION_KEY: ClassVar[str]
    value: int
    checksum: int
    raw: bytes

    @classmethod
    def from_eeprom_response(
        cls, response: EepromReadResponse
    ) -> "ComplementedByteSetting":
        data = _validate_read_response(
            response,
            region=EEPROM_REGIONS[cls.REGION_KEY],
        )
        return cls.from_bytes(data)

    @classmethod
    def from_bytes(cls, data: bytes) -> "ComplementedByteSetting":
        if len(data) != 2:
            raise ValueError(f"{cls.__name__} block must contain exactly 2 bytes")
        value, checksum = data
        expected = calculate_eeprom_checksum(bytes((value,)))
        if checksum != expected:
            raise ValueError(
                f"Invalid {cls.__name__} checksum: received 0x{checksum:02X}, "
                f"expected 0x{expected:02X}"
            )
        return cls(value=value, checksum=checksum, raw=bytes(data))

    def to_eeprom_data(self) -> bytes:
        """Return the EEPROM value/check pair locally; performs no I/O."""
        return bytes((self.value, calculate_eeprom_checksum(bytes((self.value,)))))


@dataclass(frozen=True, slots=True)
class LodSetting(ComplementedByteSetting):
    """LOD control state at EEPROM 0x0A.

    Driver/UI mapping produces state codes 1 and 2. Their physical meanings
    (for example, exact lift-off distances) are not established here.
    """

    REGION_KEY: ClassVar[str] = "lod"

    @property
    def state_code(self) -> int:
        return self.value

    @classmethod
    def from_driver_ui_checkbox(cls, checked: bool) -> "LodSetting":
        """Map the driver's UI checkbox bool to the exact EEPROM state code.

        Static code at 0x408D5D..0x408D6A maps true -> 1 and false -> 2.
        This method does not assign physical LOD distance or high/low meaning.
        """
        if not isinstance(checked, bool):
            raise TypeError("checked must be bool")
        value = 1 if checked else 2
        checksum = calculate_eeprom_checksum(bytes((value,)))
        return cls.from_bytes(bytes((value, checksum)))

    @property
    def driver_ui_checkbox(self) -> bool | None:
        """Recover the UI checkbox only for the two states emitted by driver."""
        if self.state_code == 1:
            return True
        if self.state_code == 2:
            return False
        return None


@dataclass(frozen=True, slots=True)
class DebounceSetting(ComplementedByteSetting):
    """Debounce value at EEPROM 0xA9; the UI/config presents it in ms."""

    REGION_KEY: ClassVar[str] = "debounce"

    @property
    def milliseconds(self) -> int:
        return self.value


@dataclass(frozen=True, slots=True)
class SleepTimeSetting(ComplementedByteSetting):
    """Sleep timeout at EEPROM 0xAD; EEPROM units are 10 seconds."""

    REGION_KEY: ClassVar[str] = "sleep_time"

    @property
    def seconds(self) -> int:
        return self.value * 10


@dataclass(frozen=True, slots=True)
class FixLineSetting(ComplementedByteSetting):
    """FixLine / Angle Snapping state at EEPROM 0xAF; raw value preserved."""

    REGION_KEY: ClassVar[str] = "fix_line"


@dataclass(frozen=True, slots=True)
class RippleSetting(ComplementedByteSetting):
    """Ripple Control state at EEPROM 0xB1; raw value preserved."""

    REGION_KEY: ClassVar[str] = "ripple"


@dataclass(frozen=True, slots=True)
class LightOffOnMoveSetting(ComplementedByteSetting):
    """Turn-off-light-on-movement setting at EEPROM 0xB3."""

    REGION_KEY: ClassVar[str] = "light_off_on_move"


@dataclass(frozen=True, slots=True)
class MotionSyncSetting(ComplementedByteSetting):
    """Motion Sync checkbox state at EEPROM 0xAB.

    The semantic name is inferred with high confidence from a cross-reference
    chain in the original Windows driver:

    * the Cfg.ini key ``ShowMotionSync`` gates creation of control ID 0xAB;
    * the control's boolean state is copied to the driver's profile field
      ``[ebx + 0x77C]``;
    * the change handler sets apply flag ``0x2000``;
    * the apply path writes ``[ebp + 0x77C]`` plus its 0x55 complement to
      EEPROM address 0xAB.

    This identifies the mouse-controller EEPROM setting as Motion Sync, but
    does not establish a direct mapping to any PAW3395 SPI register.
    Values other than 0 and 1 are preserved as raw state, with ``enabled``
    returning None for those values.
    """

    REGION_KEY: ClassVar[str] = "motion_sync"

    @property
    def enabled(self) -> bool | None:
        if self.value == 0:
            return False
        if self.value == 1:
            return True
        return None

    @classmethod
    def from_checkbox(cls, checked: bool) -> "MotionSyncSetting":
        if not isinstance(checked, bool):
            raise TypeError("checked must be bool")
        value = int(checked)
        checksum = calculate_eeprom_checksum(bytes((value,)))
        return cls.from_bytes(bytes((value, checksum)))


# Backward-compatible name retained for callers of the earlier, deliberately
# opaque model. New code should use MotionSyncSetting.
UnidentifiedABSetting = MotionSyncSetting
