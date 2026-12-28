from __future__ import annotations

import argparse
import re
import sys
from math import isfinite

from phantom_control.device import find_phantom
from phantom_control.protocol.check_psd import (
    CheckPsdError,
    query_device_identity,
)
from phantom_control.driver_config import DriverConfigError, load_driver_ini
from phantom_control.protocol.device_profile import DeviceProfile
from phantom_control.protocol.buttons_draft import ButtonSettingsDraft
from phantom_control.protocol.dpi_draft import DpiSettingsDraft
from phantom_control.protocol.dpi_effect_draft import DpiEffectSettingsDraft
from phantom_control.protocol.dpi_effect_codes import (
    dpi_effect_light_index,
    dpi_effect_mode_label,
)
from phantom_control.protocol.eeprom_reader import EepromReader, capture_device_profile
from phantom_control.protocol.input_reports import read_correlated_input_report
from phantom_control.protocol.live_device import (
    apply_button_draft,
    apply_dpi_draft,
    apply_dpi_effect_draft,
    apply_logo_rgb_draft,
    apply_sensor_draft,
    apply_dpi_indicator_color,
)
from phantom_control.protocol.live_main_rgb import main_rgb_transaction_lock
from phantom_control.matugen import MatugenColorError, read_matugen_color
from phantom_control.protocol.local_profile import LocalConfigurationProfile
from phantom_control.protocol.lighting_draft import (
    LightingSettingsDraft,
    build_main_rgb_read_modify_write_plan,
)
from phantom_control.protocol.read_plan import (
    build_eeprom_range_readback_plan,
    build_eeprom_read_plan,
)
from phantom_control.protocol.transaction_service import MainRgbTransactionService
from phantom_control.protocol.profiles import (
    EEPROM_REGIONS,
    MainRgbMode,
    MainRgbProfile,
)
from phantom_control.protocol.sensor_draft import SensorSettingsDraft
from phantom_control.transport.hidraw import HidrawTransport


def show_devices() -> int:
    devices = find_phantom()

    if not devices:
        print("ARDOR GAMING Phantom PRO не обнаружена.")
        return 1

    print("ARDOR GAMING Phantom PRO")
    print("Поддерживаемые VID:PID: 25A7:FA7B, 25A7:FA7C")
    print()

    for device in devices:
        interface = (
            f"IF{device.interface_number:02X}"
            if device.interface_number is not None
            else "IF??"
        )

        role = {
            0: "обычный ввод мыши",
            1: "интерфейс управления",
        }.get(device.interface_number, "неизвестный интерфейс")

        access = "доступ RW" if device.accessible else "нет RW-доступа"

        print(f"  {device.path}")
        print(f"    Интерфейс: {interface} ({role})")
        print(f"    Устройство: {device.name}")
        print(f"    Права: {access}")
        print()

    control = [
        device for device in devices
        if device.interface_number == 1
    ]

    if control:
        print(f"Интерфейс управления найден: {control[0].path}")
    else:
        print("Интерфейс управления IF01 не найден.")

    return 0


def probe_device() -> int:
    devices = [
        device for device in find_phantom()
        if device.interface_number == 1
    ]

    if not devices:
        print("Интерфейс управления IF01 не найден.")
        return 1

    if len(devices) > 1:
        print("Найдено несколько интерфейсов управления.")
        print("Автоматический выбор устройства отменён.")

        for device in devices:
            print(f"  {device.path}")

        return 1

    device = devices[0]

    try:
        with HidrawTransport(device) as transport:
            info = transport.info

            if info is None:
                raise RuntimeError("HID-информация не получена")

            print("Соединение с Phantom PRO установлено.")
            print(f"Устройство: {device.path}")
            print(f"Bus type: 0x{info.bus_type:04X}")
            print(f"VID: 0x{info.vendor_id:04X}")
            print(f"PID: 0x{info.product_id:04X}")
            print()
            print("HID-интерфейс успешно открыт.")
            print("HID-отчёты не отправлялись.")

    except (OSError, RuntimeError, ValueError) as error:
        print(f"Ошибка подключения: {error}")
        return 1

    return 0

def check_device_identity(*, response_timeout: float = 0.6) -> int:
    """Explicitly query CID/MID through the reconstructed read-only command."""
    control_devices = [
        device for device in find_phantom()
        if device.interface_number == 1
    ]
    if not control_devices:
        print("Интерфейс управления IF01 не найден.")
        return 1
    if len(control_devices) != 1:
        print("Найдено несколько интерфейсов управления IF01; запрос отменён.")
        for device in control_devices:
            print(f"  {device.path} ({device.vendor_id:04X}:{device.product_id:04X})")
        return 1

    device = control_devices[0]
    if not device.accessible:
        print(f"Нет RW-доступа к {device.path}. Проверь udev-правило и группу uucp.")
        return 1

    try:
        with HidrawTransport(device) as transport:
            identity = query_device_identity(
                transport,
                timeout=response_timeout,
            )
    except (OSError, RuntimeError, ValueError, TypeError) as error:
        print(f"Ошибка CheckPsd: {error}")
        print("Запись EEPROM не выполнялась.")
        return 1

    print("Идентификация Phantom PRO получена.")
    print(f"Устройство: {device.path}")
    print(f"VID:PID {device.vendor_id:04X}:{device.product_id:04X} (IF01)")
    print(f"CID: 0x{identity.cid:02X}")
    print(f"MID: 0x{identity.mid:02X}")
    print("Отправлена только команда CheckPsd (0x01); EEPROM не изменялась.")
    return 0


def show_descriptor() -> int:
    devices = [
        device for device in find_phantom()
        if device.interface_number == 1
    ]

    if len(devices) != 1:
        print("Не удалось однозначно определить интерфейс IF01.")
        return 1

    try:
        with HidrawTransport(devices[0]) as transport:
            descriptor = transport.get_report_descriptor()

        print(f"Device: {devices[0].path}")
        print(f"Descriptor size: {len(descriptor)} bytes")
        print()

        for offset in range(0, len(descriptor), 16):
            chunk = descriptor[offset:offset + 16]
            print(f"{offset:04X}: {chunk.hex(' ').upper()}")

        print()
        print("Дескриптор успешно прочитан.")

    except (OSError, RuntimeError, ValueError) as error:
        print(f"Ошибка чтения дескриптора: {error}")
        return 1

    return 0

def inspect_driver_config(path: str) -> int:
    """Print an offline summary of the original driver's Cfg.ini."""

    try:
        config = load_driver_ini(path)
    except DriverConfigError as error:
        print(f"Ошибка конфигурации: {error}")
        return 1

    options = config.options
    print("Конфигурация драйвера ARDOR GAMING")
    if options.title:
        print(f"Название: {options.title}")
    if options.vendor_id is not None and options.product_id is not None:
        print(f"VID:PID: {options.vendor_id:04X}:{options.product_id:04X}")
    if options.secondary_product_id is not None:
        print(f"Дополнительный PID: {options.secondary_product_id:04X}")

    if options.enhance_precision is not None:
        state = "включено" if options.enhance_precision.enabled else "выключено"
        print(f"EnhancePrecision (Windows host): {state}")
        print(f"  SPI_MOUSE thresholds: {options.enhance_precision.mouse_thresholds}")
        print("  В Linux эта настройка автоматически не применяется.")
    if options.debounce_default_ms is not None:
        print(f"Значение Debounce по умолчанию: {options.debounce_default_ms} мс")
    if options.sensor3395_ui_max is not None:
        print(f"Sensor3395Max (граница UI драйвера): {options.sensor3395_ui_max}")
    if options.led_defaults is not None:
        led = options.led_defaults
        print(
            "LEDParam defaults: "
            f"mode={led.mode}, speed={led.speed}, brightness={led.brightness}, "
            f"color={led.color.hex_rgb}"
        )

    print()
    for device in config.devices:
        print(
            f"[{device.section_name}] sensor=0x{device.sensor_id:04X}, "
            f"CID=0x{device.cid:02X}, MID=0x{device.mid:02X}"
        )
        print(
            f"DPI stages: DM={device.dpi_stage_count}; "
            f"DPIH={device.dpi_stage_layout.dpi_h}px (UI gap), "
            f"row step={device.dpi_stage_layout.row_step_px}px"
        )
        if device.default_level_raw is not None:
            print(f"DEFLEVEL (raw driver value): {device.default_level_raw}")
        print("DPI stages:")
        for index, (dpi, color) in enumerate(device.dpi_pairs, start=1):
            color_text = color.hex_rgb if color is not None else "цвет не задан"
            print(f"  {index}: {dpi} CPI — {color_text}")
        visible = [
            f"{name}={'on' if value else 'off'}"
            for name, value in device.ui_flags.items()
            if value is not None
        ]
        if visible:
            print("Элементы UI драйвера: " + ", ".join(visible))
        if device.options:
            print("Дополнительные ключи DEV-секции сохранены без интерпретации:")
            for key, value in sorted(device.options.items()):
                print(f"  {key}={value}")

    print()
    print("Режим: только чтение INI-файла; к мыши обращений не было.")
    return 0


def inspect_device_profile(path: str) -> int:
    """Inspect an exported EEPROM snapshot. This is strictly offline."""
    try:
        profile = DeviceProfile.load_json(path)
    except (OSError, ValueError) as error:
        print(f"Ошибка профиля: {error}")
        return 1

    identity = profile.identity
    print(identity.model)
    print(
        f"VID:PID {identity.vendor_id:04X}:{identity.product_id:04X}; "
        f"sensor={('0x%04X' % identity.sensor_id) if identity.sensor_id is not None else 'unknown'}; "
        f"CID/MID={('0x%02X' % identity.cid) if identity.cid is not None else '??'}/"
        f"{('0x%02X' % identity.mid) if identity.mid is not None else '??'}"
    )
    print(f"Источник: {profile.source}")
    print(f"Сохранённые EEPROM-блоки: {len(profile.raw_regions)}")
    for key, raw in profile.raw_regions.items():
        region = EEPROM_REGIONS[key]
        print(f"  {key:22s} 0x{region.address:04X} +{len(raw):02d}: {raw.hex(' ').upper()}")

    decoded, errors = profile.decode()
    print()
    print("Распознанные настройки:")
    for key, value in decoded.items():
        summary = _profile_value_summary(key, value, sensor_id=identity.sensor_id)
        print(f"  {key}: {summary}")

    if errors:
        print()
        print("Блоки, которые не удалось интерпретировать (raw-данные сохранены):")
        for key, message in errors.items():
            print(f"  {key}: {message}")

    if profile.missing_regions:
        print()
        print("Отсутствующие блоки: " + ", ".join(profile.missing_regions))

    print()
    print("Режим: только чтение JSON-снимка; к мыши обращений не было.")
    return 0



_MAIN_RGB_PREVIEW_MODES = {
    "steady": MainRgbMode.MODE_1,
    "breathing": MainRgbMode.MODE_2,
    "streaming": MainRgbMode.MODE_3,
    "neon": MainRgbMode.MODE_4,
    "single-color-flow": MainRgbMode.MODE_5,
    "colorful-breathing": MainRgbMode.MODE_6,
    "off": MainRgbMode.OFF,
}


def preview_main_rgb_write(
    capture_path: str,
    *,
    mode_name: str,
    color: str | None = None,
    brightness_index: int | None = None,
    speed_index: int | None = None,
) -> int:
    """Build and print a Main RGB write plan from a JSON capture, without HID I/O."""
    try:
        profile = DeviceProfile.load_json(capture_path)
        identity = profile.identity
        if identity.vendor_id != 0x25A7 or identity.product_id not in (0xFA7B, 0xFA7C):
            raise ValueError(
                "Capture identity is not a supported Phantom PRO (25A7:FA7B/FA7C)"
            )

        raw_main = profile.raw_regions.get("main_rgb")
        if raw_main is None:
            raise ValueError("Capture does not contain the main_rgb EEPROM region")
        current = MainRgbProfile.from_bytes(raw_main)

        mode = _MAIN_RGB_PREVIEW_MODES[mode_name]
        if mode is MainRgbMode.OFF:
            if any(value is not None for value in (color, brightness_index, speed_index)):
                raise ValueError(
                    "OFF preview changes only mode/checksum; omit --color, "
                    "--brightness and --speed"
                )
            draft = LightingSettingsDraft(
                main_mode_code=int(mode),
                source="cli-main-rgb-preview",
            )
        else:
            draft = LightingSettingsDraft(
                main_mode_code=int(mode),
                main_color_hex=color,
                main_brightness_index=brightness_index,
                main_speed_index=speed_index,
                source="cli-main-rgb-preview",
            )

        plan = build_main_rgb_read_modify_write_plan(
            draft,
            current_profile=current,
        )
        # Serialization is pure: this builds bytes but never submits a Feature SET.
        feature_report = plan.write_request.to_feature_report()
    except (OSError, ValueError, TypeError, KeyError) as error:
        print(f"Ошибка Main RGB preview: {error}")
        print("HID не открывался; EEPROM не изменялась.")
        return 1

    current_mode = (
        current.mode.localized_label("ru") if current.mode is not None else
        f"неизвестный режим 0x{current.mode_code:02X}"
    )
    target_mode = mode.localized_label("ru")
    readback = ", ".join(
        f"0x{request.address:04X}+{request.length}"
        for request in plan.readback_requests
    )

    print("Предпросмотр Main RGB EEPROM — OFFLINE")
    print(f"Файл capture: {capture_path}")
    print(
        f"Устройство: {getattr(identity, 'model', 'ARDOR GAMING Phantom PRO')} "
        f"(VID:PID {identity.vendor_id:04X}:{identity.product_id:04X})"
    )
    print(f"Источник: {profile.source}")
    print()
    print("Текущий профиль 0x00A0..0x00A7:")
    print(f"  Режим: {current_mode} (0x{current.mode_code:02X})")
    print(f"  Цвет: {current.hex_color}")
    print(
        f"  Индексы UI: яркость={current.brightness_index}, "
        f"скорость={current.speed_index}"
    )
    print(f"  Raw: {current.raw.hex(' ').upper()}")
    print(f"  EEPROM checksum: 0x{current.checksum:02X} (валидна)")
    print()
    print("Запланированный профиль:")
    print(f"  Режим: {target_mode} (0x{int(mode):02X})")
    print(f"  Цвет: {plan.expected_profile[1:4].hex().upper()}")
    print(
        f"  EEPROM brightness/speed: "
        f"0x{plan.expected_profile[4]:02X} / 0x{plan.expected_profile[5]:02X}"
    )
    print(f"  Запись 0x00A0..0x00A6 (7 байт): {plan.write_request.data.hex(' ').upper()}")
    print(
        f"  Ожидаемые 0x00A0..0x00A7 (8 байт): "
        f"{plan.expected_profile.hex(' ').upper()}"
    )
    print(f"  0x00A7 сохранён без записи: 0x{plan.expected_profile[7]:02X}")
    print(f"  EEPROM checksum: 0x{plan.write_request.data[6]:02X}")
    print()
    print("Feature Report preview (17 байт, НЕ отправлен):")
    print(f"  {feature_report.hex(' ').upper()}")
    print(f"  HID checksum: 0x{feature_report[-1]:02X}")
    print(f"Read-back plan: {readback}")
    print()
    print("Только чтение JSON и локальное построение плана.")
    print("HidrawTransport не открывался; ioctl и Feature SET не вызывались.")
    print("EEPROM не изменялась.")
    return 0



def apply_main_rgb_write(
    capture_path: str,
    *,
    mode_name: str,
    color: str | None = None,
    brightness_index: int | None = None,
    speed_index: int | None = None,
    ack_timeout: float = 1.0,
    readback_timeout: float = 1.0,
) -> int:
    """Apply one Main RGB plan through the guarded transaction service.

    This is the only CLI path that performs a Main RGB write. It requires an
    explicit --confirm-write gate in ``main`` and never calls the transport's
    private writer directly. The capture is the optimistic baseline: the
    transaction service performs a fresh eight-byte preflight and refuses to
    write if the live profile differs.
    """
    try:
        profile = DeviceProfile.load_json(capture_path)
        identity = profile.identity
        if (
            identity.vendor_id != 0x25A7
            or identity.product_id not in (0xFA7B, 0xFA7C)
        ):
            raise ValueError(
                "Capture identity is not a supported Phantom PRO (25A7:FA7B/FA7C)"
            )

        raw_main = profile.raw_regions.get("main_rgb")
        if raw_main is None:
            raise ValueError("Capture does not contain the main_rgb EEPROM region")
        current = MainRgbProfile.from_bytes(raw_main)
        mode = _MAIN_RGB_PREVIEW_MODES[mode_name]

        if mode is MainRgbMode.OFF:
            if any(value is not None for value in (color, brightness_index, speed_index)):
                raise ValueError(
                    "OFF changes only mode/checksum; omit --color, --brightness and --speed"
                )
            draft = LightingSettingsDraft(
                main_mode_code=int(mode),
                source="cli-main-rgb-apply",
            )
        else:
            draft = LightingSettingsDraft(
                main_mode_code=int(mode),
                main_color_hex=color,
                main_brightness_index=brightness_index,
                main_speed_index=speed_index,
                source="cli-main-rgb-apply",
            )

        plan = build_main_rgb_read_modify_write_plan(
            draft,
            current_profile=current,
        )
    except (OSError, ValueError, TypeError, KeyError) as error:
        print(f"Ошибка подготовки Main RGB: {error}")
        print("HID не открывался; Feature SET не отправлялся.")
        return 1

    # Discover only after capture validation. Exactly one management interface
    # is required; IF00 and any other interface are never candidates.
    control_devices = [
        device for device in find_phantom()
        if device.interface_number == 1
    ]
    if not control_devices:
        print("Интерфейс управления IF01 не найден; запись отменена.")
        return 1
    if len(control_devices) != 1:
        print("Найдено несколько интерфейсов управления IF01; запись отменена.")
        for device in control_devices:
            print(f"  {device.path} ({device.vendor_id:04X}:{device.product_id:04X})")
        return 1

    device = control_devices[0]
    if not device.accessible:
        print(f"Нет RW-доступа к {device.path}; запись отменена.")
        return 1
    if (
        device.vendor_id != identity.vendor_id
        or device.product_id != identity.product_id
    ):
        print(
            "VID/PID обнаруженного устройства не совпадает с capture; "
            "запись отменена."
        )
        print(
            f"  Capture: {identity.vendor_id:04X}:{identity.product_id:04X}; "
            f"device: {device.vendor_id:04X}:{device.product_id:04X}"
        )
        return 1

    print("Main RGB EEPROM transaction")
    print(f"Capture: {capture_path}")
    print(f"Device: {device.path} (IF01, {device.vendor_id:04X}:{device.product_id:04X})")
    print(f"Source profile: {current.raw.hex(' ').upper()}")
    print(f"Target mode: {mode.localized_label('ru')} (0x{int(mode):02X})")
    print(f"Write 0x00A0..0x00A6 (7 bytes): {plan.write_request.data.hex(' ').upper()}")
    print(f"Expected 0x00A0..0x00A7 (8 bytes): {plan.expected_profile.hex(' ').upper()}")
    print("Fresh preflight must match all 8 capture bytes before the write.")

    try:
        with HidrawTransport(device) as transport:
            # Do not inject a sender: production must use the transaction
            # service's bound, narrowly scoped transport writer.
            service = MainRgbTransactionService(
                transport,
                ack_timeout=ack_timeout,
                readback_timeout=readback_timeout,
            )
            result = service.execute(plan)
    except Exception as error:
        print(f"Ошибка Main RGB transaction: {type(error).__name__}: {error}")
        print(
            "Не запускай команду повторно до нового read-only EEPROM capture: "
            "при исключении во время транзакции доставка Feature SET может быть неоднозначной."
        )
        return 3

    state = result.state.value
    attempts = result.coordinator.feature_set_attempts
    ack_outcome = result.coordinator.ack_outcome.value
    print()
    print("Результат транзакции")
    print(f"  State: {state}")
    print(f"  Feature SET attempts: {attempts}")
    print(f"  ACK outcome: {ack_outcome}")
    if result.feature_set_result is not None:
        print(f"  Feature SET ioctl result: {result.feature_set_result}")
    if result.feature_set_error:
        print(f"  Feature SET error: {result.feature_set_error}")
    if result.ack_error:
        print(f"  ACK error: {result.ack_error}")
    if result.preflight_error:
        print(f"  Preflight error: {result.preflight_error}")
    if result.preflight_profile is not None:
        print(
            "  Fresh preflight profile: "
            f"{result.preflight_profile.raw.hex(' ').upper()}"
        )
    assessment = result.coordinator.readback_assessment
    if assessment is not None:
        print(f"  Read-back profile: {assessment.actual_profile.hex(' ').upper()}")
        print(f"  Read-back checksum valid: {assessment.checksum_valid}")
        print(f"  Reserved byte preserved: {assessment.reserved_byte_preserved}")
    if result.coordinator.error:
        print(f"  Transaction detail: {result.coordinator.error}")

    if result.verified:
        print("EEPROM подтверждена независимым read-back: VERIFIED.")
        return 0

    if attempts == 0:
        print("Feature SET не выполнялся; предварительная проверка отклонила операцию.")
        print("Исправь причину отказа и сформируй новый capture перед следующей попыткой.")
        return 2

    if state == "indeterminate":
        print(
            "Результат неопределён. НЕ повторяй запись. Сначала выполни отдельный "
            "read-only EEPROM capture и сравни фактическое состояние."
        )
        return 3

    print(
        "Запись была предпринята, но итоговый профиль не прошёл проверку. "
        "НЕ повторяй запись до отдельного read-only capture и анализа расхождения."
    )
    return 1

def inspect_local_profile(path: str) -> int:
    """Inspect an editable local preset. This never represents live EEPROM state."""
    try:
        profile = LocalConfigurationProfile.load_json(path)
    except (OSError, ValueError, TypeError) as error:
        print(f"Ошибка локального профиля: {error}")
        return 1

    print(f"Локальный профиль: {profile.name}")
    if profile.description:
        print(f"Описание: {profile.description}")
    print("Устройство: ARDOR GAMING Phantom PRO (25A7:FA7B / 25A7:FA7C, PAW3395)")
    print("Состояние: локальный черновик, не применён к мыши")
    print()
    print(f"DPI: {len(profile.dpi.stages)} ступеней")
    for index, stage in enumerate(profile.dpi.stages, start=1):
        print(f"  {index}: X={stage.x_cpi}, Y={stage.y_cpi}, color={stage.normalized_color}")
    active = profile.dpi.active_stage_index
    print(f"  Желаемая активная ступень: {active + 1 if active is not None else 'не задана'}")

    lighting = profile.lighting
    print("Подсветка:")
    print(f"  Main RGB: mode={lighting.main_mode_code}, color={lighting.main_color_hex}, "
          f"brightness={lighting.main_brightness_index}, speed={lighting.main_speed_index}")
    print(f"  Logo RGB: mode={lighting.logo_mode_code}, color={lighting.logo_color_hex}, "
           f"light={lighting.logo_light_index}, speed={lighting.logo_speed_index}")
    effect = profile.dpi_effect
    print(
        "DPI Effect: "
        + (
            f"mode={dpi_effect_mode_label(effect.value_0)} "
            f"(0x{effect.value_0:02X}), "
            f"light="
            + (
                f"level {dpi_effect_light_index(effect.value_1)}/10 "
                f"(0x{effect.value_1:02X})"
                if dpi_effect_light_index(effect.value_1) is not None
                else f"unknown 0x{effect.value_1:02X}"
            )
            + f", speed_code=0x{effect.value_2:02X}"
            if effect.selected
            else "не задан"
        )
    )

    buttons = profile.buttons
    print(f"Кнопки: {buttons.modified_count} предложенных изменений из {len(buttons.slots)} слотов")
    print(f"  Исходная матрица: {'не считана' if buttons.has_unknown_original_values else 'доступна'}")
    for slot in buttons.slots:
        if slot.is_modified:
            print(f"  Слот {slot.slot_index + 1}: 0x{slot.effective_hardware_code:08X}")

    sensor_settings = profile.sensor.to_dict()["settings"]
    selected = {key: value for key, value in sensor_settings.items() if value is not None}
    print(f"Сенсор: выбрано параметров {len(selected)} из {len(sensor_settings)}")
    for key, value in selected.items():
        print(f"  {key}: {value}")

    print()
    print("Режим: только чтение локального JSON; HID и EEPROM не использовались.")
    return 0


def apply_confirmed_draft(
    draft_path: str,
    *,
    kind: str,
    ack_timeout: float = 1.0,
    readback_timeout: float = 1.0,
) -> int:
    """Apply one local draft through the guarded generic EEPROM service."""
    loaders = {
        "dpi": DpiSettingsDraft.load_json,
        "dpi-effect": DpiEffectSettingsDraft.load_json,
        "sensor": SensorSettingsDraft.load_json,
        "buttons": ButtonSettingsDraft.load_json,
        "logo": LightingSettingsDraft.load_json,
    }
    appliers = {
        "dpi": apply_dpi_draft,
        "dpi-effect": apply_dpi_effect_draft,
        "sensor": apply_sensor_draft,
        "buttons": apply_button_draft,
        "logo": apply_logo_rgb_draft,
    }
    try:
        draft = loaders[kind](draft_path)
        outcome = appliers[kind](
            draft,
            ack_timeout=ack_timeout,
            readback_timeout=readback_timeout,
            progress=lambda message: print(message),
        )
    except (OSError, RuntimeError, ValueError, TypeError, KeyError) as error:
        print(f"Ошибка применения {kind}: {type(error).__name__}: {error}")
        print("При неясном результате не повторяйте запись до отдельного read-only capture.")
        return 1

    if outcome.already_current:
        print("Запись не выполнялась: целевые значения уже совпадают с EEPROM.")
        return 0
    result = outcome.result
    assert result is not None
    print(f"Состояние транзакции: {result.state.value}")
    if result.verified:
        print("Независимый EEPROM read-back подтвердил все запланированные регионы.")
        return 0
    print(result.error or "EEPROM read-back не подтвердил изменения.")
    print("Не повторяйте запись до отдельного read-only EEPROM capture.")
    return 3 if result.state.value == "indeterminate" else 1


def _profile_value_summary(key: str, value, *, sensor_id: int | None = None) -> str:
    if key == "polling_rate":
        return f"{value.rate.hz} Гц (EEPROM selector 0x{value.selector:02X})"
    if key == "dpi_stage_count":
        return f"{value.count} ступеней"
    if key == "dpi_selection":
        return f"активная ступень {value.index + 1} (индекс {value.index})"
    if key == "dpi_settings":
        if sensor_id != 0x3395:
            return "DPI records сохранены; преобразование для этого Sensor ID не подтверждено"
        return ", ".join(
            f"{stage.dpi_x(sensor_id)}×{stage.dpi_y(sensor_id)} CPI"
            for stage in value.stages
        ) or "нет активных ступеней"
    if key == "dpi_colors":
        return ", ".join(
            "#{:02X}{:02X}{:02X}{}".format(
                *color.rgb,
                "" if color.checksum_valid else " (checksum error)",
            )
            for color in value.colors
        )
    if key == "main_rgb":
        return f"mode=0x{value.mode_code:02X}, {value.hex_color}, speed=0x{value.speed_code:02X}, brightness=0x{value.brightness_code:02X}"
    if key == "logo_rgb":
        return f"{value.hex_color}, mode=0x{value.mode_code:02X}, speed=0x{value.speed_code:02X}, complements={'ok' if value.complements_valid else 'mismatch'}"
    if key == "lod":
        return f"EEPROM state {value.state_code}; physical distance not inferred"
    if key == "debounce":
        return f"{value.milliseconds} ms"
    if key == "sleep_time":
        return f"{value.seconds} s"
    if key == "motion_sync":
        return f"{'enabled' if value.enabled is True else 'disabled' if value.enabled is False else 'unknown'} (raw={value.value})"
    if hasattr(value, "value") and hasattr(value, "checksum"):
        return f"value=0x{value.value:02X}, complement=0x{value.checksum:02X}"
    if key == "key_matrix":
        return ", ".join(f"{entry.index}:{entry.raw_code:08X}" for entry in value.entries)
    if key == "dpi_effect_profile":
        return "values=" + ", ".join(
            f"0x{byte:02X}" for byte in (
                value.value_0, value.value_1, value.value_2
            )
        )
    if key == "logo_rgb_mode_overlay":
        return f"mode=0x{value.mode_code:02X}, complement_valid={value.complement_valid}"
    return repr(value)


def read_eeprom_device(output_path: str, *, response_timeout: float = 1.0) -> int:
    """Explicitly read documented EEPROM profile blocks from exactly one IF01."""
    control_devices = [
        device for device in find_phantom()
        if device.interface_number == 1
    ]
    if not control_devices:
        print("Интерфейс управления IF01 не найден.")
        return 1
    if len(control_devices) != 1:
        print("Найдено несколько интерфейсов IF01; чтение отменено.")
        for device in control_devices:
            print(f"  {device.path}")
        return 1

    device = control_devices[0]
    if not device.accessible:
        print(f"Нет RW-доступа к {device.path}. Проверь udev-правило и группу uucp.")
        return 1

    try:
        with HidrawTransport(device) as transport:
            result = capture_device_profile(
                transport,
                response_timeout=response_timeout,
                progress_callback=lambda current, total, request: print(
                    f"[{current:02d}/{total:02d}] 0x{request.address:04X} +{request.length}"
                ),
            )
        result.profile.save_json(output_path)
    except (OSError, RuntimeError, ValueError, TypeError) as error:
        print(f"Ошибка чтения EEPROM: {error}")
        print("Никакие команды записи не отправлялись.")
        return 1

    print()
    print("Снимок EEPROM получен.")
    print(
        f"Устройство: {device.path} (IF01, "
        f"VID:PID {device.vendor_id:04X}:{device.product_id:04X})"
    )
    print(f"Прочитано байт: {result.bytes_read}")
    print(f"Успешных ответов: {len(result.responses)} из {len(result.plan.requests)}")
    print(f"Время: {result.elapsed_seconds:.2f} с")
    print(f"Файл: {output_path}")
    print("Отправлялась только команда EEPROM Read (0x08). Записи EEPROM не было.")
    print("CheckPsd не отправлялся; CID/MID в снимке оставлены неизвестными.")
    return 0


def show_eeprom_read_plan() -> int:
    """Display an EEPROM read plan without opening the HID device."""
    plan = build_eeprom_read_plan()
    print("План чтения EEPROM ARDOR GAMING Phantom PRO")
    print(f"Логических областей: {len(plan.region_keys)}")
    print(f"Запросов: {len(plan.requests)}")
    print(f"Полезных байтов: {plan.total_bytes}")
    print(f"Максимальный размер блока: {plan.max_chunk_size} байт")
    print()
    for index, request in enumerate(plan.requests, start=1):
        print(f"{index:02d}. address=0x{request.address:04X}, length={request.length}")
    print()
    print("Это только план. Ни один HID-отчёт не отправлялся.")
    return 0




# Keep the historical test/patch point while sharing the same lock file with
# the Qt/GUI live-apply worker.
_matugen_main_rgb_lock = main_rgb_transaction_lock


def set_main_rgb_color(
    color: str,
    *,
    ack_timeout: float = 1.0,
    readback_timeout: float = 1.0,
) -> int:
    """Apply a Matugen color to the live active Main RGB mode.

    Reads the current eight-byte profile first. If RGB already matches, or the
    current mode is OFF, the writer is not invoked. Otherwise the current mode,
    brightness and speed are preserved and the regular transaction service
    performs fresh preflight, one Feature SET, ACK handling and read-back.
    """
    if not isinstance(color, str) or re.fullmatch(r"#[0-9A-Fa-f]{6}", color) is None:
        print("Некорректный цвет Matugen: ожидается #RRGGBB.")
        return 2
    color = color.upper()
    requested_rgb = tuple(bytes.fromhex(color[1:]))
    for value, name in ((ack_timeout, "ACK"), (readback_timeout, "read-back")):
        if isinstance(value, bool) or not isinstance(value, (int, float)) or not isfinite(value) or value <= 0:
            print(f"Таймаут {name} должен быть конечным положительным числом.")
            return 2

    try:
        with _matugen_main_rgb_lock():
            control_devices = [
                device for device in find_phantom()
                if device.interface_number == 1
            ]
            if not control_devices:
                print("Phantom PRO IF01 не найден; Matugen RGB не применён.")
                return 1
            if len(control_devices) != 1:
                print("Найдено несколько Phantom PRO IF01; Matugen RGB отменён.")
                for device in control_devices:
                    print(f"  {device.path} ({device.vendor_id:04X}:{device.product_id:04X})")
                return 1

            device = control_devices[0]
            if not device.accessible:
                print(f"Нет RW-доступа к {device.path}; Matugen RGB не применён.")
                return 1

            with HidrawTransport(device) as transport:
                # Keep the initial live snapshot and the subsequent transaction
                # in one re-entrant interface session. The service re-enters it.
                with transport.protocol_session():
                    stale_read = read_correlated_input_report(
                        transport,
                        0x09,
                        0x08,
                        timeout=min(0.05, readback_timeout),
                        max_unrelated_reports=256,
                    )
                    if stale_read is not None:
                        print(
                            "Обнаружен отложенный EEPROM Read response до live-read; "
                            "обновление отменено без записи."
                        )
                        return 2

                    read_requests = build_eeprom_range_readback_plan(0x00A0, 8)
                    reader = EepromReader(
                        transport,
                        response_timeout=readback_timeout,
                        max_unrelated_reports=256,
                    )
                    responses = tuple(reader.read_chunk(request) for request in read_requests)
                    current = MainRgbProfile.from_eeprom_responses(responses)

                    print("Matugen Main RGB synchronization")
                    print(
                        f"Device: {device.path} (IF01, "
                        f"{device.vendor_id:04X}:{device.product_id:04X})"
                    )
                    print(f"Current profile: {current.raw.hex(' ').upper()}")
                    print(f"Requested color: {color}")

                    if current.mode is None:
                        print(
                            f"Неизвестный Main RGB mode 0x{current.mode_code:02X}; "
                            "изменение отменено."
                        )
                        return 1

                    if current.mode is MainRgbMode.OFF:
                        print("Main RGB находится в OFF. Подсветка не включается; запись пропущена.")
                        return 0

                    if current.rgb == requested_rgb:
                        print("Цвет уже установлен в EEPROM. Feature SET не отправлялся.")
                        return 0

                    brightness_index = (
                        1 if current.mode is MainRgbMode.MODE_1
                        else current.brightness_index
                    )
                    speed_index = current.speed_index
                    if brightness_index is None or speed_index is None:
                        print(
                            "Не удалось безопасно декодировать текущие селекторы "
                            "яркости/скорости; изменение отменено."
                        )
                        return 1

                    draft = LightingSettingsDraft(
                        main_mode_code=int(current.mode),
                        main_color_hex=color,
                        main_brightness_index=brightness_index,
                        main_speed_index=speed_index,
                        source="matugen-live-eeprom",
                    )
                    plan = build_main_rgb_read_modify_write_plan(
                        draft,
                        current_profile=current,
                    )
                    print(
                        "Planned write 0x00A0..0x00A6: "
                        f"{plan.write_request.data.hex(' ').upper()}"
                    )
                    print(
                        "Expected profile 0x00A0..0x00A7: "
                        f"{plan.expected_profile.hex(' ').upper()}"
                    )
                    print("Fresh preflight, one Feature SET and independent read-back follow.")

                    try:
                        service = MainRgbTransactionService(
                            transport,
                            ack_timeout=ack_timeout,
                            readback_timeout=readback_timeout,
                        )
                        result = service.execute(plan)
                    except Exception as error:
                        print(
                            f"Ошибка транзакции: {type(error).__name__}: {error}",
                            file=sys.stderr,
                        )
                        print(
                            "Доставка Feature SET может быть неоднозначной. "
                            "Не повторяй запись до отдельного read-only EEPROM capture."
                        )
                        return 3

                    print(f"State: {result.state.value}")
                    print(f"Feature SET attempts: {result.coordinator.feature_set_attempts}")
                    print(f"ACK outcome: {result.coordinator.ack_outcome.value}")
                    if result.feature_set_error:
                        print(f"Feature SET error: {result.feature_set_error}")
                    if result.ack_error:
                        print(f"ACK error: {result.ack_error}")
                    if result.preflight_error:
                        print(f"Preflight error: {result.preflight_error}")
                    assessment = result.coordinator.readback_assessment
                    if assessment is not None:
                        print(f"Read-back: {assessment.actual_profile.hex(' ').upper()}")
                        print(f"Read-back checksum valid: {assessment.checksum_valid}")
                        print(f"Reserved byte preserved: {assessment.reserved_byte_preserved}")

                    if result.verified:
                        print("Matugen Main RGB verified by independent EEPROM read-back.")
                        return 0
                    if result.coordinator.feature_set_attempts == 0:
                        print("Запись не выполнялась: transaction preflight отклонил изменение.")
                        return 1
                    if result.state.value == "indeterminate":
                        print(
                            "Результат неопределён. Не повторяй запись до отдельного "
                            "read-only EEPROM capture."
                        )
                        return 3
                    print(
                        "Read-back не подтвердил целевой профиль. Не повторяй запись "
                        "до отдельного read-only EEPROM capture."
                    )
                    return 3
    except (OSError, RuntimeError, ValueError, TypeError) as error:
        print(f"Matugen Phantom PRO error: {type(error).__name__}: {error}", file=sys.stderr)
        return 1


def set_dpi_indicator_color(
    color: str,
    *,
    ack_timeout: float = 1.0,
    readback_timeout: float = 1.0,
) -> int:
    """Apply one Matugen color to every configured DPI indicator stage."""
    if not isinstance(color, str) or re.fullmatch(r"#[0-9A-Fa-f]{6}", color) is None:
        print("Некорректный цвет Matugen для DPI: ожидается #RRGGBB.")
        return 2
    try:
        outcome = apply_dpi_indicator_color(
            color.upper(),
            ack_timeout=ack_timeout,
            readback_timeout=readback_timeout,
            progress=print,
        )
    except (OSError, RuntimeError, ValueError, TypeError, KeyError) as error:
        print(f"Ошибка DPI-индикаторов Matugen: {type(error).__name__}: {error}")
        print("Если запись уже началась, не повторяйте её до отдельного read-only чтения EEPROM.")
        return 1

    if outcome.already_current:
        print("Все настроенные DPI-индикаторы уже используют этот цвет; запись не требовалась.")
        return 0

    result = outcome.result
    assert result is not None
    print(f"DPI indicator transaction state: {result.state.value}")
    print(f"EEPROM Write attempts: {result.feature_set_attempts}")
    if result.verified:
        print("Все настроенные DPI-индикаторы подтверждены независимым EEPROM read-back.")
        return 0
    print(result.error or "EEPROM read-back не подтвердил цвета DPI-индикаторов.")
    if result.feature_set_attempts:
        print("Результат записи может быть неоднозначным. Не повторяйте её до read-only capture.")
        return 3
    return 1


def sync_matugen_palette(
    palette_path: str | None,
    *,
    role: str = "accent",
    dry_run: bool = False,
    confirm_write: bool = False,
    ack_timeout: float = 1.0,
    readback_timeout: float = 1.0,
) -> int:
    """Resolve a Matugen palette colour and optionally apply Main RGB and DPI indicator colours.

    Palette parsing is always offline. Device discovery is deliberately
    deferred until both ``--confirm-write`` and a valid palette colour exist.
    This makes the command safe to use in status checks and desktop hooks.
    """
    try:
        resolved = read_matugen_color(palette_path, role=role)
    except (OSError, ValueError, TypeError, MatugenColorError) as error:
        print(f"Ошибка палитры Matugen: {error}")
        return 1

    fallback = " (fallback Highlight)" if resolved.fallback_used else ""
    print(f"Matugen palette: {resolved.source}")
    print(f"Цвет {resolved.role}{fallback}: {resolved.color}")

    if dry_run:
        print("Цель: Main RGB и все настроенные DPI-индикаторы.")
        print("Режим dry-run: HID не открывался, EEPROM не изменялась.")
        return 0

    if not confirm_write:
        print(
            "Для синхронизации Main RGB и DPI-индикаторов явно добавь --confirm-write. "
            "Без этого флага HID не открывается и EEPROM не изменяется."
        )
        return 2

    main_result = set_main_rgb_color(
        resolved.color,
        ack_timeout=ack_timeout,
        readback_timeout=readback_timeout,
    )
    if main_result != 0:
        print(
            "Синхронизация DPI-индикаторов не запускалась, потому что "
            "этап Main RGB не завершился успешно."
        )
        return main_result

    dpi_result = set_dpi_indicator_color(
        resolved.color,
        ack_timeout=ack_timeout,
        readback_timeout=readback_timeout,
    )
    if dpi_result != 0:
        print(
            "Main RGB обработан, но синхронизация DPI-индикаторов не завершилась. "
            "Сначала проверь EEPROM read-only; не повторяй запись вслепую."
        )
        return dpi_result

    print("Синхронизация Matugen завершена: Main RGB и настроенные DPI-индикаторы.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(
        prog="phantomctl",
        description="ARDOR GAMING Phantom PRO control utility",
    )

    subparsers = parser.add_subparsers(
        dest="command",
        required=True,
    )

    subparsers.add_parser(
        "devices",
        help="Обнаружить мышь и её HID-интерфейсы",
    )

    subparsers.add_parser(
        "probe",
        help="Проверить открытие интерфейса управления",
    )

    subparsers.add_parser(
        "descriptor",
        help="Прочитать HID Report Descriptor",
    )

    check_psd_parser = subparsers.add_parser(
        "check-psd",
        help="Получить CID/MID безопасной командой CheckPsd (0x01)",
    )
    check_psd_parser.add_argument(
        "--confirm-read-only",
        action="store_true",
        help="Подтвердить отправку только команды идентификации CheckPsd (0x01)",
    )
    check_psd_parser.add_argument(
        "--timeout",
        type=float,
        default=0.6,
        help="Таймаут ответа в секундах (по умолчанию 0.6)",
    )

    config_parser = subparsers.add_parser(
        "config-inspect",
        help="Разобрать Cfg.ini оригинального драйвера без обращения к мыши",
    )
    config_parser.add_argument("ini_path", help="Путь к Cfg.ini")

    profile_parser = subparsers.add_parser(
        "profile-inspect",
        help="Проверить и показать сохранённый JSON-снимок EEPROM без обращения к мыши",
    )
    profile_parser.add_argument("profile_path", help="Путь к JSON-снимку EEPROM")

    local_profile_parser = subparsers.add_parser(
        "local-profile-inspect",
        help="Проверить и показать локальный JSON-пресет; к мыши не обращается",
    )
    local_profile_parser.add_argument("profile_path", help="Путь к локальному JSON-пресету")

    main_rgb_preview_parser = subparsers.add_parser(
        "main-rgb-preview",
        help="Построить офлайн-предпросмотр Main RGB EEPROM без обращения к мыши",
    )
    main_rgb_preview_parser.add_argument(
        "--capture", required=True, help="Путь к JSON-снимку EEPROM"
    )
    main_rgb_preview_parser.add_argument(
        "--mode", required=True, choices=tuple(_MAIN_RGB_PREVIEW_MODES),
        help="Режим: steady, breathing, streaming, neon, single-color-flow, colorful-breathing или off",
    )
    main_rgb_preview_parser.add_argument(
        "--color", help="Цвет #RRGGBB; по умолчанию сохраняется цвет capture"
    )
    main_rgb_preview_parser.add_argument(
        "--brightness", type=int, help="Индекс яркости UI 1..10; по умолчанию наследуется"
    )
    main_rgb_preview_parser.add_argument(
        "--speed", type=int, help="Индекс скорости UI 1..10; по умолчанию наследуется"
    )

    main_rgb_apply_parser = subparsers.add_parser(
        "main-rgb-apply",
        help="Применить один Main RGB профиль через защищённую транзакцию; требует --confirm-write",
    )
    main_rgb_apply_parser.add_argument(
        "--capture", required=True, help="Путь к исходному JSON-снимку EEPROM"
    )
    main_rgb_apply_parser.add_argument(
        "--mode", required=True, choices=tuple(_MAIN_RGB_PREVIEW_MODES),
        help="Режим Main RGB",
    )
    main_rgb_apply_parser.add_argument(
        "--color", help="Цвет #RRGGBB; по умолчанию наследуется из capture"
    )
    main_rgb_apply_parser.add_argument(
        "--brightness", type=int, help="Индекс яркости UI 1..10; по умолчанию наследуется"
    )
    main_rgb_apply_parser.add_argument(
        "--speed", type=int, help="Индекс скорости UI 1..10; по умолчанию наследуется"
    )
    main_rgb_apply_parser.add_argument(
        "--ack-timeout", type=float, default=1.0,
        help="Таймаут ACK в секундах (по умолчанию 1.0)",
    )
    main_rgb_apply_parser.add_argument(
        "--readback-timeout", type=float, default=1.0,
        help="Таймаут каждого EEPROM read-back в секундах (по умолчанию 1.0)",
    )
    main_rgb_apply_parser.add_argument(
        "--confirm-write", action="store_true",
        help="Явно разрешить одну Main RGB EEPROM write операцию после preflight",
    )

    subparsers.add_parser(
        "read-plan",
        help="Показать план чтения EEPROM; команды устройству не отправляются",
    )

    eeprom_parser = subparsers.add_parser(
        "eeprom-read",
        help="Прочитать документированные EEPROM-области (только IF01, без записи)",
    )
    eeprom_parser.add_argument("--output", required=True, help="Куда сохранить JSON-снимок")
    eeprom_parser.add_argument(
        "--confirm-read-only",
        action="store_true",
        help="Подтвердить, что разрешены только read-only запросы EEPROM (0x08)",
    )
    eeprom_parser.add_argument(
        "--timeout",
        type=float,
        default=1.0,
        help="Таймаут одного ответа в секундах (по умолчанию 1.0)",
    )

    main_rgb_set_color_parser = subparsers.add_parser(
        "main-rgb-set-color",
        help="Установить цвет Matugen в текущем активном Main RGB режиме",
    )
    main_rgb_set_color_parser.add_argument(
        "--color", required=True, help="HEX-цвет #RRGGBB"
    )
    main_rgb_set_color_parser.add_argument(
        "--confirm-write", action="store_true",
        help="Разрешить Main RGB транзакцию после live-read и проверки цвета",
    )
    main_rgb_set_color_parser.add_argument(
        "--ack-timeout", type=float, default=1.0,
        help="Таймаут ACK в секундах (по умолчанию 1.0)",
    )
    main_rgb_set_color_parser.add_argument(
        "--readback-timeout", type=float, default=1.0,
        help="Таймаут EEPROM Read в секундах (по умолчанию 1.0)",
    )

    matugen_parser = subparsers.add_parser(
        "matugen-sync",
        help="Извлечь Accent/Highlight из Matugen и применить Main RGB вместе с DPI-индикаторами",
    )
    matugen_parser.add_argument(
        "--palette",
        help=(
            "Путь к qt6ct/qt5ct .conf или KDE .colors; "
            "по умолчанию используется автоматическое обнаружение"
        ),
    )
    matugen_parser.add_argument(
        "--role",
        choices=("accent", "highlight"),
        default="accent",
        help="Роль цвета: accent (по умолчанию) или highlight",
    )
    matugen_parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Показать выбранный цвет без открытия HID и записи EEPROM",
    )
    matugen_parser.add_argument(
        "--confirm-write",
        action="store_true",
        help="Разрешить защищённые транзакции Main RGB и цветов настроенных DPI-индикаторов",
    )
    matugen_parser.add_argument(
        "--ack-timeout", type=float, default=1.0,
        help="Таймаут ACK в секундах (по умолчанию 1.0)",
    )
    matugen_parser.add_argument(
        "--readback-timeout", type=float, default=1.0,
        help="Таймаут EEPROM Read в секундах (по умолчанию 1.0)",
    )

    for command, help_text, kind in (
        ("dpi-apply", "Применить DPI JSON через защищённую EEPROM-транзакцию", "dpi"),
        (
            "dpi-effect-apply",
            "Применить режим, яркость и код скорости DPI Effect",
            "dpi-effect",
        ),
        ("sensor-apply", "Применить сенсорный JSON через защищённую EEPROM-транзакцию", "sensor"),
        ("logo-rgb-apply", "Применить Logo RGB JSON через защищённую EEPROM-транзакцию", "logo"),
        ("buttons-apply", "Применить KeyMatrix JSON через защищённую EEPROM-транзакцию", "buttons"),
    ):
        draft_parser = subparsers.add_parser(command, help=help_text)
        draft_parser.set_defaults(draft_kind=kind)
        draft_parser.add_argument("--draft", required=True, help="Путь к локальному JSON-черновику")
        draft_parser.add_argument("--confirm-write", action="store_true",
                                  help="Явно разрешить запись после live preflight")
        draft_parser.add_argument("--ack-timeout", type=float, default=1.0)
        draft_parser.add_argument("--readback-timeout", type=float, default=1.0)

    args = parser.parse_args()

    if args.command == "devices":
        return show_devices()

    if args.command == "probe":
        return probe_device()

    if args.command == "descriptor":
        return show_descriptor()

    if args.command == "check-psd":
        if not args.confirm_read_only:
            print(
                "Для запроса к устройству явно добавь --confirm-read-only. "
                "Будет отправлена только команда CheckPsd (0x01), без записи EEPROM."
            )
            return 2
        if not isfinite(args.timeout) or args.timeout <= 0:
            print("Таймаут должен быть конечным положительным числом.")
            return 2
        return check_device_identity(response_timeout=args.timeout)

    if args.command == "config-inspect":
        return inspect_driver_config(args.ini_path)

    if args.command == "profile-inspect":
        return inspect_device_profile(args.profile_path)

    if args.command == "local-profile-inspect":
        return inspect_local_profile(args.profile_path)

    if args.command == "main-rgb-preview":
        return preview_main_rgb_write(
            args.capture,
            mode_name=args.mode,
            color=args.color,
            brightness_index=args.brightness,
            speed_index=args.speed,
        )

    if args.command == "main-rgb-set-color":
        if not args.confirm_write:
            print(
                "Для изменения EEPROM явно добавь --confirm-write. "
                "Без этого флага HID не открывается и команды устройству не отправляются."
            )
            return 2
        return set_main_rgb_color(
            args.color,
            ack_timeout=args.ack_timeout,
            readback_timeout=args.readback_timeout,
        )

    if args.command == "matugen-sync":
        if (
            not isfinite(args.ack_timeout) or args.ack_timeout <= 0
            or not isfinite(args.readback_timeout) or args.readback_timeout <= 0
        ):
            print("Таймауты ACK и read-back должны быть конечными положительными числами.")
            return 2
        return sync_matugen_palette(
            args.palette,
            role=args.role,
            dry_run=args.dry_run,
            confirm_write=args.confirm_write,
            ack_timeout=args.ack_timeout,
            readback_timeout=args.readback_timeout,
        )

    if args.command == "main-rgb-apply":
        if not args.confirm_write:
            print(
                "Для изменения EEPROM явно добавь --confirm-write. "
                "Без этого флага HID не открывается и команды устройству не отправляются."
            )
            return 2
        if (
            not isfinite(args.ack_timeout) or args.ack_timeout <= 0
            or not isfinite(args.readback_timeout) or args.readback_timeout <= 0
        ):
            print("Таймауты ACK и read-back должны быть конечными положительными числами.")
            return 2
        return apply_main_rgb_write(
            args.capture,
            mode_name=args.mode,
            color=args.color,
            brightness_index=args.brightness,
            speed_index=args.speed,
            ack_timeout=args.ack_timeout,
            readback_timeout=args.readback_timeout,
        )

    if args.command in {
        "dpi-apply",
        "dpi-effect-apply",
        "sensor-apply",
        "logo-rgb-apply",
        "buttons-apply",
    }:
        if not args.confirm_write:
            print(
                "Для изменения EEPROM явно добавь --confirm-write. "
                "Без этого флага HID не открывается и команды устройству не отправляются."
            )
            return 2
        if (
            not isfinite(args.ack_timeout) or args.ack_timeout <= 0
            or not isfinite(args.readback_timeout) or args.readback_timeout <= 0
        ):
            print("Таймауты ACK и read-back должны быть конечными положительными числами.")
            return 2
        return apply_confirmed_draft(
            args.draft,
            kind=args.draft_kind,
            ack_timeout=args.ack_timeout,
            readback_timeout=args.readback_timeout,
        )

    if args.command == "read-plan":
        return show_eeprom_read_plan()

    if args.command == "eeprom-read":
        if not args.confirm_read_only:
            print(
                "Для реального чтения явно добавь --confirm-read-only. "
                "Команда отправляет только EEPROM Read (0x08), но обращается к устройству."
            )
            return 2
        if not isfinite(args.timeout) or args.timeout <= 0:
            print("Таймаут должен быть конечным положительным числом.")
            return 2
        return read_eeprom_device(args.output, response_timeout=args.timeout)

    return 1


if __name__ == "__main__":
    raise SystemExit(main())
