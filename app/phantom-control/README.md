# Phantom Control (Linux)

Linux port and reverse-engineering workspace for ARDOR GAMING Phantom PRO.

## Run on Arch Linux

```bash
sudo pacman -S --needed python python-pip
cd phantom-control-updated/phantom-control
python -m venv .venv
source .venv/bin/activate
python -m pip install -e '.[gui]'
phantom-control
```

CLI:

```bash
phantomctl --help
```

For tests:

```bash
python -m pip install -e '.[dev,gui]'
pytest -q
```

## Current reverse-engineering status

- Main RGB: localized modes and writer path recovered. UI brightness/speed labels are corrected based on physical-device testing; see `docs/main-rgb-ui-semantics.md`.
- Logo RGB: layout and mode/light/speed byte roles recovered; mode names remain
  unknown. GUI controls are deliberately hidden pending physical-device
  verification; profile/protocol support remains available.
- DPI Effect: mode, light lookup table and raw speed field recovered. The
  actual valid speed range/units remain unknown. See `docs/dpi-effect-semantics.md`.
- KeyMatrix logical record-to-slot mapping is statically recovered; physical
  button positions are not.

No live EEPROM writes were performed during this review. A passing test suite
is not proof of correct behaviour on physical hardware.
