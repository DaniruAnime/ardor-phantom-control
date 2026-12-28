"""Convert a captured DeviceProfile into safe local editor drafts.

Only blocks that pass their model validation are imported. Unknown or invalid
values remain in the underlying lossless DeviceProfile and are reported as
warnings; no default values are substituted.
"""

from __future__ import annotations

from dataclasses import dataclass

from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
from phantom_control.protocol.device_profile import DeviceProfile
from phantom_control.protocol.device_settings import (
    DebounceSetting,
    FixLineSetting,
    LightOffOnMoveSetting,
    LodSetting,
    MotionSyncSetting,
    PollingRateSetting,
    RippleSetting,
    SleepTimeSetting,
)
from phantom_control.protocol.dpi_draft import DpiSettingsDraft, DpiStageDraft
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft
from phantom_control.protocol.lighting_draft import LightingSettingsDraft
from phantom_control.protocol.profiles import (
    DpiColorTable,
    DpiHardwareProfile,
    DpiSelection,
    DpiStageCount,
    KeyMatrixProfile,
    LogoRgbProfile,
    MainRgbProfile,
)
from phantom_control.protocol.sensor_draft import SensorSettingsDraft


@dataclass(frozen=True, slots=True)
class DeviceProfileDraftImport:
    """Validated sections that can be copied into the existing GUI editors."""

    dpi: DpiSettingsDraft | None
    dpi_effect: DpiEffectSettingsDraft | None
    lighting: LightingSettingsDraft | None
    buttons: ButtonSettingsDraft | None
    sensor: SensorSettingsDraft | None
    warnings: tuple[str, ...]

    @property
    def available_sections(self) -> tuple[str, ...]:
        names: list[str] = []
        if self.dpi is not None:
            names.append("DPI")
        if self.dpi_effect is not None:
            names.append("DPI Effect")
        if self.lighting is not None:
            names.append("Подсветка")
        if self.buttons is not None:
            names.append("Кнопки")
        if self.sensor is not None:
            names.append("Сенсор")
        return tuple(names)


def _bool_state(value: int | None) -> bool | None:
    """Interpret only the driver's boolean byte values 0 and 1."""
    if value == 0:
        return False
    if value == 1:
        return True
    return None


def drafts_from_device_profile(profile: DeviceProfile) -> DeviceProfileDraftImport:
    """Build editor drafts from a captured EEPROM profile without HID I/O."""
    if not isinstance(profile, DeviceProfile):
        raise TypeError("profile must be DeviceProfile")

    decoded, decode_errors = profile.decode()
    warnings: list[str] = [f"{key}: {message}" for key, message in decode_errors.items()]

    dpi_draft: DpiSettingsDraft | None = None
    dpi_effect_draft: DpiEffectSettingsDraft | None = None
    stage_count = decoded.get("dpi_stage_count")
    dpi_profile = decoded.get("dpi_settings")
    dpi_colors = decoded.get("dpi_colors")
    if isinstance(stage_count, DpiStageCount) and stage_count.count > 0 and isinstance(dpi_profile, DpiHardwareProfile):
        if isinstance(dpi_colors, DpiColorTable):
            selected_colors = dpi_colors.colors[:stage_count.count]
            if all(color.checksum_valid for color in selected_colors):
                try:
                    stages = tuple(
                        DpiStageDraft(
                            x_cpi=hardware_stage.dpi_x(profile.identity.sensor_id or 0),
                            y_cpi=hardware_stage.dpi_y(profile.identity.sensor_id or 0),
                            color_hex="#{:02X}{:02X}{:02X}".format(*color.rgb),
                        )
                        for hardware_stage, color in zip(
                            dpi_profile.stages,
                            selected_colors,
                            strict=True,
                        )
                    )
                    selection = decoded.get("dpi_selection")
                    active_index = selection.index if isinstance(selection, DpiSelection) else None
                    dpi_draft = DpiSettingsDraft(
                        stages=stages,
                        active_stage_index=active_index,
                        source="eeprom-capture",
                    )
                except (ValueError, NotImplementedError, TypeError) as exc:
                    warnings.append(f"DPI не перенесён в редактор: {exc}")
            else:
                warnings.append("DPI не перенесён: checksum одной или нескольких DPI-цветовых записей неверна")
        else:
            warnings.append("DPI не перенесён: таблица цветов отсутствует или не прошла проверку")
    elif "dpi_settings" in profile.raw_regions:
        warnings.append("DPI не перенесён: нет корректного количества/профиля ступеней")

    dpi_effect = decoded.get("dpi_effect_profile")
    if dpi_effect is not None:
        if all(dpi_effect.complement_validity):
            dpi_effect_draft = DpiEffectSettingsDraft.from_values(
                (dpi_effect.value_0, dpi_effect.value_1, dpi_effect.value_2),
                source="eeprom-capture",
            )
        else:
            warnings.append(
                "DPI Effect не перенесён: неверная value/complement пара"
            )

    main_rgb = decoded.get("main_rgb")
    logo_rgb = decoded.get("logo_rgb")
    lighting_draft: LightingSettingsDraft | None = None
    if isinstance(main_rgb, MainRgbProfile) or isinstance(logo_rgb, LogoRgbProfile):
        lighting_draft = LightingSettingsDraft.from_profiles(
            main=main_rgb if isinstance(main_rgb, MainRgbProfile) else None,
            logo=logo_rgb if isinstance(logo_rgb, LogoRgbProfile) else None,
            source="eeprom-capture",
        )

    key_matrix = decoded.get("key_matrix")
    buttons_draft = (
        ButtonSettingsDraft.from_key_matrix(key_matrix, source="eeprom-capture")
        if isinstance(key_matrix, KeyMatrixProfile)
        else None
    )

    polling = decoded.get("polling_rate")
    lod = decoded.get("lod")
    fix_line = decoded.get("fix_line")
    ripple = decoded.get("ripple")
    motion_sync = decoded.get("motion_sync")
    debounce = decoded.get("debounce")
    sleep_time = decoded.get("sleep_time")
    light_off = decoded.get("light_off_on_move")

    sensor_values = {
        "polling_rate_hz": polling.rate.hz if isinstance(polling, PollingRateSetting) else None,
        "lod_eeprom_state": lod.state_code if isinstance(lod, LodSetting) and lod.state_code in (1, 2) else None,
        "angle_snap_enabled": _bool_state(fix_line.value) if isinstance(fix_line, FixLineSetting) else None,
        "ripple_control_enabled": _bool_state(ripple.value) if isinstance(ripple, RippleSetting) else None,
        "motion_sync_enabled": motion_sync.enabled if isinstance(motion_sync, MotionSyncSetting) else None,
        "debounce_ms": debounce.milliseconds if isinstance(debounce, DebounceSetting) else None,
        "sleep_seconds": sleep_time.seconds if isinstance(sleep_time, SleepTimeSetting) else None,
        "light_off_on_move": _bool_state(light_off.value) if isinstance(light_off, LightOffOnMoveSetting) else None,
    }
    sensor_draft: SensorSettingsDraft | None
    if any(value is not None for value in sensor_values.values()):
        safe_values: dict[str, object] = {}
        for key, value in sensor_values.items():
            try:
                SensorSettingsDraft(**{key: value})
            except (ValueError, TypeError) as exc:
                warnings.append(f"Сенсорный параметр {key} не перенесён: {exc}")
                safe_values[key] = None
            else:
                safe_values[key] = value
        sensor_draft = SensorSettingsDraft(**safe_values)
    else:
        sensor_draft = None

    if profile.identity.cid is None or profile.identity.mid is None:
        warnings.append(
            "CID/MID не запрашивались при создании EEPROM-снимка: их можно получить отдельной командой CheckPsd (0x01)"
        )
    if profile.identity.sensor_id is not None:
        warnings.append(
            f"Sensor ID 0x{profile.identity.sensor_id:04X} взят из конфигурации оригинального драйвера, а не прочитан из мыши"
        )
    warnings.append(
        "KeyMatrix содержит 16 EEPROM-слотов; соответствие каждого слота физической кнопке корпуса не установлено"
    )
    warnings.append(
        "LOD перенесён как EEPROM-код 1/2; расстояние 1/2 мм через контроллер не подтверждено"
    )

    return DeviceProfileDraftImport(
        dpi=dpi_draft,
        dpi_effect=dpi_effect_draft,
        lighting=lighting_draft,
        buttons=buttons_draft,
        sensor=sensor_draft,
        warnings=tuple(warnings),
    )


__all__ = ["DeviceProfileDraftImport", "drafts_from_device_profile"]
