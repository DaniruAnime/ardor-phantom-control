from __future__ import annotations

from threading import RLock
import pytest

from phantom_control.protocol.eeprom import EepromReadRequest
from phantom_control.protocol.read_plan import build_eeprom_read_plan
from phantom_control.transport.hidraw import HidrawTransport


def _mock_open_transport(monkeypatch):
    transport = HidrawTransport.__new__(HidrawTransport)
    transport._fd = 17
    transport._protocol_lock = RLock()
    calls = []

    def fake_ioctl(fd, ioctl_request, payload, mutate_flag):
        calls.append((fd, ioctl_request, bytes(payload), mutate_flag))
        return 0

    monkeypatch.setattr(
        "phantom_control.transport.hidraw.fcntl.ioctl",
        fake_ioctl,
    )
    return transport, calls


def test_transport_accepts_only_exact_chunks_from_the_profile_read_plan(monkeypatch):
    transport, calls = _mock_open_transport(monkeypatch)
    requests = build_eeprom_read_plan().requests

    for request in requests:
        assert transport.send_eeprom_read_request(request) == 0

    assert len(calls) == len(requests)
    assert all(call[0] == 17 and call[3] is True for call in calls)


def test_transport_rejects_ad_hoc_subrange_inside_allowed_profile_memory(monkeypatch):
    transport, calls = _mock_open_transport(monkeypatch)
    # Every byte is part of the documented Main RGB region, but this exact
    # address/length pair is not one of the canonical bounded read requests.
    request = EepromReadRequest(address=0x00A0, length=7)

    with pytest.raises(PermissionError, match="exact chunk"):
        transport.send_eeprom_read_request(request)
