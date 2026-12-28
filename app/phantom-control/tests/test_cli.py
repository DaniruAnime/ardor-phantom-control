import sys

import pytest

from phantom_control.cli import main


def test_unsafe_identify_command_is_not_registered(monkeypatch, capsys):
    monkeypatch.setattr(sys, "argv", ["phantomctl", "identify"])

    with pytest.raises(SystemExit) as error:
        main()

    assert error.value.code == 2
    captured = capsys.readouterr()
    assert "invalid choice" in captured.err
    assert "identify" not in captured.out


def test_config_inspect_is_offline_and_reports_dpi(tmp_path, monkeypatch, capsys):
    from pathlib import Path

    ini = tmp_path / "Cfg.ini"
    ini.write_text(
        "[OPT]\nVID=0x25A7\nPID=0xFA7B\n"
        "[DEV_1]\nSensor=0x3395\nCID=0x2C\nMID=0x04\n"
        "DM=2\nDPI=800,1600\nDC=255,0,0,0,255,0\nDPIH=25\n",
        encoding="utf-8",
    )
    monkeypatch.setattr(sys, "argv", ["phantomctl", "config-inspect", str(ini)])

    assert main() == 0
    output = capsys.readouterr().out
    assert "VID:PID: 25A7:FA7B" in output
    assert "DM=2" in output
    assert "800 CPI" in output
    assert "#00FF00" in output
    assert "к мыши обращений не было" in output


def test_config_inspect_reports_parse_errors(tmp_path, monkeypatch, capsys):
    ini = tmp_path / "broken.ini"
    ini.write_text("[DEV_1]\nSensor=0x3395\n", encoding="utf-8")
    monkeypatch.setattr(sys, "argv", ["phantomctl", "config-inspect", str(ini)])

    assert main() == 1
    assert "Ошибка конфигурации" in capsys.readouterr().out


def test_read_plan_cli_is_offline(monkeypatch, capsys):
    from phantom_control import cli

    def fail_if_called():
        raise AssertionError("read-plan must not enumerate or open the mouse")

    monkeypatch.setattr(cli, "find_phantom", fail_if_called)
    monkeypatch.setattr(sys, "argv", ["phantomctl", "read-plan"])

    assert main() == 0
    output = capsys.readouterr().out
    assert "План чтения EEPROM" in output
    assert "address=0x0000" in output
    assert "Ни один HID-отчёт не отправлялся" in output


def test_profile_inspect_cli_is_offline_and_decodes(tmp_path, monkeypatch, capsys):
    from phantom_control import cli
    from phantom_control.protocol.device_profile import DeviceProfile

    def fail_if_called():
        raise AssertionError("profile-inspect must not enumerate or open the mouse")

    monkeypatch.setattr(cli, "find_phantom", fail_if_called)
    profile_path = tmp_path / "snapshot.json"
    profile = DeviceProfile.from_region_bytes({"polling_rate": b"\x02\x53"})
    profile.save_json(profile_path)
    monkeypatch.setattr(
        sys, "argv", ["phantomctl", "profile-inspect", str(profile_path)]
    )

    assert main() == 0
    output = capsys.readouterr().out
    assert "ARDOR GAMING Phantom PRO" in output
    assert "polling_rate: 500 Гц" in output
    assert "Отсутствующие блоки" in output
    assert "JSON-снимка" in output


def test_profile_inspect_cli_reports_invalid_file(tmp_path, monkeypatch, capsys):
    profile_path = tmp_path / "broken.json"
    profile_path.write_text("{not-json", encoding="utf-8")
    monkeypatch.setattr(
        sys, "argv", ["phantomctl", "profile-inspect", str(profile_path)]
    )

    assert main() == 1
    assert "Ошибка профиля" in capsys.readouterr().out


def test_local_profile_inspect_cli_is_offline(tmp_path, monkeypatch, capsys):
    from phantom_control import cli
    from phantom_control.protocol.local_profile import LocalConfigurationProfile

    def fail_if_called():
        raise AssertionError("local-profile-inspect must not enumerate or open the mouse")

    monkeypatch.setattr(cli, "find_phantom", fail_if_called)
    path = tmp_path / "local.phantom.json"
    LocalConfigurationProfile.empty_template(
        name="Daily", description="Daily use"
    ).save_json(path)
    monkeypatch.setattr(
        sys, "argv", ["phantomctl", "local-profile-inspect", str(path)]
    )

    assert main() == 0
    output = capsys.readouterr().out
    assert "Локальный профиль: Daily" in output
    assert "не применён к мыши" in output
    assert "HID и EEPROM не использовались" in output


def test_local_profile_inspect_cli_reports_invalid_file(tmp_path, monkeypatch, capsys):
    path = tmp_path / "invalid.phantom.json"
    path.write_text("{broken", encoding="utf-8")
    monkeypatch.setattr(
        sys, "argv", ["phantomctl", "local-profile-inspect", str(path)]
    )

    assert main() == 1
    assert "Ошибка локального профиля" in capsys.readouterr().out


def test_eeprom_read_cli_requires_explicit_confirmation_before_device_scan(
    monkeypatch, capsys, tmp_path
):
    from phantom_control import cli

    def fail_if_called():
        raise AssertionError("device scan must not run without explicit confirmation")

    monkeypatch.setattr(cli, "find_phantom", fail_if_called)
    monkeypatch.setattr(
        sys,
        "argv",
        ["phantomctl", "eeprom-read", "--output", str(tmp_path / "snapshot.json")],
    )

    assert main() == 2
    assert "--confirm-read-only" in capsys.readouterr().out


def test_eeprom_read_cli_rejects_nonpositive_timeout_before_device_scan(
    monkeypatch, capsys, tmp_path
):
    from phantom_control import cli

    def fail_if_called():
        raise AssertionError("device scan must not run with an invalid timeout")

    monkeypatch.setattr(cli, "find_phantom", fail_if_called)
    monkeypatch.setattr(
        sys,
        "argv",
        [
            "phantomctl", "eeprom-read", "--output", str(tmp_path / "snapshot.json"),
            "--confirm-read-only", "--timeout", "0",
        ],
    )

    assert main() == 2
    assert "Таймаут должен быть конечным положительным" in capsys.readouterr().out


def test_check_psd_requires_explicit_confirmation_before_device_scan(monkeypatch, capsys):
    from phantom_control import cli

    def fail_if_called():
        raise AssertionError("device scan must not run without explicit confirmation")

    monkeypatch.setattr(cli, "find_phantom", fail_if_called)
    monkeypatch.setattr(sys, "argv", ["phantomctl", "check-psd"])

    assert main() == 2
    output = capsys.readouterr().out
    assert "--confirm-read-only" in output
    assert "CheckPsd (0x01)" in output


@pytest.mark.parametrize("timeout", ["0", "-1", "nan", "inf"])
def test_check_psd_rejects_invalid_timeout_before_device_scan(
    monkeypatch, capsys, timeout
):
    from phantom_control import cli

    def fail_if_called():
        raise AssertionError("device scan must not run with an invalid timeout")

    monkeypatch.setattr(cli, "find_phantom", fail_if_called)
    monkeypatch.setattr(
        sys, "argv",
        ["phantomctl", "check-psd", "--confirm-read-only", "--timeout", timeout],
    )

    assert main() == 2
    assert "конечным положительным" in capsys.readouterr().out


def test_check_psd_cli_queries_secondary_pid_through_typed_transport(
    monkeypatch, capsys
):
    from pathlib import Path
    from phantom_control import cli
    from phantom_control.device import HidrawDevice
    from phantom_control.protocol.check_psd import DeviceIdentity
    from phantom_control.protocol.reports import parse_vendor_response

    device = HidrawDevice(
        path=Path("/dev/hidraw7"),
        vendor_id=0x25A7,
        product_id=0xFA7C,
        interface_number=1,
        name="Compx 2.4G Dual Mode Mouse",
        sysfs_path=Path("/sys"),
        accessible=True,
    )
    monkeypatch.setattr(cli, "find_phantom", lambda: [device])

    class FakeTransport:
        def __init__(self, selected):
            assert selected is device
            self.device = selected
            self.info = None

        def __enter__(self):
            from phantom_control.transport.hidraw import HidrawInfo
            self.info = HidrawInfo(bus_type=3, vendor_id=0x25A7, product_id=0xFA7C)
            return self

        def __exit__(self, exc_type, exc, tb):
            self.closed = True

    monkeypatch.setattr(cli, "HidrawTransport", FakeTransport)
    response = parse_vendor_response(
        bytes.fromhex("09 01 00 00 00 08 5C 5B 58 77 2C 04 00 00 00 00 8D")
    )
    calls = []

    def fake_query(transport, *, timeout):
        assert transport.device.product_id == 0xFA7C
        assert transport.info.product_id == 0xFA7C
        calls.append(timeout)
        return DeviceIdentity(response=response, status=0, cid=0x2C, mid=0x04)

    monkeypatch.setattr(cli, "query_device_identity", fake_query)
    monkeypatch.setattr(
        sys, "argv", ["phantomctl", "check-psd", "--confirm-read-only"]
    )

    assert main() == 0
    output = capsys.readouterr().out
    assert "25A7:FA7C" in output
    assert "CID: 0x2C" in output
    assert "MID: 0x04" in output
    assert "EEPROM не изменялась" in output
    assert calls == [0.6]


def test_check_psd_cli_rejects_multiple_control_interfaces(monkeypatch, capsys):
    from pathlib import Path
    from phantom_control import cli
    from phantom_control.device import HidrawDevice

    devices = [
        HidrawDevice(
            path=Path(f"/dev/hidraw{index}"),
            vendor_id=0x25A7,
            product_id=0xFA7B,
            interface_number=1,
            name="Compx 2.4G Dual Mode Mouse",
            sysfs_path=Path("/sys"),
            accessible=True,
        )
        for index in (4, 5)
    ]
    monkeypatch.setattr(cli, "find_phantom", lambda: devices)
    monkeypatch.setattr(
        sys, "argv", ["phantomctl", "check-psd", "--confirm-read-only"]
    )

    assert main() == 1
    assert "несколько интерфейсов" in capsys.readouterr().out


def test_matugen_sync_dry_run_never_scans_hid(tmp_path, monkeypatch, capsys):
    from phantom_control import cli

    palette = tmp_path / "matugen.conf"
    palette.write_text(
        "[ColorScheme]\n"
        + "\n".join(
            f"{key}=" + ", ".join(["#FF010203"] * 22)
            for key in ("active_colors", "inactive_colors", "disabled_colors")
        )
        + "\n",
        encoding="utf-8",
    )
    monkeypatch.setattr(
        cli,
        "find_phantom",
        lambda: pytest.fail("dry-run must not enumerate HID devices"),
    )
    monkeypatch.setattr(
        sys,
        "argv",
        ["phantomctl", "matugen-sync", "--palette", str(palette), "--dry-run"],
    )

    assert main() == 0
    output = capsys.readouterr().out
    assert "Цвет Accent: #010203" in output
    assert "dry-run" in output


def test_matugen_sync_requires_confirmation_before_device_access(
    tmp_path, monkeypatch, capsys
):
    from phantom_control import cli

    palette = tmp_path / "matugen.conf"
    palette.write_text(
        "[ColorScheme]\n"
        + "\n".join(
            f"{key}=" + ", ".join(["#FF010203"] * 22)
            for key in ("active_colors", "inactive_colors", "disabled_colors")
        )
        + "\n",
        encoding="utf-8",
    )
    monkeypatch.setattr(
        cli,
        "find_phantom",
        lambda: pytest.fail("confirmation gate must run before HID discovery"),
    )
    monkeypatch.setattr(
        sys,
        "argv",
        ["phantomctl", "matugen-sync", "--palette", str(palette)],
    )

    assert main() == 2
    assert "--confirm-write" in capsys.readouterr().out


def test_matugen_sync_passes_resolved_color_to_main_rgb_writer(
    tmp_path, monkeypatch, capsys
):
    from phantom_control import cli

    palette = tmp_path / "matugen.conf"
    palette.write_text(
        "[ColorScheme]\n"
        + "\n".join(
            f"{key}=" + ", ".join(["#FF0A0B0C"] * 22)
            for key in ("active_colors", "inactive_colors", "disabled_colors")
        )
        + "\n",
        encoding="utf-8",
    )
    calls = []
    kwargs_expected = {"ack_timeout": 2.0, "readback_timeout": 1.0}
    monkeypatch.setattr(
        cli,
        "set_main_rgb_color",
        lambda color, **kwargs: calls.append(("main", color, kwargs)) or 0,
    )
    monkeypatch.setattr(
        cli,
        "set_dpi_indicator_color",
        lambda color, **kwargs: calls.append(("dpi", color, kwargs)) or 0,
    )
    monkeypatch.setattr(
        sys,
        "argv",
        [
            "phantomctl",
            "matugen-sync",
            "--palette",
            str(palette),
            "--confirm-write",
            "--ack-timeout",
            "2",
        ],
    )

    assert main() == 0
    assert calls == [
        ("main", "#0A0B0C", kwargs_expected),
        ("dpi", "#0A0B0C", kwargs_expected),
    ]
    output = capsys.readouterr().out
    assert "Цвет Accent: #0A0B0C" in output
    assert "Main RGB и настроенные DPI-индикаторы" in output



def test_matugen_sync_stops_before_dpi_when_main_rgb_failed(
    tmp_path, monkeypatch, capsys
):
    from phantom_control import cli

    palette = tmp_path / "matugen.conf"
    palette.write_text(
        "[ColorScheme]\n"
        + "\n".join(
            f"{key}=" + ", ".join(["#FF0A0B0C"] * 22)
            for key in ("active_colors", "inactive_colors", "disabled_colors")
        )
        + "\n",
        encoding="utf-8",
    )
    calls = []
    monkeypatch.setattr(
        cli,
        "set_main_rgb_color",
        lambda color, **kwargs: calls.append(("main", color)) or 3,
    )
    monkeypatch.setattr(
        cli,
        "set_dpi_indicator_color",
        lambda color, **kwargs: calls.append(("dpi", color)) or 0,
    )
    monkeypatch.setattr(
        sys,
        "argv",
        [
            "phantomctl", "matugen-sync", "--palette", str(palette),
            "--confirm-write",
        ],
    )

    assert main() == 3
    assert calls == [("main", "#0A0B0C")]
    assert "DPI-индикаторов не запускалась" in capsys.readouterr().out
