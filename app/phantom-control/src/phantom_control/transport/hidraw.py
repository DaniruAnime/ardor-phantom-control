from __future__ import annotations

from collections import deque
import fcntl
from contextlib import contextmanager
from functools import wraps
from math import isfinite
import os
import selectors
import struct
from threading import RLock
from dataclasses import dataclass
from pathlib import Path
from time import monotonic
from typing import Callable

from phantom_control.device import (
    HidrawDevice,
    PHANTOM_PRODUCT_IDS,
    PHANTOM_VENDOR_ID,
)
from phantom_control.protocol.check_psd import (
    CHECK_PSD_COMMAND,
    CheckPsdRequest,
    FEATURE_REPORT_LENGTH as CHECK_PSD_FEATURE_REPORT_LENGTH,
)
from phantom_control.protocol.eeprom import (
    CONFIRMED_EEPROM_WRITE_REGIONS,
    EEPROM_WRITE_COMMAND,
    EepromReadRequest,
    EepromWriteRequest,
    FEATURE_REPORT_LENGTH,
    is_confirmed_eeprom_write_range,
)
from phantom_control.protocol.input_reports import InputReportDispatchError
from phantom_control.protocol.read_plan import build_eeprom_read_plan
from phantom_control.protocol.profiles import (
    MAIN_RGB_BRIGHTNESS_CODES_STANDARD,
    MainRgbMode,
    MainRgbProfile,
)
from phantom_control.protocol.reports import (
    FEATURE_REPORT_LENGTHS,
    calculate_checksum,
)


# Linux ioctl encoding.
_IOC_READ = 2
_IOC_WRITE = 1

_IOC_TYPE_BITS = 8
_IOC_SIZE_BITS = 14
_IOC_NR_BITS = 8

_IOC_NR_SHIFT = 0
_IOC_TYPE_SHIFT = _IOC_NR_BITS
_IOC_SIZE_SHIFT = _IOC_TYPE_SHIFT + _IOC_TYPE_BITS
_IOC_DIR_SHIFT = _IOC_SIZE_SHIFT + _IOC_SIZE_BITS

_IOC_SIZE_MAX = (1 << _IOC_SIZE_BITS) - 1

HID_MAX_REPORT_SIZE = 4096
HID_MAX_DESCRIPTOR_SIZE = 4096
MAX_PENDING_INPUT_REPORTS = 1024
DEFAULT_MAX_UNRELATED_INPUT_REPORTS = 256

def _ioc(direction: int, type_char: str, number: int, size: int) -> int:
    if not 0 <= size <= _IOC_SIZE_MAX:
        raise ValueError(f"Invalid ioctl size: {size}")

    return (
        (direction << _IOC_DIR_SHIFT)
        | (size << _IOC_SIZE_SHIFT)
        | (ord(type_char) << _IOC_TYPE_SHIFT)
        | (number << _IOC_NR_SHIFT)
    )

# Descriptor ioctl requests.
HIDIOCGRDESCSIZE = _ioc(
    _IOC_READ,
    "H",
    0x01,
    4,
)

HIDIOCGRDESC = _ioc(
    _IOC_READ,
    "H",
    0x02,
    4 + HID_MAX_DESCRIPTOR_SIZE,
)


def _feature_ioctl_request(operation: int, length: int) -> int:
    if not 1 <= length <= HID_MAX_REPORT_SIZE:
        raise ValueError(f"Invalid HID report length: {length}")

    return _ioc(
        _IOC_READ | _IOC_WRITE,
        "H",
        operation,
        length,
    )


def hidio_csfeature_request(length: int) -> int:
    """Build HIDIOCSFEATURE ioctl request."""
    return _feature_ioctl_request(0x06, length)


def hidio_cgfeature_request(length: int) -> int:
    """Build HIDIOCGFEATURE ioctl request."""
    return _feature_ioctl_request(0x07, length)


_RAW_INFO_FORMAT = "=Ihh"
_RAW_INFO_SIZE = struct.calcsize(_RAW_INFO_FORMAT)

HIDIOCGRAWINFO = _ioc(
    _IOC_READ,
    "H",
    0x03,
    _RAW_INFO_SIZE,
)


@dataclass(frozen=True, slots=True)
class HidrawInfo:
    bus_type: int
    vendor_id: int
    product_id: int


def decode_raw_info(data: bytes | bytearray) -> HidrawInfo:
    if len(data) != _RAW_INFO_SIZE:
        raise ValueError(
            f"Invalid HID raw info size: {len(data)}"
        )

    bus_type, vendor_id, product_id = struct.unpack(
        _RAW_INFO_FORMAT,
        data,
    )

    return HidrawInfo(
        bus_type=bus_type,
        vendor_id=vendor_id & 0xFFFF,
        product_id=product_id & 0xFFFF,
    )



def _serialized_protocol_io(method):
    """Serialize each public HID operation with any active protocol session."""
    @wraps(method)
    def wrapped(self, *args, **kwargs):
        with self.protocol_session():
            return method(self, *args, **kwargs)
    return wrapped


class HidrawTransport:
    """Low-level connection to the Phantom PRO control interface.

    Enabled Feature SET paths are limited to typed CheckPsd (0x01), EEPROM
    Read (0x08), and bounded EEPROM Write (0x07) chunks inside the statically
    confirmed spans. Command 0x09 and arbitrary Feature Reports remain
    unavailable. No HID reports are sent automatically.
    """

    def __init__(self, device: HidrawDevice) -> None:
        if device.vendor_id != PHANTOM_VENDOR_ID:
            raise ValueError("Unexpected USB vendor ID")

        if device.product_id not in PHANTOM_PRODUCT_IDS:
            raise ValueError("Unexpected USB product ID")

        if device.interface_number != 1:
            raise ValueError(
                "Refusing to open anything except HID interface 01"
            )

        self.device = device
        self._fd: int | None = None
        self.info: HidrawInfo | None = None
        self._pending_input_reports: deque[bytes] = deque()
        self._protocol_lock = RLock()

    @property
    def is_open(self) -> bool:
        return self._fd is not None

    @contextmanager
    def protocol_session(self):
        """Exclusively own this interface's request/response stream.

        The lock is re-entrant so typed readers and Feature SET methods can be
        called from inside a larger transaction session on the same thread.
        Other threads cannot consume Input Reports or issue typed commands until
        the enclosing operation completes.
        """
        with self._protocol_lock:
            yield self

    def _require_open(self) -> int:
        if self._fd is None:
            raise RuntimeError("Device is not open")

        return self._fd

    @_serialized_protocol_io
    def open(self) -> HidrawTransport:
        if self.is_open:
            raise RuntimeError("Device is already open")

        flags = os.O_RDWR | os.O_NONBLOCK | os.O_CLOEXEC
        self._fd = os.open(self.device.path, flags)

        try:
            self.info = self.get_raw_info()

            if self.info.vendor_id != PHANTOM_VENDOR_ID:
                raise RuntimeError("Opened device has unexpected VID")

            if self.info.product_id not in PHANTOM_PRODUCT_IDS:
                raise RuntimeError("Opened device has unsupported PID")
            if self.info.product_id != self.device.product_id:
                raise RuntimeError("Opened HID identity does not match discovered device")

        except Exception:
            self.close()
            raise

        return self

    @_serialized_protocol_io
    def get_raw_info(self) -> HidrawInfo:
        fd = self._require_open()
        buffer = bytearray(_RAW_INFO_SIZE)

        fcntl.ioctl(
            fd,
            HIDIOCGRAWINFO,
            buffer,
            True,
        )

        return decode_raw_info(buffer)

    @_serialized_protocol_io
    def get_report_descriptor(self) -> bytes:
        """Read the HID Report Descriptor from the kernel."""
        fd = self._require_open()

        size_buffer = bytearray(4)

        fcntl.ioctl(
            fd,
            HIDIOCGRDESCSIZE,
            size_buffer,
            True,
        )

        descriptor_size = struct.unpack("=I", size_buffer)[0]

        if not 1 <= descriptor_size <= HID_MAX_DESCRIPTOR_SIZE:
            raise RuntimeError(
                f"Invalid HID descriptor size: {descriptor_size}"
            )

        descriptor_buffer = bytearray(
            4 + HID_MAX_DESCRIPTOR_SIZE
        )

        struct.pack_into(
            "=I",
            descriptor_buffer,
            0,
            descriptor_size,
        )

        fcntl.ioctl(
            fd,
            HIDIOCGRDESC,
            descriptor_buffer,
            True,
        )

        returned_size = struct.unpack_from(
            "=I",
            descriptor_buffer,
            0,
        )[0]

        if returned_size != descriptor_size:
            raise RuntimeError(
                "HID descriptor size changed during retrieval"
            )

        return bytes(
            descriptor_buffer[4:4 + descriptor_size]
        )

    def send_read_only_feature_report(self, report: bytes) -> int:
        """Reject raw Feature Reports; callers must use a typed request."""
        raise PermissionError(
            "Raw Feature Reports are disabled; use a documented typed request"
        )

    @_serialized_protocol_io
    def send_check_psd_request(self, request: CheckPsdRequest) -> int:
        """Send the statically reconstructed, read-only CheckPsd command.

        Only ``CheckPsdRequest`` objects are accepted. The packet is generated
        internally and checked for report ID, command, marker, nonce range,
        exact size and checksum before HIDIOCSFEATURE is issued.
        """
        fd = self._require_open()
        if not isinstance(request, CheckPsdRequest):
            raise TypeError("request must be a CheckPsdRequest")

        report = request.to_feature_report()
        if len(report) != CHECK_PSD_FEATURE_REPORT_LENGTH:
            raise ValueError("CheckPsd report must contain exactly 17 bytes")
        if report[0] != 0x08 or report[1] != CHECK_PSD_COMMAND:
            raise ValueError("CheckPsd report has an unexpected report/command ID")
        if report[2:5] != b"\x00\x00\x00" or report[5] != 0x08:
            raise ValueError("CheckPsd report has unexpected fixed fields")
        if report[6:10] != request.nonce:
            raise ValueError("CheckPsd nonce does not match typed request")
        if report[10:16] != bytes(6):
            raise ValueError("CheckPsd reserved bytes must be zero")
        if any(value < 1 or value > 100 for value in report[6:10]):
            raise ValueError("CheckPsd nonce bytes must be in range 1..100")
        if report[-1] != calculate_checksum(report[:-1]):
            raise ValueError("CheckPsd report checksum validation failed")

        payload = bytearray(report)
        ioctl_request = hidio_csfeature_request(len(payload))
        return fcntl.ioctl(
            fd,
            ioctl_request,
            payload,
            True,
        )

    @_serialized_protocol_io
    def send_eeprom_read_request(self, request: EepromReadRequest) -> int:
        """Send one typed, bounded EEPROM read request (command 0x08).

        This is the only path for EEPROM reads. It accepts an
        ``EepromReadRequest`` rather than raw bytes, builds the exact command
        internally, and re-validates its ID, command, size and checksum before
        issuing HIDIOCSFEATURE. CheckPsd has a separate typed read-only path.
        EEPROM write command 0x07, the previously misidentified command 0x09,
        and arbitrary reports remain unavailable through this method.
        """
        fd = self._require_open()
        if not isinstance(request, EepromReadRequest):
            raise TypeError("request must be an EepromReadRequest")

        allowed_requests = {
            (item.address, item.length)
            for item in build_eeprom_read_plan().requests
        }
        if (request.address, request.length) not in allowed_requests:
            raise PermissionError(
                "EEPROM read request is outside the documented Phantom PRO "
                "profile read plan; it must match an exact chunk in the canonical allowlist"
            )

        report = request.to_feature_report()
        if len(report) != FEATURE_REPORT_LENGTH:
            raise ValueError("EEPROM read report must contain exactly 17 bytes")
        if report[0] != 0x08 or report[1] != 0x08:
            raise ValueError("EEPROM read request has an unexpected report/command ID")
        if report[-1] != calculate_checksum(report[:-1]):
            raise ValueError("EEPROM read request checksum validation failed")
        if report[2] != 0x00:
            raise ValueError("EEPROM read request reserved byte must be zero")
        encoded_address = (report[3] << 8) | report[4]
        if encoded_address != request.address or report[5] != request.length:
            raise ValueError("EEPROM read request fields do not match typed request")

        payload = bytearray(report)
        ioctl_request = hidio_csfeature_request(len(payload))
        return fcntl.ioctl(
            fd,
            ioctl_request,
            payload,
            True,
        )

    @_serialized_protocol_io
    def _send_eeprom_write_request(self, request: EepromWriteRequest) -> int:
        """Send one allowlisted EEPROM Write chunk, exactly once.

        This is deliberately a private transport primitive.  Callers must use
        a guarded transaction service which performs fresh preflight and
        independent read-back; this method itself never retries and never
        treats an ioctl return value as proof that EEPROM changed.
        """
        fd = self._require_open()
        if not isinstance(request, EepromWriteRequest):
            raise TypeError("request must be an EepromWriteRequest")
        if not is_confirmed_eeprom_write_range(request.address, request.length):
            spans = ", ".join(
                f"0x{start:04X}..0x{start + size - 1:04X}"
                for start, size in CONFIRMED_EEPROM_WRITE_REGIONS
            )
            raise PermissionError(
                "EEPROM write chunk is outside the confirmed write allowlist: "
                + spans
            )

        report = request.to_feature_report()
        if len(report) != FEATURE_REPORT_LENGTH:
            raise ValueError("EEPROM write report must contain exactly 17 bytes")
        if report[0] != 0x08 or report[1] != EEPROM_WRITE_COMMAND:
            raise ValueError("EEPROM write report has an unexpected report/command ID")
        if report[2] != 0x00:
            raise ValueError("EEPROM write report reserved byte must be zero")
        encoded_address = (report[3] << 8) | report[4]
        if encoded_address != request.address or report[5] != request.length:
            raise ValueError("EEPROM write report fields do not match typed request")
        if report[6:6 + request.length] != request.data:
            raise ValueError("EEPROM write report data does not match typed request")
        if report[6 + request.length:16] != bytes(10 - request.length):
            raise ValueError("EEPROM write report padding must be zero")
        if report[16] != calculate_checksum(report[:16]):
            raise ValueError("EEPROM write report checksum validation failed")

        payload = bytearray(report)
        ioctl_request = hidio_csfeature_request(len(payload))
        return fcntl.ioctl(fd, ioctl_request, payload, True)

    @_serialized_protocol_io
    def _send_main_rgb_write_request(
        self,
        request: EepromWriteRequest,
        *,
        current_profile: MainRgbProfile | None = None,
    ) -> int:
        """Send one narrowly scoped Main RGB EEPROM Write (0x07) Feature SET.

        Exactly one HIDIOCSFEATURE ioctl is issued. This method never retries.
        An ioctl exception does not prove that the device rejected the report;
        callers must use MainRgbTransactionService and perform independent
        EEPROM read-back before classifying the transaction.

        The only permitted write range is 0x00A0..0x00A6 (seven bytes). OFF
        updates additionally require the checksum-valid pre-write profile and
        must preserve its existing RGB/brightness/speed bytes.
        """
        fd = self._require_open()
        if not isinstance(request, EepromWriteRequest):
            raise TypeError("request must be an EepromWriteRequest")
        if request.address != 0x00A0 or request.length != 7:
            raise PermissionError(
                "Only the exact seven-byte Main RGB range 0x00A0..0x00A6 is writable"
            )
        if current_profile is not None and not isinstance(current_profile, MainRgbProfile):
            raise TypeError("current_profile must be a MainRgbProfile or None")

        # A valid checksum and a recognized mode are required before building
        # any HID report. The synthetic eighth byte is not transmitted.
        profile = MainRgbProfile.from_bytes(request.data + b"\x00")
        if profile.mode is None:
            raise ValueError(
                f"Unsupported Main RGB mode in EEPROM: 0x{profile.mode_code:02X}"
            )

        if profile.mode is MainRgbMode.OFF:
            if current_profile is None:
                raise ValueError(
                    "OFF Main RGB writes require the validated current profile"
                )
            current = MainRgbProfile.from_bytes(current_profile.raw)
            expected_prefix = bytes((int(MainRgbMode.OFF),)) + current.raw[1:6]
            if request.data[:6] != expected_prefix:
                raise ValueError(
                    "OFF Main RGB write must preserve current RGB, brightness and speed"
                )
        else:
            if profile.mode is MainRgbMode.MODE_1:
                if profile.brightness_code != MAIN_RGB_BRIGHTNESS_CODES_STANDARD[0]:
                    raise ValueError(
                        "Steady Main RGB mode requires its fixed first brightness code"
                    )
            elif profile.brightness_index is None:
                raise ValueError(
                    "Main RGB brightness byte is not a recognized mode selector"
                )
            if profile.speed_index is None:
                raise ValueError(
                    "Main RGB speed byte is not a recognized mode selector"
                )

        # Deliberately one-shot: no retry on ioctl failure or ambiguous result.
        return self._send_eeprom_write_request(request)

    @_serialized_protocol_io
    def get_feature_report(
        self,
        report_id: int,
        length: int,
    ) -> bytes:
        """
        Request a Feature Report by its Report ID.

        length includes the Report ID byte.
        """
        fd = self._require_open()

        if not 0 <= report_id <= 0xFF:
            raise ValueError("Report ID must fit in one byte")

        expected_length = FEATURE_REPORT_LENGTHS.get(report_id)
        if expected_length is None:
            raise ValueError(f"Unsupported Feature Report ID: 0x{report_id:02X}")

        if length != expected_length:
            raise ValueError(
                f"Feature Report 0x{report_id:02X} must be {expected_length} "
                f"bytes, got {length}"
            )

        request = hidio_cgfeature_request(length)

        buffer = bytearray(length)
        buffer[0] = report_id

        result = fcntl.ioctl(
            fd,
            request,
            buffer,
            True,
        )

        if result < 0 or result > length:
            raise RuntimeError(
                f"Unexpected Feature Report result: {result}"
            )

        return bytes(buffer[:result])

    @_serialized_protocol_io
    def read_input_report(
        self,
        timeout: float = 1.0,
        max_length: int = 64,
    ) -> bytes | None:
        """Return the oldest pending report before reading the device."""
        self._require_open()
        if not isinstance(timeout, (int, float)) or not isfinite(timeout) or timeout < 0:
            raise ValueError("Timeout must be finite and non-negative")
        if isinstance(max_length, bool) or not isinstance(max_length, int) or not 1 <= max_length <= HID_MAX_REPORT_SIZE:
            raise ValueError("Invalid input report buffer size")
        if self._pending_input_reports:
            return self._pending_input_reports.popleft()
        return self._read_input_report_from_fd(timeout, max_length)

    @_serialized_protocol_io
    def read_input_report_for(
        self,
        report_id: int,
        command_id: int,
        timeout: float = 1.0,
        max_length: int = 64,
        *,
        max_unrelated_reports: int = DEFAULT_MAX_UNRELATED_INPUT_REPORTS,
        consume_unmatched: Callable[[bytes], bool] | None = None,
    ) -> bytes | None:
        """Return a report matching ``(report_id, command_id)``.

        Other reports are retained in a bounded FIFO for another typed
        reader. ``consume_unmatched`` may explicitly handle a report (for
        example, an asynchronous notification) and return True; every other
        report remains queued. This method never transmits a request.
        """
        self._require_open()
        for value, name in ((report_id, "report_id"), (command_id, "command_id")):
            if isinstance(value, bool) or not isinstance(value, int) or not 0 <= value <= 0xFF:
                raise ValueError(f"{name} must be an integer in range 0..255")
        if not isinstance(timeout, (int, float)) or not isfinite(timeout) or timeout < 0:
            raise ValueError("Timeout must be finite and non-negative")
        if isinstance(max_length, bool) or not isinstance(max_length, int) or not 1 <= max_length <= HID_MAX_REPORT_SIZE:
            raise ValueError("Invalid input report buffer size")
        if (
            isinstance(max_unrelated_reports, bool)
            or not isinstance(max_unrelated_reports, int)
            or max_unrelated_reports < 1
        ):
            raise ValueError("max_unrelated_reports must be a positive integer")
        if consume_unmatched is not None and not callable(consume_unmatched):
            raise TypeError("consume_unmatched must be callable or None")

        def matches(report: bytes) -> bool:
            return len(report) >= 2 and report[0] == report_id and report[1] == command_id

        unrelated = 0
        pending = tuple(self._pending_input_reports)
        self._pending_input_reports.clear()
        for index, report in enumerate(pending):
            if matches(report):
                self._pending_input_reports.extend(pending[index + 1:])
                return report
            unrelated += 1
            try:
                consumed = consume_unmatched(report) if consume_unmatched is not None else False
            except Exception:
                self._pending_input_reports.append(report)
                self._pending_input_reports.extend(pending[index + 1:])
                raise
            if type(consumed) is not bool:
                self._pending_input_reports.append(report)
                self._pending_input_reports.extend(pending[index + 1:])
                raise TypeError("consume_unmatched must return bool")
            if not consumed:
                self._pending_input_reports.append(report)
            if unrelated > max_unrelated_reports:
                self._pending_input_reports.extend(pending[index + 1:])
                raise InputReportDispatchError(
                    "Too many unrelated HID reports while waiting for "
                    f"report 0x{report_id:02X}/command 0x{command_id:02X}"
                )

        deadline = monotonic() + timeout
        while True:
            remaining = deadline - monotonic()
            if remaining <= 0:
                return None
            if len(self._pending_input_reports) >= MAX_PENDING_INPUT_REPORTS:
                raise InputReportDispatchError(
                    "Pending HID Input Report buffer is full; refusing to discard reports"
                )
            report = self._read_input_report_from_fd(remaining, max_length)
            if report is None:
                return None
            if matches(report):
                return report
            unrelated += 1
            try:
                consumed = consume_unmatched(report) if consume_unmatched is not None else False
            except Exception:
                self._pending_input_reports.append(report)
                raise
            if type(consumed) is not bool:
                self._pending_input_reports.append(report)
                raise TypeError("consume_unmatched must return bool")
            if not consumed:
                self._pending_input_reports.append(report)
            if unrelated > max_unrelated_reports:
                raise InputReportDispatchError(
                    "Too many unrelated HID reports while waiting for "
                    f"report 0x{report_id:02X}/command 0x{command_id:02X}"
                )

    def _read_input_report_from_fd(
        self,
        timeout: float = 1.0,
        max_length: int = 64,
    ) -> bytes | None:
        """
        Read one asynchronous Input Report.

        Returns None when timeout expires.
        The report includes its Report ID.
        """
        fd = self._require_open()

        if not isinstance(timeout, (int, float)) or not isfinite(timeout) or timeout < 0:
            raise ValueError("Timeout must be finite and non-negative")

        if isinstance(max_length, bool) or not isinstance(max_length, int) or not 1 <= max_length <= HID_MAX_REPORT_SIZE:
            raise ValueError("Invalid input report buffer size")

        with selectors.DefaultSelector() as selector:
            selector.register(fd, selectors.EVENT_READ)

            ready = selector.select(timeout)

            if not ready:
                return None

            try:
                report = os.read(fd, max_length)
            except BlockingIOError:
                return None

        if not report:
            raise OSError("HID device disconnected")

        return report

    @_serialized_protocol_io
    def close(self) -> None:
        if self._fd is not None:
            os.close(self._fd)
            self._fd = None

        self.info = None
        self._pending_input_reports.clear()

    def __enter__(self) -> HidrawTransport:
        return self.open()

    def __exit__(self, exc_type, exc_value, traceback) -> None:
        self.close()
