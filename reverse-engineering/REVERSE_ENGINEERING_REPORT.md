# ARDOR GAMING Phantom PRO Wireless
# Полный статический отчёт по Windows-пакету и протоколу

Дата анализа: 2026-12-27  
Архитектура исследованных PE: 32-bit x86  
Основной бинарник: `extracted/app/OemDrv.exe`

## 1. Краткий вывод

В предоставленном пакете **нет kernel-mode `.sys`-драйвера**. Основной файл
`OemDrv.exe` — обычное Windows GUI-приложение, которое напрямую работает с
HID-устройством через `HID.DLL`, `SETUPAPI.dll`, `CreateFile*`, `ReadFile` и
`HidD_SetFeature`. Поэтому корректный Linux-порт — это userspace HID-инструмент,
а не модуль ядра.

Статически восстановлены:

- выбор HID-интерфейса и discovery через SetupAPI;
- внешний Feature/Input report длиной 17 байт;
- checksum;
- `CheckPsd` (`0x01`);
- чтение EEPROM (`0x08`);
- запись EEPROM (`0x07`);
- очередь ответов и поток чтения Input Reports;
- apply-path профиля;
- Main RGB, Logo RGB, DPI, DPI Effect, KeyMatrix и ряд дополнительных
  параметров;
- конфигурация GUI, языковые ресурсы, макросный редактор и host-side настройки.

Не восстановлены с достаточной уверенностью:

- точные имена/семантика Logo RGB modes;
- подтверждённый storage protocol для macro payloads;
- назначение части областей EEPROM после `0xB4`;
- firmware-update protocol;
- протокол отдельного HID Report ID `0x06`.

Нельзя считать автоматически найденные функции доказательством семантики:
анализ выполнен по stripped PE без исходников и PDB. Все выводы ниже разделены
на подтверждённые, вероятные и неизвестные.

## 2. Исследованные файлы и контрольные суммы

| Файл | Роль | Формат | Размер | SHA-256 |
|---|---|---|---:|---|
| `extracted/app/OemDrv.exe` | основной GUI/HID-клиент | PE32 GUI x86, 5 секций | 2,201,600 | `15745794662a93e9a5253c00852165ee7ebf298177d7ef3b149dd5a034a8aa52` |
| `extracted/app/InitSetup.dll` | вспомогательная инициализация/очистка | PE32 DLL x86, 5 секций | 56,320 | `72f5cfe575253eaff31e27ce8f70b4caaa079d2c42a4130515eecf7f0967115d` |
| `extracted/app/uninstall.dll` | вспомогательный uninstall-модуль | PE32 DLL x86, 5 секций | 32,768 | `24bc35433c8b92bb3c8f50f2a83781b0b046b37d627fd7c91b817fb8cd2ba655` |
| `inspect/Phantom PRO Wireless Setup v1.0 20220830.exe` | Inno Setup bootstrapper | PE32 GUI x86, 9 секций | 2,704,782 | `49bcce3db054ccb1a276701c78621f9f4552a93f0baaac0c046dac6d42201ade` |

Размер установочного файла подтверждён командой `stat -c %s`. Архив
`phantom-pro-bk.zip` содержит ровно один файл — этот Inno Setup executable,
размер распакованного файла 2,704,782 байта.

### 2.1. PE-параметры основного модуля

`OemDrv.exe`:

- ImageBase: `0x00400000`;
- EntryPoint RVA: `0x0014DEDB` (VA `0x0054DEDB`);
- Subsystem: Windows GUI;
- linker: MSVC 9.x;
- `DYNAMIC_BASE`, `NX_COMPAT`, `TERMINAL_SERVICE_AWARE`;
- секции:
  - `.text`: VA `0x00401000`, file size `0x17BA00`;
  - `.rdata`: VA `0x0057D000`, file size `0x57600`;
  - `.data`: VA `0x005D5000`, file size `0x8200`;
  - `.rsrc`: VA `0x0060B000`, file size `0x14800`;
  - `.reloc`: VA `0x00620000`, file size `0x29A00`.

Изображение собрано как GUI application, не как Windows service и не как
kernel driver.

### 2.2. Остальные PE

`InitSetup.dll` экспортирует `SetupInit`. В его imports нет HID/SetupAPI:
используются в основном `KERNEL32.dll` и `SHLWAPI.dll`, включая операции с
файлами и каталогами.

`uninstall.dll` не импортирует HID. Это небольшой DLL с CRT (`MSVCR90.dll`) и
базовыми Win32-функциями.

Установщик содержит сигнатуры Inno Setup 5.3.3 (`SetupLdr`, `SetupEnt`,
`TSetupHeader`). Его код не является протоколом мыши; его нужно рассматривать
как контейнер, который извлекает `OemDrv.exe`, DLL, XML, INI и skin-файлы.

## 3. Артефакты полной дизассемблизации

Каталог `reports/` содержит:

| Артефакт | Содержание |
|---|---|
| `OemDrv.full.asm` | полный `pdf`-листинг всех 7,848 функций основного модуля |
| `OemDrv.functions.json` | JSON-индекс функций radare2/rizin |
| `OemDrv.strings.txt` | ASCII-строки основного модуля |
| `InitSetup.dll.full.asm` | полный листинг 224 функций |
| `uninstall.dll.full.asm` | полный листинг 25 функций |
| `Phantom_PRO_Wireless_Setup_v1.0_20220830.exe.full.asm` | полный листинг 634 функций установщика |
| `*.functions.json` | индексы функций для каждого PE |
| `*.full.err` | предупреждения анализатора |

Для `OemDrv.exe` radare2 восстановил 7,848 функций с суммарным размером
функциональных диапазонов около 3,020,914 байт. Это число включает
автоматически обнаруженные/перекрывающиеся функции и не равно размеру `.text`;
оно не означает наличие 7,848 независимых логических модулей.

Команда, которой получен индекс:

```bash
r2 -q -c 'aaa;aflj' extracted/app/OemDrv.exe > reports/OemDrv.functions.json
```

Команда, которой получен полный листинг:

```bash
r2 -q -e scr.color=false -i reports/OemDrv.pdf.commands \
  extracted/app/OemDrv.exe > reports/OemDrv.full.asm
```

Анализатор сообщил предупреждения вида `Function already defined`. Это
ожидаемо для автоматического анализа C++/MFC-кода и не отменяет полезность
листинга; для критичных protocol paths адреса проверялись повторно по call
sites и константам.

## 4. Импорты и архитектура приложения

### 4.1. `OemDrv.exe`

Всего найдено 629 импортов из 19 библиотек:

| DLL | Количество |
|---|---:|
| `KERNEL32.dll` | 166 |
| `USER32.dll` | 220 |
| `GDI32.dll` | 101 |
| `gdiplus.dll` | 41 |
| `ole32.dll` | 31 |
| `HID.DLL` | 9 |
| `SETUPAPI.dll` | 4 |
| `ADVAPI32.dll` | 11 |
| `OLEAUT32.dll` | 12 |
| остальные GUI/COM/printing DLL | 34 |

Ключевые HID/SetupAPI imports:

- `HidD_GetHidGuid`;
- `SetupDiGetClassDevsW`;
- `SetupDiEnumDeviceInterfaces`;
- `SetupDiGetDeviceInterfaceDetailW`;
- `SetupDiDestroyDeviceInfoList`;
- `HidD_GetAttributes`;
- `HidD_GetProductString`;
- `HidD_GetPreparsedData`;
- `HidP_GetCaps`;
- `HidP_GetSpecificValueCaps`;
- `HidP_GetSpecificButtonCaps`;
- `HidD_SetFeature`;
- `CreateFileW`;
- `ReadFile`;
- `WriteFile`;
- `CloseHandle`;
- `CreateThread`;
- `CreateEventW`;
- `CreateSemaphoreW`;
- `WaitForMultipleObjects`;
- `RegisterDeviceNotificationW`;
- `UnregisterDeviceNotification`.

Отдельного `DeviceIoControl`-пути для мыши не обнаружено. Это сильное
подтверждение, что управление идёт через HID userspace API.

### 4.2. Основные подсистемы

В коде видны следующие MFC/C++ классы:

- `COemDrvApp`;
- `COemDrvDlg`;
- `CUSBDriver`;
- `CMouseManager`;
- `CAdvDlg`;
- `CNewAdvDlg`;
- `CLedDlg`;
- `CKeyDlg`;
- `CKeyMarkDlg`;
- `CMacroDlg`;
- `CPickMacroDlg`;
- `CFirekeyDlg`;
- `CDebounceDlg`;
- `CPowerDlg`;
- `CMoveDlg`;
- `CColorDlg`;
- `CColorBtnDlg`;
- `CMsgDlg`;
- `CProgressDlg`;
- `COutlookOptionsDlg`.

Основные адреса GUI-методов:

| Класс | Важные методы |
|---|---|
| `COemDrvDlg` | `0x00439160`, `0x00439370`, `0x0043C810`, `0x0043CB30` |
| `CAdvDlg` | `0x00407C90`, `0x00438320` |
| `CNewAdvDlg` | `0x004374F0` |
| `CLedDlg` | `0x00418D00` |
| `CKeyDlg` | `0x00412AC0` |
| `CMacroDlg` | `0x0041BA30`, `0x004207A0` |
| `CPickMacroDlg` | `0x0043E7E0` |
| `CFirekeyDlg` | `0x0040D5F0` |
| `CDebounceDlg` | `0x0040A8E0` |
| `CPowerDlg` | `0x00445330` |
| `CMoveDlg` | `0x00428340` |
| `CMouseManager` | `0x0046B378`, `0x0046B69E` |

Большая часть кода — MFC/GDI/GDI+, layout, skin, меню, clipboard, macro UI и
локализация. Для Linux-порта этот код не нужно переносить побайтно: переносить
нужно protocol core, модели настроек и нужный UI.

## 5. Конфигурация устройства

Файл `extracted/app/Cfg.ini` является конфигурацией Windows-приложения, а не
дампом EEPROM.

Существенные значения:

```ini
VID=0x25A7
PID=0xFA7B
PID2=0xFA7C
Title=Phantom PRO Wireless
Appdir=JM03
Sensor=0x3395
Sensor3395Max=26000
EnhancePrecision=0
Debounce=8
LEDParam=3,10,8,255,0,255

[DEV_1]
CID=0x2C
MID=0x04
ShowLOD=1
Sensor=0x3395
DPIH=25
DM=6
DPI=400,800,1600,2400,3200,6400
DEFLEVEL=1
KM=12
DR=0x1000
```

`CID=0x2C`, `MID=0x04` — фильтр профиля устройства. Они не заменяют USB
VID/PID.

`DPIH=25` — параметр высоты/зазора GUI, а не высота сенсора и не EEPROM.
`Sensor3395Max=26000` — предел/шкала UI, а не доказанный аппаратный регистр.
`EnhancePrecision` меняет Windows pointer acceleration через
`SystemParametersInfo`, а не мышь.

В конфигурации есть `Retry`-подобная логика оригинального writer-а; если ключ
не задан, оригинал использует default `3`. Linux-порт намеренно не обязан
повторять рискованную семантику оригинала.

## 6. HID-транспорт

### 6.1. Интерфейс

В текущем подключении устройство имеет:

- IF00 — обычный mouse input;
- IF01 — vendor control interface;
- Linux control endpoint: `/dev/hidraw4` в захваченном окружении.

Порт должен открывать только IF01. Нельзя отправлять управляющие Feature
Reports через IF00.

### 6.2. Report IDs и длины

| Направление | Report ID | Длина | Назначение |
|---|---:|---:|---|
| Feature | `0x08` | 17 | внешний transport report |
| Input | `0x09` | 17 | ответы команд и async notifications |
| Feature | `0x06` | 8 | назначение не доказано |
| Input | `0x02` | 8 | обычный HID mouse input |

### 6.3. Checksum

Для полного 17-байтового отчёта:

```text
report[16] = (0x55 - sum(report[0:16])) & 0xff
```

Checksum включает внешний Report ID.

Для EEPROM-пар:

```text
complement = (0x55 - value) & 0xff
```

Для RGB и DPI records checksum также является `0x55 - sum(payload)` по
конкретному record, если это указано в соответствующей таблице.

## 7. Команды внутреннего протокола

| Internal command | Назначение | Уверенность |
|---:|---|---|
| `0x01` | `CheckPsd`, получить CID/MID | подтверждено |
| `0x07` | `WriteEEPROM` | подтверждено |
| `0x08` | `ReadEEPROM` | подтверждено |
| `0x09` | отдельная внутренняя ветвь apply/send command | не использовать |

Внешний Feature Report ID для всех этих команд — `0x08`. Не следует путать
внешний Report ID с internal command ID.

### 7.1. `CheckPsd` (`0x01`)

Функция `0x0044E420` строит внутреннее тело длиной 15 байт:

```text
01 00 00 00 08 N0 N1 N2 N3 00 00 00 00 00 00
```

`N0..N3` — четыре значения в диапазоне `1..100`, полученные через внутреннюю
случайную последовательность. Внешний report:

```text
08 01 00 00 00 08 N0 N1 N2 N3 00 00 00 00 00 00 checksum
```

Ответ:

```text
09 01 status ... CID MID ... checksum
```

Драйвер принимает `status == 0`, читает CID/MID из полных offsets 10 и 11.
Точный выбор nonce не используется как идентификатор устройства.

**Запрещено использовать исторический ошибочный пакет**
`08 09 00 ... 44`. Internal `0x09` не является `CheckPsd`.

### 7.2. Чтение EEPROM (`0x08`)

Внутреннее тело 15 байт:

| Offset | Значение |
|---:|---|
| 0 | `0x08` |
| 1 | `0x00` |
| 2 | address high |
| 3 | address low |
| 4 | length |
| 5..14 | zero |

Внешний запрос:

```text
08 08 00 address_hi address_lo length 00 00 00 00 00 00 00 00 00 00 checksum
```

Ответ:

| Полный input offset | Значение |
|---:|---|
| 0 | `0x09` |
| 1 | `0x08` |
| 2 | status |
| 3 | address high echo |
| 4 | address low echo |
| 5 | length echo |
| 6.. | EEPROM data |
| 16 | report checksum |

Оригинал читает EEPROM блоками по 10 байт. Встречаются также чтения длиной 2
и Main RGB длиной 8. Без новых доказательств нельзя запрашивать произвольные
длины/адреса.

### 7.3. Запись EEPROM (`0x07`)

Внутреннее тело:

| Offset | Значение |
|---:|---|
| 0 | `0x07` |
| 1 | `0x00` |
| 2 | address high |
| 3 | address low |
| 4 | length |
| 5..14 | data, unused tail zeroed |

Внешний report:

```text
08 07 00 address_hi address_lo length data... 00... checksum
```

Максимум data в одном report — 10 байт.

Оригинальный writer:

1. разбивает область на chunks;
2. вызывает `HidD_SetFeature`;
3. ждёт Input ACK с command `0x07`;
4. проверяет status;
5. повторяет Feature send и/или chunk в зависимости от ошибки и `Retry`.

Внутренние transport-функции:

| Адрес | Роль |
|---:|---|
| `0x0044ED00` | разбиение и отправка WriteEEPROM chunks |
| `0x0044F930` | сборка внешнего report и `HidD_SetFeature` |
| `0x0044DE10` | ожидание/выбор ответа из очереди |
| `0x0044FC30` | вспомогательная обработка очереди/состояния |

Оригинальный код допускает неоднозначную семантику результата и повторов:
после частичного failure batch может продолжиться. Linux-порт не должен слепо
копировать эту логику.

## 8. Input queue и асинхронные события

Transport запускает фоновый поток, который читает 17-байтовые Input Reports.
Ответы команд кладутся в очередь; waiter выбирает ответ по internal command ID.

Парсер async report распознаёт `payload[0] == 0x0A` после исключения внешнего
Report ID. Известные поля полного отчёта:

| Полный offset | Значение |
|---:|---|
| 0 | `0x09` |
| 1 | `0x0A` |
| 6 | event bit mask |
| 7 | DPI index |
| 8 | polling code, младшая тетрада |
| 10 | reset/event value |

В Windows обработчик `OnDeviceBehavior` (`0x0043CC10`) получает message
`0x07EB`:

| Event bit | LPARAM | WPARAM |
|---:|---:|---|
| `0x01` | 1 | DPI index |
| `0x02` | 2 | polling code `& 0x0f` |
| `0x04` | 3 | reset/event value |
| `0x80` | 4 | Main RGB changed |
| `0x40` | 5 | Logo RGB changed |
| `0x20` | 6 | DPI Effect changed |

Неизвестные биты нужно сохранять как raw flags.

## 9. EEPROM-карта

Ниже приведена карта только для обнаруженных путей. Пустое место не означает,
что EEPROM физически пуст.

| Адрес | Размер | Область | Статус |
|---:|---:|---|---|
| `0x00` | 2 | polling rate + complement | подтверждено |
| `0x02` | 1/2 | DPI stage count и связанный byte | подтверждено по apply path |
| `0x04` | 2 | selected DPI index + complement | подтверждено |
| `0x0C..0x2B` | 32 | 8 DPI stage records по 4 байта | подтверждено |
| `0x2C..0x4B` | 32 | 8 DPI color records по 4 байта | подтверждено |
| `0x4C..0x51` | 6 | DPI Effect: mode/light/speed pairs | поля восстановлены статически |
| `0x54..0x5D` | 10 | Logo RGB profile | структура подтверждена |
| `0x60..0x9F` | 64 | 16 KeyMatrix DWORD records | структура подтверждена |
| `0xA0..0xA7` | 8 | Main RGB | подтверждено |
| `0xA9..0xB4` | 2-byte settings | advanced settings | подтверждено по apply path |
| `0xB5+` | unknown | остальная EEPROM | не трогать |

Наблюдавшийся live capture:

```text
polling_rate: 0154
dpi_stage_count: 064F
dpi_selection: 0154
lod: 0154
dpi_settings:
  07070047 0F0F0037 1F1F0017 2F2F00F7
  3F3F00D7 7F7F0057 EFEF0077 7B7B441B
dpi_colors:
  FF000056 0000FF56 00FF0056 FFFF0057
  00FFFF57 FF00FF57 00FFFF57 FFFFFF58
logo_rgb:
  FF00FF57005580D50352
main_rgb:
  00FFB3B103FCF300
```

В этом capture все проверенные complements/checksums совпадают.

## 10. Apply-флаги оригинального драйвера

Главный apply-path — `fcn.0040FA10`, размер примерно 0xCCC байт. Он проверяет
два набора flags и вызывает transport writer.

### 10.1. Маска операций и LED-подмаска

Apply-функция `0x0040FA10` получает одну dword-маску операций и отдельный
байт `inx`. Бит `0x01` маски — KeyMatrix, бит `0x02` открывает LED-секцию.
Внутри LED-секции подмаска `inx` выбирает блоки. Блоки дополнительно
гейтятся флагами устройства: Main — `[dev+0x61C]`, Logo — `[dev+0x620]`,
DPI Effect — `[dev+0x618]`, DPI stages/colors — `[dev+0x600]`.

| Flag | Область | Адрес | Размер |
|---:|---|---:|---:|
| `inx=0x01` (mask `0x02`) | Logo RGB | `0x54` | 2 для OFF overlay (`0x58`) или 10 active |
| `inx=0x02` (mask `0x02`) | Main RGB | `0xA0` | 7 |
| `inx=0x04` (mask `0x02`) | DPI Effect | `0x4C` | 2 или 6 |

### 10.2. Остальные биты маски

| Flag | Область | Адрес | Размер/условие |
|---:|---|---:|---|
| `0x00004` | DPI stages | `0x0C` | helper `0x0044F2F0` |
| `0x00010` | selected DPI | `0x04` | 2 |
| `0x00020` | polling rate | `0x00` | helper `0x0044F6C0` |
| `0x00040` | DPI colors | `0x2C` | helper `0x0044F1D0` |
| `0x00080` | DPI count | `0x02` | 2 |
| `0x00200` | LOD | `0x0A` | 2 |
| `0x00400` | Angle Snapping/FixLine | `0xAF` | 2 |
| `0x00800` | Ripple | `0xB1` | 2 |
| `0x01000` | Debounce | `0xA9` | 2 |
| `0x02000` | Motion Sync | `0xAB` | 2 |
| `0x04000` | Sleep timeout | `0xAD` | 2 |
| `0x10000` | Light off on move | `0xB3` | 2 |

Для fixed two-byte settings writer формирует:

```text
value, (0x55 - value) & 0xff
```

Sleep UI value преобразуется в units по 10 секунд.

Ветка с `0x00100` связана с внутренним `SendCMD`/`0x09`; она намеренно
исключается из безопасного Linux API.

## 11. Main RGB

### 11.1. Формат

EEPROM block `0xA0..0xA7`:

| Offset | Значение |
|---:|---|
| `+0` | mode |
| `+1` | R |
| `+2` | G |
| `+3` | B |
| `+4` | brightness code |
| `+5` | speed code |
| `+6` | checksum `(0x55 - sum(+0..+5)) & 0xff` |
| `+7` | reserved/unknown |

Распознанные mode codes:

| EEPROM | UI | English | Русский |
|---:|---:|---|---|
| `0x02` | 1 | Steady | Стабильная |
| `0x01` | 2 | Breathing | Дыхание |
| `0x00` | 3 | Streaming | Поток |
| `0x03` | 4 | Neon | Неон |
| `0x05` | 5 | Single color flow | Бег |
| `0x07` | 6 | Colorful breathing | Цветное дыхание |
| `0x04` | 0 | OFF | Выкл. |

Таблицы:

```text
brightness mode 0x00: 0A 09 08 07 06 05 04 03 02 01
brightness common:    FF E6 D2 BE AA 96 82 6E 46 28
speed mode 0x00:      48 5C 70 84 98 AC C0 D4 E8 FC
speed common:         2D 32 4B 64 7D 96 AF C8 E1 FF
```

### 11.2. Writer

Для обычных modes writer формирует 7 bytes от `0xA0`, не затирая `+7`.
Для OFF сначала читает существующий блок, меняет только mode и пересчитывает
checksum. Это read-modify-write, а не запись локального неполного черновика.

Ключевые функции:

- `0x0040EB80` — EEPROM-to-UI Main RGB decode;
- `0x0040FA10` — профильный apply-path;
- `0x0044ED00` — общий WriteEEPROM;
- `0x0044F930` — HID Feature send.

## 12. Logo RGB

Блок `0x54..0x5D`, 10 bytes:

| Offset | Значение |
|---:|---|
| `+0..+2` | RGB |
| `+3` | `0x55 - R - G - B` |
| `+4` | mode |
| `+5` | complement mode |
| `+6` | light (brightness) code |
| `+7` | complement light |
| `+8` | speed code (raw, 1..5) |
| `+9` | complement speed |

Семантика `+6`/`+8` подтверждена парой encoder `0x0041016B` /
decoder `0x0040EDF0` (лог decoder: `mode=%x, speed=%x, light=%x`, где
speed — байт `+8`, light — байт `+6`):

- encoder пишет в `+6` значение общей таблицы яркости `0x5DB590`
  (`FF E6 D2 BE AA 96 82 6E 46 28`) по UI-индексу яркости 1..10
  (поле профиля `+0x7F8`), а в `+8` — сырое поле профиля `+0x7F4`;
- decoder для modes 1..3 ищет байт `+6` в той же таблице и сохраняет
  index+1; неизвестный байт логируется как `Unkown Bri` и даёт 1.
  Для modes 4..5 lookup пропускается, и сохраняется сырой байт + 1
  (асимметрия оригинала); encoder при этом всё равно пишет табличное
  значение;
- decoder проверяет байт `+8` на диапазон 1..5 (`Unkown Speed` вне его)
  для всех активных режимов, без прибавления единицы.

Драйвер принимает активные mode codes `1..5`; OFF использует mode `0`.
Для OFF write-path делает overlay `00 55` по `0x58..0x59`. Для активного
режима пишет полный 10-byte profile.

Названия Logo RGB modes не восстановлены и по-прежнему не выдумываются.
Ранняя гипотеза «`+6` — speed, `+8` — auxiliary» опровергнута и не должна
использоваться в порте.

## 13. DPI

### 13.1. Stage records

`0x0C..0x2B` содержит 8 записей по 4 bytes:

```text
X_low_or_value, X_high_or_value, auxiliary, checksum
```

Для observed device запись выглядит как:

```text
value, value, 0x00, (0x55 - value - value) & 0xff
```

Для live capture:

```text
07070047 0F0F0037 1F1F0017 2F2F00F7
3F3F00D7 7F7F0057 EFEF0077 7B7B441B
```

Первые шесть активных stages соответствуют 400, 800, 1600, 2400, 3200,
6400 DPI. Неактивные записи должны сохраняться byte-for-byte, даже если
локальный UI показывает меньше stages.

Helper: `0x0044F2F0`.

### 13.2. DPI colors

`0x2C..0x4B` содержит 8 RGB records по 4 bytes:

```text
R, G, B, checksum = (0x55 - R - G - B) & 0xff
```

Helper: `0x0044F1D0`.

### 13.3. Count/selected/LOD

- count: `0x02`;
- selected index: `0x04..0x05`;
- LOD: `0x0A..0x0B`, значения UI checkbox преобразуются в raw state `1`/`2`.

Значения selected index являются нулевыми индексами.

## 14. DPI Effect

`0x4C..0x51` — три пары value/complement. Apply-path:

- если первое значение `0`, пишет только `00 55` по `0x4C..0x4D`;
- иначе пишет все 6 bytes;
- async refresh читает 6 bytes с `0x4C`.

**Семантика всех трёх значений восстановлена статически.** Важно различать
порядок EEPROM и смещения в объекте профиля:

| EEPROM | Поле объекта | Назначение | Преобразование |
|---:|---:|---|---|
| `0x4C` | `+0x780` | Режим эффекта | `0` = OFF, `1` = Steady, `2` = Breathing |
| `0x4E` | `+0x788` | Яркость (`ptDpiLight`) | UI-индекс 1..10 кодируется таблицей `0x5DB560` |
| `0x50` | `+0x784` | Скорость (`ptDpiSpeed`) | Сырой байт без таблицы/масштабирования в найденном пути |

Таблица яркости по адресу `0x005DB560` содержит 10 кодов:
`10 1E 3C 5A 80 96 B4 D2 E6 FF`. Decoder `0x0040EB40` копирует байт
`0x4C` в поле режима, байт `0x50` — в поле скорости, а байт `0x4E`
преобразует обратным поиском в 1-based индекс яркости. При неизвестном коде
таблица не даёт точного уровня; в Linux GUI такой байт отображается как
неизвестный и сохраняется без нормализации.

Writer `0x0040FA10` делает обратное преобразование: индекс яркости из
`[profile+0x788]` адресует таблицу через `0x005DB55F + index` (индекс OEM
1-based), raw speed берётся из `[profile+0x784]`. Complement для каждого
байта равен `(0x55 - value) & 0xFF`. При OFF пишется только первая пара;
два остальных значения остаются в EEPROM неизменными.

Назначение режима подтверждено и самим `CAdvDlg` combo: конструктор
`0x00404CB0` добавляет в контроль `[this+0x1E078]` ровно три пункта:
`tc_led_mode1` (global `0x609C90`, item data `1`), `tc_led_mode2`
(global `0x609C94`, item data `2`) и `tc_led_mode7` (global `0x609CA8`,
item data `0`). В русской локализации это соответственно «Стабильная»,
«Дыхание» и «Выкл.». `tc_led_mode3..6` в этот комбобокс не добавляются.

Контролы `ptDpiEft`, `ptDpiLight`, `ptDpiSpeed` привязаны к этому же
`CAdvDlg`: refresh `0x00408190` передаёт `+0x780` в selector режима,
`+0x788` — в контрол яркости `[this+0x1E0FC]`, `+0x784` — в контрол
скорости `[this+0x1F6A0]`. Следовательно, имена «режим», «яркость» и
«скорость» подтверждены статической связью resource/control → profile field
→ EEPROM encoder, а не только именами ресурсов.

**Ограничение:** raw speed byte остаётся диапазоном `0x00..0xFF` на уровне
известного writer-path. Полезный диапазон, единицы и фактическую реакцию
прошивки на разные speed-коды нужно подтвердить differential live capture.
Не следует принимать аргументы `10` и `5` в вызовах создания контролов за
минимум/максимум регуляторов: вызовы `0x00406A2E` (яркость) и `0x00406B5B`
(скорость) передают их в `arg_254h` функции `0x00448230`, где этот аргумент
используется как имя skin-файла в формате `"%sskins\\%s"` (`0x00448263`),
а не как предел значения. Поэтому рабочий диапазон скорости по одному этому
аргументу определить нельзя.

Строка профиля `0x4C~0x53` шире фактически подтверждённого writer-path.
Байты `0x52..0x53` нельзя считать частью DPI Effect без новых доказательств.

## 15. Advanced settings

Подтверждённые writer targets:

| Адрес | UI label | Формат |
|---:|---|---|
| `0xA9` | Debounce | value/complement |
| `0xAB` | Motion Sync | value/complement |
| `0xAD` | Dormancy/Sleep time | value/complement |
| `0xAF` | Angle snapping/FixLine | value/complement |
| `0xB1` | Ripple control | value/complement |
| `0xB3` | Light off on move | value/complement |

`Motion Sync` подтверждён на уровне Windows UI-to-EEPROM call trace:

1. `ShowMotionSync` управляет видимостью control;
2. control получает ID `0xAB`;
3. изменение устанавливает apply flag `0x2000`;
4. apply-path пишет `[ebx+0x77C]` и complement по `0xAB`.

Это не доказывает прямое соответствие PAW3395 register.

## 16. KeyMatrix и кнопки

`0x60..0x9F` — 16 DWORD records по 4 bytes. Для каждого record:

```text
byte[3] = (0x55 - byte[0] - byte[1] - byte[2]) & 0xff
```

В `Cfg.ini` присутствуют логические action codes:

```ini
K1_1=0x01,0x11,0x00,0x01
K2_1=0x01,0x13,0x00,0x02
K3_1=0x01,0x12,0x00,0x03
...
```

Это не является доказательством, что номер EEPROM slot равен физической
позиции кнопки. Нужно сохранять неизвестные DWORDs.

Подтверждены только ограниченные действия: left/right/middle/forward/back,
disable, fire, DPI +/-/cycle, polling switch, profile switch. Parameterized
keyboard combinations, macros и часть media actions требуют отдельного
восстановления.

Конвертер запись профиля → слот EEPROM статически подтверждён. Записи
профиля (16 штук, stride 24 в каждой из 3 профильных копий) хранят в поле
`+4` номер matrix-слота + 1. При декодировании (`0x0040E1B0`) и при выборе
действия (`0x00412D70`) это поле перезаписывается из таблицы дефолтов
`0x6032E0` (3×16 записей; источник — загрузчик `0x00448830` из `Cfg.ini`
`K<n>_<profile>`). Для DEV_1 значения четвёртого поля: K1→1, K2→2, K3→3,
K4→5, K5→4, K6→6, K7→7, K8→8, K9→9, K10→10, т.е. запись K4 пишется в
EEPROM-слот 4 (0-based), а K5 — в слот 3; отсутствующие K11–K16 дают
нулевую запись (disable). Это конвейер запись↔слот, а не доказательство
соответствия записей физическим позициям корпуса: все 16 кнопок `CKeyDlg`
создаются скином в одном прямоугольнике `ptKey`, а подписи — только
номера. Глобальная маска `[0x60277C]` (`KeyMask` из конфига) скрывает/
серым красит отключённые слоты в UI и при декодировании.

Extended-данные (не DWORD matrix): action type 5 (combo key, билдер
`0x0040F1B0`) пишется по адресу `0x100 + slot*0x20`, action type 6
(macro, билдер `0x0040F6E0` = StMacro_To_HdMacro) — по адресу
`0x300 + slot*0x180` (имя макроса 30 байт + данные 0x161). Чтение в
`0x0040E1B0` зеркально: combo `0x100..0x2FF`, macro-имена/данные
`0x301 + slot*0x180` каждые `0x180` до `0x1B01`. Статически трассировка
полная, но записи macro/combo в Linux-порт не разрешены без отдельной
live-верификации (см. раздел 20).

Смена активного профиля — отдельная внутренняя команда `0x10`
(`0x0044EC20`, SetCurProfile): тело 15 байт, байт 5 = индекс профиля.
Она не входит в безопасный allowlist порта.

## 17. Макросы

В `OemDrv.exe` присутствуют `CMacroDlg` и `CPickMacroDlg`, UI-строки:

- start/stop recording;
- key down/key up/delay;
- import/export macro;
- automatic recording;
- loop;
- macro key;
- batch import/export.

`Cfg.ini` содержит `MacroDir`, `MacroHasMsKey`, `MinDelay` и layout
параметры. Это доказывает наличие host-side macro editor.

Статическая трассировка storage теперь выполнена (см. раздел 16):
имена и данные лежат в слотах `0x300 + slot*0x180`. Однако безопасный
полный протокол (chunking билдера `0x0040F6E0`, ACK/read-back, лимиты)
live-данными не подтверждён. Нельзя портировать macro writes как
«обычные» записи без этой проверки. Нужны:

1. call-site trace от `CMacroDlg` до `WriteEEPROM`;
2. точные адреса/длины/формат chunk;
3. подтверждение ACK/read-back;
4. live capture на отдельном тестовом устройстве.

До этого Linux-порт должен поддерживать макросы как локальные drafts/export,
но не писать их в мышь.

## 18. Host-side Windows settings

`EnhancePrecision`:

- checkbox из `[OPT]`;
- использует `SystemParametersInfoA/W`;
- меняет Windows pointer acceleration;
- не является EEPROM и не является PAW3395 register.

`DPIH`:

- используется layout-функцией `0x00402BF0`;
- row height около 29 px;
- vertical step `29 + DPIH`;
- не является сенсорной высотой/LOD.

`LEDParam=3,10,8,255,0,255`:

- заводские UI defaults;
- mode index 3, speed selection 10, brightness selection 8, RGB `FF 00 FF`;
- не является live EEPROM capture.

## 19. Что уже можно безопасно реализовать на Arch Linux

Рекомендуемая архитектура:

```text
Qt/CLI
  -> typed draft models
  -> validated RMW write plan
  -> shared device lock
  -> IF01 hidraw transport
  -> CheckPsd/read preflight
  -> one-shot 0x07 chunks
  -> ACK validation
  -> independent read-back
```

Разрешённые уровни:

1. device discovery: VID/PID + HID interface 01;
2. read-only canonical EEPROM reader;
3. typed report builders/parsers;
4. offline draft import/export;
5. guarded write plans только для подтверждённых ranges;
6. explicit confirmation before every live write;
7. independent read-back;
8. preservation of unknown bytes.

Для текущего порта в `phantom-control-updated/phantom-control` уже существуют
или предусмотрены:

- hidraw transport;
- `CheckPsd` и canonical read;
- Main RGB;
- Matugen integration;
- guarded EEPROM transaction service;
- DPI/Logo RGB/Sensor/KeyMatrix plans;
- CLI `dpi-apply`, `logo-rgb-apply`, `buttons-apply`, `sensor-apply`;
- Qt workers и explicit confirmation;
- shared lock;
- tests.

Это implementation layer, а настоящий reference по Windows-бинарнику —
данный отчёт плюс `docs/protocol-reverse-engineering.md`.

## 20. Безопасный write allowlist

До появления новых доказательств разрешать только:

```text
0x00..0x01  polling rate
0x02..0x03  DPI count representation
0x04..0x05  selected DPI
0x0C..0x2B  DPI stages
0x2C..0x4B  DPI colors
0x4C..0x51  DPI Effect: mode + table-encoded light + raw speed, if explicitly enabled
0x54..0x5D  Logo RGB active full block
0x58..0x59  Logo OFF overlay
0x60..0x9F  KeyMatrix records
0xA0..0xA6  Main RGB data/checksum, preserving 0xA7
0xA9..0xB4  individually confirmed advanced pairs
```

Ограничения:

- один chunk не более 10 data bytes;
- chunk должен полностью лежать в confirmed region;
- не использовать `0x09`;
- не использовать произвольный raw Feature Report;
- не затирать unknown/reserved bytes;
- не повторять write автоматически после неопределённого ACK;
- при failure считать состояние неизвестным и перечитывать независимо.

## 21. Что не следует делать

1. Не считать `OemDrv.exe` kernel driver.
2. Не писать через IF00.
3. Не использовать `0x09` как Identify.
4. Не делать массовый EEPROM dump/write без known read plan.
5. Не заполнять unknown Logo auxiliary bytes нулями.
6. Не пересобирать неактивные DPI records из локального списка.
7. Не трактовать `DPIH`, `Sensor3395Max`, `EnhancePrecision` как hardware
   EEPROM registers.
8. Не переносить Windows retry behavior без отдельного safety review.
9. Не писать macros/firmware/update blocks без call-site и live evidence.
10. Не придумывать названия Logo RGB modes; для DPI Effect использовать только три подтверждённых режима 0/1/2.

## 22. Приоритет дальнейшего reverse engineering

### Приоритет A — безопасно завершить уже подтверждённые функции

- сравнить write plans с несколькими live captures;
- проверить полную canonical read map;
- добавить fault-injection tests для stale ACK, partial write и read-back;
- проверить обе модели PID `FA7B` и `FA7C`;
- подтвердить reconnect/IF selection.

### Приоритет B — macro storage: статика завершена, нужна live-верификация

- call-site трассировка выполнена: macro-данные пишутся из apply-path
  `0x0040FA10` по `0x300 + slot*0x180` билдером `0x0040F6E0`, имена
  читаются с `+0x1F`, combo-данные — по `0x100 + slot*0x20`;
- остаются controlled capture с изменением ровно одного macro field
  и проверка chunk/ACK семантики перед любым разрешением записи.

### Приоритет C — firmware и неизвестные области

- найти UI action и call-chain firmware update;
- проверить ресурсы/embedded files установщика;
- не посылать update packet на live device до полной спецификации.

### Приоритет D — remaining LED verification

- Logo RGB mode names остаются неизвестными; не переносить в этот блок DPI Effect labels;
- выполнить differential live capture для подтверждения реакции LED и speed-кода;
- проверить сохранение неизвестных light-кодов round-trip без нормализации.

## 23. Воспроизводимость анализа

Проверка типов:

```bash
file extracted/app/OemDrv.exe \
     extracted/app/InitSetup.dll \
     extracted/app/uninstall.dll \
     "inspect/Phantom PRO Wireless Setup v1.0 20220830.exe"
```

Секции:

```bash
r2 -q -c iS extracted/app/OemDrv.exe
```

Импорты:

```bash
r2 -q -c ii extracted/app/OemDrv.exe
```

Строки:

```bash
strings -a -n 4 extracted/app/OemDrv.exe
```

Функции:

```bash
r2 -q -c 'aaa;aflj' extracted/app/OemDrv.exe
```

Полный report dump:

```bash
r2 -q -e scr.color=false \
  -i reports/OemDrv.pdf.commands \
  extracted/app/OemDrv.exe > reports/OemDrv.full.asm
```

## 24. Итоговая оценка готовности к Linux-порту

| Подсистема | Состояние |
|---|---|
| HID discovery/IF01 | достаточно для userspace-порта |
| report/checksum | восстановлено |
| CheckPsd | восстановлено |
| EEPROM read | восстановлено для canonical plan |
| EEPROM write packet | восстановлен |
| Main RGB | высокая уверенность |
| DPI stages/colors | высокая уверенность для records/checksum |
| advanced pairs | высокая уверенность для адресов и complement |
| Logo RGB layout | высокая уверенность, semantics mode частично неизвестна |
| KeyMatrix records | высокая уверенность формата, mapping slots частичный |
| DPI Effect | mode/light/speed fields восстановлены статически; speed range и firmware behavior требуют live-проверки |
| macros | UI подтверждён, device storage не подтверждён |
| firmware update | не восстановлено |
| kernel driver | отсутствует в поставленных материалах |

Главный практический вывод: для безопасного портирования не требуется
переписывать весь 2.7-МБ Windows GUI. Достаточно реализовать typed userspace
HID transport и подтверждённые RMW-транзакции, сохраняя неизвестные байты.
Полный машинный материал для повторной проверки находится в `reports/`.
