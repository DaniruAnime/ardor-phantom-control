# PortDrv MuseEmber — проверка и продолжение

## DPI Effect — семантика восстановлена

- EEPROM `0x4C`: mode; `0=OFF`, `1=Steady`, `2=Breathing`.
- EEPROM `0x4E`: brightness code; OEM lookup table at `0x005DB560`:
  `10 1E 3C 5A 80 96 B4 D2 E6 FF` (UI levels 1–10).
- EEPROM `0x50`: raw speed byte; actual allowed range and units remain unknown.
- Complement bytes follow `(0x55 - value) & 0xFF`.
- OEM OFF path writes only `00 55` at `0x4C..0x4D`; active mode writes all six bytes.
- `CAdvDlg` mode combo adds only `tc_led_mode1`, `tc_led_mode2`, and `tc_led_mode7`
  with item data `1`, `2`, `0`. `mode3..6` are not options in this control.

The `10` and `5` arguments passed to `0x00448230` for the DPI light/speed
controls are used by that helper as skin asset names in `"%sskins\\%s"`, not
as slider bounds. Speed units/range are therefore not yet recovered.

## Main RGB — исправлены подписи двух регуляторов по проверке на мыши

Пользователь проверил поведение физического устройства в режиме «Поток»:
- прежний контрол «Скорость» (1–10) фактически менял уровень яркости;
- прежний контрол «Яркость», который отключается в режиме «Стабильная», фактически
  соответствует скорости анимации.

В UI регуляторы переименованы и разведены по назначению: «Яркость» теперь управляет
тем контролом, который физически меняет световой уровень; «Скорость» — регулятором
анимации и отключается в «Стабильная». Внутренние поля LightingSettingsDraft и
EEPROM-кодирование намеренно не мигрировали: значения остаются привязаны к прежним
индексам и байтам, меняется только пользовательское соответствие. Это сохраняет
совместимость старых JSON-черновиков и считанных профилей.

## Logo RGB

MuseEmber's static correction is retained in the data model and write plan:
EEPROM `+6` is light, `+8` is speed (raw 1–5). The original decoder is
asymmetric for modes 4–5: it returns `+6` raw byte plus one instead of applying
the brightness table. The writer nevertheless table-encodes an explicitly
selected light index. Therefore mode 4–5 raw light bytes are not promoted to an
editable 1–10 index when importing a device profile; they remain untouched.

Logo RGB GUI controls remain hidden pending physical-device verification, as
requested earlier. Profile import/export and protocol support remain present.
Logo effect names 1–5 are still unknown.

## KeyMatrix

MuseEmber's static slot conversion and extended-data locations remain in the
source/report. Logical K-slot mapping does not prove physical shell-button
positions. Combo/macro storage is not added to live-write allowlist without
live transaction verification.

## UI integration

- Fixed a Qt widget-lifetime bug in `LightingSettingsPage`: the hidden Logo RGB
  card is now owned by the editor layout. Previously it was created but never
  parented/inserted, so Qt destroyed its C++ widget while Python fields still
  referenced its controls; startup then failed with `RuntimeError: Signal
  source has been deleted` when connecting `logo_mode_combo` signals.
- Navigation uses one seven-entry `_PAGE_METADATA` tuple for nav buttons,
  page stack validation and page headers.
- Restored responsive main-window sizing and DPI Effect scroll/compact action row.
- Overview device state now says `Не проверено` before a HID read and changes
  only after an explicit read attempt; no automatic polling is claimed.
- DPI page separately reports last EEPROM read status and local editor source.

## Validation

- `pytest -q`: 820 passed, 11 skipped.
- `python -m compileall -q src tests`: passed.
- 11 skipped tests require PySide6, unavailable in the build environment.
- No live HID reads or EEPROM writes were performed while implementing this UI
  correction. The Main RGB brightness/speed distinction is based on the user's
  reported test on the physical mouse in «Поток» mode.
