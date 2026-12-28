"""Explicit live apply entry points for the confirmed non-Main-RGB groups."""

from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass
from math import isfinite
from typing import Callable

from phantom_control.device import find_phantom
from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
from phantom_control.protocol.dpi_draft import DpiSettingsDraft
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft
from phantom_control.protocol.eeprom import collect_eeprom_readback_range
from phantom_control.protocol.eeprom_reader import EepromReader
from phantom_control.protocol.eeprom_transaction import (
    EepromReadModifyWritePlan,
    EepromTransactionResult,
    EepromTransactionService,
)
from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.read_plan import (
    build_eeprom_range_readback_plan,
    build_eeprom_read_plan,
)
from phantom_control.protocol.sensor_draft import SensorSettingsDraft
from phantom_control.protocol.write_plans import (
    build_button_write_plan,
    build_dpi_write_plan,
    build_dpi_effect_write_plan,
    build_logo_rgb_write_plan,
    build_matugen_dpi_color_write_plan,
    build_sensor_write_plan,
    encode_dpi_color,
)
from phantom_control.protocol.live_main_rgb import main_rgb_transaction_lock
from phantom_control.transport.hidraw import HidrawTransport


class DeviceLiveApplyError(RuntimeError):
    """The operation was refused or could not be verified."""


@dataclass(frozen=True, slots=True)
class DeviceLiveApplyOutcome:
    plan: EepromReadModifyWritePlan
    result: EepromTransactionResult | None

    @property
    def already_current(self) -> bool:
        return self.result is None

    @property
    def verified(self) -> bool:
        return self.result is None or self.result.verified


def _timeout(value, name: str) -> float:
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not isfinite(value) or value <= 0:
        raise ValueError(f"{name} must be a finite positive number")
    return float(value)


def _open_if01():
    devices = [item for item in find_phantom() if item.interface_number == 1]
    if not devices:
        raise DeviceLiveApplyError("Интерфейс управления Phantom PRO (IF01) не найден")
    if len(devices) != 1:
        raise DeviceLiveApplyError(
            "Найдено несколько интерфейсов IF01; автоматический выбор отменён: "
            + ", ".join(str(item.path) for item in devices)
        )
    device = devices[0]
    if not device.accessible:
        raise PermissionError(f"Нет RW-доступа к {device.path}; установите udev-правило")
    return HidrawTransport(device)


def _read_regions(transport, keys: Sequence[str], timeout: float) -> dict[str, bytes]:
    from phantom_control.protocol.profiles import EEPROM_REGIONS

    canonical_plan = build_eeprom_read_plan()
    selected: dict[tuple[int, int], object] = {}
    for key in keys:
        region = EEPROM_REGIONS[key]
        for request in build_eeprom_range_readback_plan(
            region.address,
            region.length,
            plan=canonical_plan,
        ):
            selected[(request.address, request.length)] = request
    requests = tuple(selected[key] for key in sorted(selected))
    reader = EepromReader(transport, response_timeout=timeout, max_unrelated_reports=256)
    responses = tuple(reader.read_chunk(request) for request in requests)
    return {
        key: collect_eeprom_readback_range(
            EEPROM_REGIONS[key].address,
            EEPROM_REGIONS[key].length,
            responses,
        )
        for key in keys
    }


def _apply(
    plan_builder: Callable[..., EepromReadModifyWritePlan],
    draft,
    *,
    snapshot_keys: Sequence[str],
    ack_timeout: float = 1.0,
    readback_timeout: float = 1.0,
    progress: Callable[[str], None] | None = None,
) -> DeviceLiveApplyOutcome:
    with main_rgb_transaction_lock():
        if progress:
            progress("Поиск интерфейса управления IF01…")
        with _open_if01() as transport:
            with transport.protocol_session():
                if progress:
                    progress("Чтение подтверждённых EEPROM-регионов…")
                snapshot = _read_regions(transport, snapshot_keys, readback_timeout)
                plan = plan_builder(draft, snapshot=snapshot)
                if not plan.changed:
                    if progress:
                        progress("Целевые значения уже совпадают с EEPROM · запись не требуется")
                    return DeviceLiveApplyOutcome(plan=plan, result=None)
                if progress:
                    progress(f"{plan.label}: preflight, одноразовые EEPROM Write (0x07) и read-back…")
                result = EepromTransactionService(
                    transport,
                    ack_timeout=ack_timeout,
                    readback_timeout=readback_timeout,
                ).execute(plan)
                if progress:
                    progress(f"{plan.label}: транзакция завершена · {result.state.value}")
                return DeviceLiveApplyOutcome(plan=plan, result=result)


def apply_dpi_draft(draft: DpiSettingsDraft, **kwargs) -> DeviceLiveApplyOutcome:
    if not isinstance(draft, DpiSettingsDraft):
        raise TypeError("draft must be a DpiSettingsDraft")
    return _apply(
        build_dpi_write_plan, draft,
        snapshot_keys=("dpi_stage_count", "dpi_selection", "dpi_settings", "dpi_colors"),
        **kwargs,
    )


def apply_dpi_indicator_color(color_hex: str, **kwargs) -> DeviceLiveApplyOutcome:
    """Apply one Matugen color to every configured DPI indicator."""
    if not isinstance(color_hex, str):
        raise TypeError("color_hex must be a string")
    # Validate before opening HID or reading the device.
    encode_dpi_color(color_hex.upper())
    return _apply(
        build_matugen_dpi_color_write_plan,
        color_hex,
        snapshot_keys=("dpi_stage_count", "dpi_colors"),
        **kwargs,
    )


def apply_dpi_effect_draft(
    draft: DpiEffectSettingsDraft,
    **kwargs,
) -> DeviceLiveApplyOutcome:
    if not isinstance(draft, DpiEffectSettingsDraft):
        raise TypeError("draft must be a DpiEffectSettingsDraft")
    return _apply(
        build_dpi_effect_write_plan,
        draft,
        snapshot_keys=("dpi_effect_profile",),
        **kwargs,
    )


def apply_logo_rgb_draft(draft: LightingSettingsDraft, **kwargs) -> DeviceLiveApplyOutcome:
    if not isinstance(draft, LightingSettingsDraft):
        raise TypeError("draft must be a LightingSettingsDraft")
    return _apply(
        build_logo_rgb_write_plan, draft,
        snapshot_keys=("logo_rgb",),
        **kwargs,
    )


def apply_sensor_draft(draft: SensorSettingsDraft, **kwargs) -> DeviceLiveApplyOutcome:
    if not isinstance(draft, SensorSettingsDraft):
        raise TypeError("draft must be a SensorSettingsDraft")
    return _apply(
        build_sensor_write_plan, draft,
        snapshot_keys=(
            "polling_rate", "lod", "fix_line", "ripple", "motion_sync",
            "debounce", "sleep_time", "light_off_on_move",
        ),
        **kwargs,
    )


def apply_button_draft(draft: ButtonSettingsDraft, **kwargs) -> DeviceLiveApplyOutcome:
    if not isinstance(draft, ButtonSettingsDraft):
        raise TypeError("draft must be a ButtonSettingsDraft")
    return _apply(
        build_button_write_plan, draft,
        snapshot_keys=("key_matrix",),
        **kwargs,
    )


__all__ = [
    "DeviceLiveApplyError",
    "DeviceLiveApplyOutcome",
    "apply_button_draft",
    "apply_dpi_draft",
    "apply_dpi_effect_draft",
    "apply_dpi_indicator_color",
    "apply_logo_rgb_draft",
    "apply_sensor_draft",
]
