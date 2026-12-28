"""Guarded live Main RGB apply used by the Qt application.

This module performs the same safety sequence as the CLI
``main-rgb-set-color`` path:

1. discover exactly one accessible IF01 control interface;
2. open :class:`HidrawTransport` and keep one protocol session;
3. refuse stale EEPROM Read responses that predate the live snapshot;
4. read the current eight-byte Main RGB block through the canonical reads;
5. build a read-modify-write plan from the live profile;
6. skip the Feature SET when the target already matches EEPROM;
7. otherwise execute one :class:`MainRgbTransactionService` transaction with
   fresh preflight, one Feature SET (0x07), ACK handling and independent
   read-back verification.

No generic EEPROM write, command 0x09 or Logo RGB write is attempted here.
"""

from __future__ import annotations

import fcntl
import os
from contextlib import contextmanager
from dataclasses import dataclass
from math import isfinite
from pathlib import Path
from typing import Callable

from phantom_control.device import find_phantom
from phantom_control.protocol.eeprom_reader import EepromReader
from phantom_control.protocol.input_reports import read_correlated_input_report
from phantom_control.protocol.lighting_draft import (
    LightingSettingsDraft,
    MainRgbReadModifyWritePlan,
    build_main_rgb_read_modify_write_plan,
)
from phantom_control.protocol.profiles import MainRgbProfile
from phantom_control.protocol.read_plan import build_eeprom_range_readback_plan
from phantom_control.protocol.transaction_service import (
    MainRgbTransactionResult,
    MainRgbTransactionService,
)
from phantom_control.transport.hidraw import HidrawTransport


_STALE_READ_PROBE_TIMEOUT = 0.05
MAX_UNRELATED_REPORTS = 256


class MainRgbLiveApplyError(RuntimeError):
    """The operation was refused or interrupted before a verified write."""


@contextmanager
def main_rgb_transaction_lock():
    """Serialize Main RGB live operations across CLI, GUI and Matugen hooks.

    The lock path intentionally matches the lock used by the earlier Matugen
    CLI path so mixed CLI/GUI invocations cannot interleave reads, ACKs or
    EEPROM writes on the same control interface.
    """
    lock_dir = Path.home() / ".cache" / "phantom-control"
    lock_dir.mkdir(parents=True, exist_ok=True, mode=0o700)
    lock_path = lock_dir / "matugen-main-rgb.lock"
    fd = os.open(lock_path, os.O_CREAT | os.O_RDWR | os.O_CLOEXEC, 0o600)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX)
        yield
    finally:
        try:
            fcntl.flock(fd, fcntl.LOCK_UN)
        finally:
            os.close(fd)


@dataclass(frozen=True, slots=True)
class MainRgbLiveApplyOutcome:
    """Result of reading, planning and optionally writing Main RGB."""

    plan: MainRgbReadModifyWritePlan
    live_profile: MainRgbProfile
    result: MainRgbTransactionResult | None

    @property
    def already_current(self) -> bool:
        """True when no Feature SET was needed because EEPROM already matched."""
        return self.result is None

    @property
    def verified(self) -> bool:
        """True for both a verified write and an already-matching profile."""
        return self.result is None or self.result.verified

    @property
    def feature_set_attempts(self) -> int:
        if self.result is None:
            return 0
        return self.result.coordinator.feature_set_attempts


def _validate_positive_timeout(value, name: str) -> float:
    if (
        isinstance(value, bool)
        or not isinstance(value, (int, float))
        or not isfinite(value)
        or value <= 0
    ):
        raise ValueError(f"{name} must be a finite positive number")
    return float(value)


def apply_main_rgb_draft(
    draft: LightingSettingsDraft,
    *,
    ack_timeout: float = 1.0,
    readback_timeout: float = 1.0,
    progress: Callable[[str], None] | None = None,
) -> MainRgbLiveApplyOutcome:
    """Read the live Main RGB profile and apply ``draft`` when needed."""
    if not isinstance(draft, LightingSettingsDraft):
        raise TypeError("draft must be a LightingSettingsDraft")
    ack_timeout = _validate_positive_timeout(ack_timeout, "ack_timeout")
    readback_timeout = _validate_positive_timeout(readback_timeout, "readback_timeout")
    if progress is not None and not callable(progress):
        raise TypeError("progress must be callable or None")

    with main_rgb_transaction_lock():
        return _apply_main_rgb_draft_locked(
            draft,
            ack_timeout=ack_timeout,
            readback_timeout=readback_timeout,
            progress=progress,
        )


def _apply_main_rgb_draft_locked(
    draft: LightingSettingsDraft,
    *,
    ack_timeout: float,
    readback_timeout: float,
    progress: Callable[[str], None] | None,
) -> MainRgbLiveApplyOutcome:
    def report(message: str) -> None:
        if progress is not None:
            progress(message)

    report("Поиск интерфейса управления IF01…")
    control_devices = [
        device for device in find_phantom()
        if device.interface_number == 1
    ]
    if not control_devices:
        raise MainRgbLiveApplyError(
            "Интерфейс управления Phantom PRO (IF01) не найден"
        )
    if len(control_devices) != 1:
        paths = ", ".join(str(device.path) for device in control_devices)
        raise MainRgbLiveApplyError(
            "Найдено несколько интерфейсов IF01; автоматический выбор отменён: "
            + paths
        )

    device = control_devices[0]
    if not device.accessible:
        raise PermissionError(
            f"Нет RW-доступа к {device.path}; проверь udev-правило и группу uucp"
        )

    report("Открытие IF01 и чтение текущего Main RGB…")
    with HidrawTransport(device) as transport:
        # Keep the initial live snapshot and the transaction in one re-entrant
        # protocol session. MainRgbTransactionService re-enters this lock.
        with transport.protocol_session():
            stale_read = read_correlated_input_report(
                transport,
                0x09,
                0x08,
                timeout=min(_STALE_READ_PROBE_TIMEOUT, readback_timeout),
                max_unrelated_reports=MAX_UNRELATED_REPORTS,
            )
            if stale_read is not None:
                raise MainRgbLiveApplyError(
                    "Обнаружен отложенный EEPROM Read response до live-read; "
                    "обновление отменено без записи"
                )

            read_requests = build_eeprom_range_readback_plan(0x00A0, 8)
            reader = EepromReader(
                transport,
                response_timeout=readback_timeout,
                max_unrelated_reports=MAX_UNRELATED_REPORTS,
            )
            responses = tuple(
                reader.read_chunk(request) for request in read_requests
            )
            live_profile = MainRgbProfile.from_eeprom_responses(responses)

            plan = build_main_rgb_read_modify_write_plan(
                draft,
                current_profile=live_profile,
            )

            if plan.write_request.data == live_profile.raw[:7]:
                report("Целевой Main RGB уже совпадает с EEPROM · запись не требуется")
                return MainRgbLiveApplyOutcome(
                    plan=plan,
                    live_profile=live_profile,
                    result=None,
                )

            report("Свежий preflight, одна запись EEPROM 0x07 и read-back…")
            service = MainRgbTransactionService(
                transport,
                ack_timeout=ack_timeout,
                readback_timeout=readback_timeout,
            )
            result = service.execute(plan)
            report("Транзакция Main RGB завершена: " + result.state.value)
            return MainRgbLiveApplyOutcome(
                plan=plan,
                live_profile=live_profile,
                result=result,
            )


__all__ = [
    "MainRgbLiveApplyError",
    "MainRgbLiveApplyOutcome",
    "apply_main_rgb_draft",
    "main_rgb_transaction_lock",
]
