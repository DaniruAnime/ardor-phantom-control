"""Offline models for configuration values used only by the Windows driver UI.

These values are intentionally separate from mouse-controller EEPROM settings.
The module does not call Windows APIs and does not change host pointer settings.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import IntEnum
from typing import ClassVar


class SystemParametersAction(IntEnum):
    """Win32 SystemParametersInfo action identifiers observed in the driver."""

    SPI_GETMOUSE = 0x0003
    SPI_SETMOUSE = 0x0004
    SPI_GETMOUSESPEED = 0x0070
    SPI_SETMOUSESPEED = 0x0071


@dataclass(frozen=True, slots=True)
class DpiStageUiLayout:
    """Geometry of the original driver's DPI-stage rows.

    The Cfg.ini key ``DPIH`` is a vertical gap in pixels, not a sensor DPI
    value. The original drawing code uses a fixed 29 px row height and advances
    the next row by ``29 + DPIH``.
    """

    dpi_h: int = 10

    ROW_HEIGHT_PX: ClassVar[int] = 29
    ROW_WIDTH_PX: ClassVar[int] = 0x186  # 390 px, SetRect right-left delta.
    ROW_COUNT: ClassVar[int] = 8
    CONFIG_KEY: ClassVar[str] = "DPIH"
    DEFAULT_VALUE: ClassVar[int] = 10
    CONFIG_SECTION_PATTERN: ClassVar[str] = "DEV_n"

    def __post_init__(self) -> None:
        if isinstance(self.dpi_h, bool) or not isinstance(self.dpi_h, int):
            raise TypeError("DPIH must be an integer number of pixels")
        if not 0 <= self.dpi_h <= 0x7FFFFFFF - self.ROW_HEIGHT_PX:
            raise ValueError("DPIH must be a non-negative 32-bit layout value")

    @classmethod
    def from_ini_value(cls, value: str | int | None) -> "DpiStageUiLayout":
        """Parse the integer returned by GetPrivateProfileInt for DPIH.

        ``None`` represents a missing key and therefore uses the driver's
        observed default of 10. String values use decimal notation, matching
        the integer profile parser used for this key.
        """

        if value is None:
            return cls(cls.DEFAULT_VALUE)
        if isinstance(value, bool):
            raise TypeError("DPIH must be an integer or decimal string, not bool")
        if isinstance(value, int):
            parsed = value
        elif isinstance(value, str):
            try:
                parsed = int(value.strip(), 10)
            except ValueError as exc:
                raise ValueError(f"Invalid decimal DPIH value: {value!r}") from exc
        else:
            raise TypeError("DPIH must be an integer, decimal string, or None")
        return cls(parsed)

    @property
    def row_height_px(self) -> int:
        return self.ROW_HEIGHT_PX

    @property
    def row_gap_px(self) -> int:
        return self.dpi_h

    @property
    def row_step_px(self) -> int:
        return self.ROW_HEIGHT_PX + self.dpi_h


@dataclass(frozen=True, slots=True)
class EnhancePrecisionSetting:
    """Windows host pointer-acceleration preference from ``[OPT]``.

    This is not a mouse EEPROM field and is not a PAW3395 sensor register.
    It models only the driver's INI value and the mouse-threshold triplet that
    its Windows callback prepares. No SystemParametersInfo call is performed.
    """

    enabled: bool = True

    CONFIG_KEY: ClassVar[str] = "EnhancePrecision"
    CONFIG_SECTION: ClassVar[str] = "OPT"
    DEFAULT_VALUE: ClassVar[int] = 1
    RESOURCE_KEY: ClassVar[str] = "tc_adv_str5"
    HOST_ONLY: ClassVar[bool] = True

    def __post_init__(self) -> None:
        if not isinstance(self.enabled, bool):
            raise TypeError("EnhancePrecision enabled state must be bool")

    @classmethod
    def from_ini_value(
        cls, value: str | int | None
    ) -> "EnhancePrecisionSetting":
        """Parse a GetPrivateProfileInt-style 0/1 value; missing means 1."""

        if value is None:
            parsed = cls.DEFAULT_VALUE
        elif isinstance(value, bool):
            raise TypeError("EnhancePrecision must be 0 or 1, not bool")
        elif isinstance(value, int):
            parsed = value
        elif isinstance(value, str):
            try:
                parsed = int(value.strip(), 10)
            except ValueError as exc:
                raise ValueError(
                    f"Invalid decimal EnhancePrecision value: {value!r}"
                ) from exc
        else:
            raise TypeError(
                "EnhancePrecision must be an integer, decimal string, or None"
            )

        if parsed not in (0, 1):
            raise ValueError("EnhancePrecision accepts only 0 or 1")
        return cls(enabled=bool(parsed))

    @property
    def mouse_thresholds(self) -> tuple[int, int, int]:
        """Return the driver's SPI_MOUSE triplet: threshold1, threshold2, accel."""

        return (6, 10, 1) if self.enabled else (0, 0, 0)

    @property
    def eeprom_address(self) -> None:
        """This host preference has no mouse EEPROM address."""

        return None


@dataclass(frozen=True, slots=True)
class DriverUiConfig:
    """The two recovered INI settings that are not device EEPROM controls."""

    dpi_stage_layout: DpiStageUiLayout = DpiStageUiLayout()
    enhance_precision: EnhancePrecisionSetting = EnhancePrecisionSetting()

    @classmethod
    def from_ini_values(
        cls,
        *,
        dpi_h: str | int | None = None,
        enhance_precision: str | int | None = None,
    ) -> "DriverUiConfig":
        return cls(
            dpi_stage_layout=DpiStageUiLayout.from_ini_value(dpi_h),
            enhance_precision=EnhancePrecisionSetting.from_ini_value(
                enhance_precision
            ),
        )
