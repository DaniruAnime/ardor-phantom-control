# ARDOR GAMING Phantom PRO — Linux control utility

Unofficial Linux control utility for the ARDOR GAMING Phantom PRO mouse, implemented in Python and PySide6.

> **Status:** reverse-engineering / experimental. Hardware writes should be treated cautiously. Keep a backup of device profiles and verify behavior on the actual mouse.

## Repository layout

- `app/phantom-control/` — application source, tests, and application documentation.
- `reverse-engineering/disassembly/` — disassembly and static-analysis outputs for the OEM driver and installer.
- `reverse-engineering/resources/` — extracted text/configuration resources used to identify OEM UI labels and defaults.
- `reverse-engineering/REVERSE_ENGINEERING_REPORT.md` — consolidated findings and confidence notes.
- `reverse-engineering/MUSEEMBER_REVIEW_NOTES.md` — review notes and additional findings.
- `releases/` — reviewed Python wheel.

The repository intentionally stores disassembly as text and analysis artifacts. It does not redistribute the original OEM executables or DLLs.

## Run on Arch Linux

```bash
cd app/phantom-control
python -m venv .venv
source .venv/bin/activate
python -m pip install -e '.[gui]'
phantom-control
```

## Tests

```bash
cd app/phantom-control
python -m pip install -e '.[gui,test]'
pytest -q
```

If the project does not define a `test` extra, install `pytest` separately.

## Reverse-engineering notes

Findings distinguish confirmed facts from hypotheses. In particular, UI labels and EEPROM fields should not be inferred solely from names in the OEM resources; consult the disassembly reports and hardware observations.

## License

No license has been assigned yet. Until a license is added, standard copyright applies to original project contributions. OEM-derived disassembly and extracted resources remain subject to their respective rights.
