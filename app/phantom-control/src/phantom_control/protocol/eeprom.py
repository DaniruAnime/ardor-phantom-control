from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass
from enum import Enum

from phantom_control.protocol.reports import (
    VendorResponse,
    calculate_checksum,
    parse_vendor_response,
)


FEATURE_REPORT_ID = 0x08
EEPROM_READ_COMMAND = 0x08
EEPROM_WRITE_COMMAND = 0x07
FEATURE_REPORT_LENGTH = 17
FEATURE_REPORT_BODY_LENGTH = 15
MAX_KNOWN_READ_CHUNK = 10
MAX_EEPROM_WRITE_CHUNK = 10

# EEPROM spans for which the Windows writer and its callers have been
# statically reconstructed.  A live write must remain wholly inside one of
# these spans; all other EEPROM bytes are read-only from this port.
CONFIRMED_EEPROM_WRITE_REGIONS: tuple[tuple[int, int], ...] = (
    (0x0000, 0x0002),  # polling selector
    (0x0002, 0x0002),  # DPI stage count
    (0x0004, 0x0002),  # active DPI stage
    (0x000A, 0x0002),  # LOD state
    (0x000C, 0x0020),  # DPI stage records
    (0x002C, 0x0020),  # DPI colour records
    (0x004C, 0x0006),  # DPI Effect raw value/complement pairs
    (0x0054, 0x000A),  # Logo RGB full record
    (0x0058, 0x0002),  # Logo RGB OFF overlay
    (0x0060, 0x0040),  # KeyMatrix records
    (0x00A0, 0x0007),  # Main RGB (reserved 0xA7 is not writable)
    (0x00A9, 0x0002),  # debounce
    (0x00AB, 0x0002),  # motion sync
    (0x00AD, 0x0002),  # sleep timeout
    (0x00AF, 0x0002),  # angle snapping / FixLine
    (0x00B1, 0x0002),  # ripple
    (0x00B3, 0x0002),  # light off on move
)


def is_confirmed_eeprom_write_range(address: int, length: int) -> bool:
    """Whether a complete bounded write chunk is inside a confirmed span."""
    if (
        isinstance(address, bool)
        or not isinstance(address, int)
        or isinstance(length, bool)
        or not isinstance(length, int)
        or not 1 <= length <= MAX_EEPROM_WRITE_CHUNK
    ):
        return False
    end = address + length
    return any(
        start <= address and end <= start + size
        for start, size in CONFIRMED_EEPROM_WRITE_REGIONS
    )


@dataclass(frozen=True, slots=True)
class EepromReadRequest:
    """A statically reconstructed EEPROM read request.

    This class only serializes a report. It does not open a device or send
    anything. HidrawTransport accepts only exact typed chunks from the
    documented, bounded profile-read plan; other address/length pairs are
    refused by the transport.
    """

    address: int
    length: int

    def __post_init__(self) -> None:
        if isinstance(self.address, bool) or not isinstance(self.address, int):
            raise TypeError("EEPROM address must be an integer")
        if not 0 <= self.address <= 0xFFFF:
            raise ValueError("EEPROM address must be in range 0x0000..0xFFFF")

        if isinstance(self.length, bool) or not isinstance(self.length, int):
            raise TypeError("EEPROM read length must be an integer")
        if not 1 <= self.length <= MAX_KNOWN_READ_CHUNK:
            raise ValueError(
                "EEPROM read length must be in range "
                f"1..{MAX_KNOWN_READ_CHUNK} bytes"
            )

        if self.address + self.length > 0x10000:
            raise ValueError("EEPROM read would exceed address 0xFFFF")

    def to_feature_report(self) -> bytes:
        """Build the 17-byte Feature Report without transmitting it.

        The driver's ReadEEPROM helper (`0x0044F060`) builds the 15-byte
        command body as:

            08 00 address_hi address_lo length 00 00 ... 00

        The outer Feature Report adds Report ID 0x08 and the protocol
        checksum over the first 16 bytes.
        """
        body = bytearray(FEATURE_REPORT_BODY_LENGTH)
        body[0] = EEPROM_READ_COMMAND
        body[2] = (self.address >> 8) & 0xFF
        body[3] = self.address & 0xFF
        body[4] = self.length

        report = bytearray((FEATURE_REPORT_ID,))
        report.extend(body)
        report.append(calculate_checksum(bytes(report)))

        assert len(report) == FEATURE_REPORT_LENGTH
        return bytes(report)


@dataclass(frozen=True, slots=True)
class EepromWriteRequest:
    """One offline EEPROM Write (0x07) chunk.

    Static analysis of ``OemDrv.exe`` function ``0x0044ED00`` shows a
    15-byte command body with command, reserved byte, big-endian address,
    length, and up to ten data bytes. ``0x0044F930`` wraps that body in a
    17-byte Feature Report (ID ``0x08`` plus checksum).

    This value object only serializes bytes. The transport exposes no public
    generic EEPROM writer; its private typed writer accepts this type only
    through the confirmed write allowlist, while Main RGB has additional
    profile-specific validation.
    """

    address: int
    data: bytes

    def __post_init__(self) -> None:
        if isinstance(self.address, bool) or not isinstance(self.address, int):
            raise TypeError("EEPROM address must be an integer")
        if not 0 <= self.address <= 0xFFFF:
            raise ValueError("EEPROM address must be in range 0x0000..0xFFFF")

        if not isinstance(self.data, (bytes, bytearray, memoryview)):
            raise TypeError("EEPROM write data must be bytes-like")
        immutable_data = bytes(self.data)
        object.__setattr__(self, "data", immutable_data)

        if not 1 <= len(immutable_data) <= MAX_EEPROM_WRITE_CHUNK:
            raise ValueError(
                "EEPROM write chunk must contain in range "
                f"1..{MAX_EEPROM_WRITE_CHUNK} bytes"
            )
        if self.address + len(immutable_data) > 0x10000:
            raise ValueError("EEPROM write would exceed address 0xFFFF")

    @property
    def length(self) -> int:
        return len(self.data)

    def to_feature_report(self) -> bytes:
        """Build the exact 17-byte report without transmitting it.

        The internal body is:

            07 00 address_hi address_lo length data[0..length-1] padding...

        The report checksum is ``(0x55 - sum(report[0:16])) & 0xFF``.
        """
        report = bytearray(FEATURE_REPORT_LENGTH)
        report[0] = FEATURE_REPORT_ID
        report[1] = EEPROM_WRITE_COMMAND
        report[2] = 0x00
        report[3] = (self.address >> 8) & 0xFF
        report[4] = self.address & 0xFF
        report[5] = self.length
        report[6:6 + self.length] = self.data
        report[16] = calculate_checksum(bytes(report[:16]))

        assert len(report) == FEATURE_REPORT_LENGTH
        return bytes(report)


def build_eeprom_write_report(address: int, data: bytes) -> bytes:
    """Convenience wrapper for the pure EEPROM write report builder."""
    return EepromWriteRequest(address=address, data=data).to_feature_report()


def build_eeprom_write_plan(
    address: int,
    data: bytes,
    *,
    max_chunk_size: int = MAX_EEPROM_WRITE_CHUNK,
) -> tuple[EepromWriteRequest, ...]:
    """Split a region into statically bounded offline write chunks.

    The Windows generic writer accepts a caller-selected chunk size and its
    common call sites use values no greater than ten. The 15-byte request body
    reserves five bytes for the command header, leaving at most ten data
    bytes. This helper enforces that limit and never performs device I/O.
    """
    if isinstance(address, bool) or not isinstance(address, int):
        raise TypeError("EEPROM address must be an integer")
    if not 0 <= address <= 0xFFFF:
        raise ValueError("EEPROM address must be in range 0x0000..0xFFFF")
    if not isinstance(data, (bytes, bytearray, memoryview)):
        raise TypeError("EEPROM write data must be bytes-like")
    payload = bytes(data)
    if not payload:
        raise ValueError("EEPROM write data must not be empty")
    if address + len(payload) > 0x10000:
        raise ValueError("EEPROM write would exceed address 0xFFFF")
    if isinstance(max_chunk_size, bool) or not isinstance(max_chunk_size, int):
        raise TypeError("max_chunk_size must be an integer")
    if not 1 <= max_chunk_size <= MAX_EEPROM_WRITE_CHUNK:
        raise ValueError(
            f"max_chunk_size must be between 1 and {MAX_EEPROM_WRITE_CHUNK}"
        )

    chunks = []
    for offset in range(0, len(payload), max_chunk_size):
        chunks.append(
            EepromWriteRequest(
                address=address + offset,
                data=payload[offset:offset + max_chunk_size],
            )
        )
    return tuple(chunks)


def build_eeprom_read_report(address: int, length: int) -> bytes:
    """Convenience wrapper for the pure EEPROM read report builder."""
    return EepromReadRequest(address=address, length=length).to_feature_report()


@dataclass(frozen=True, slots=True)
class EepromWriteResponse:
    """Decoded status from an EEPROM Write (0x07) response.

    The original writer checks the response command and the first payload
    byte (status) only. The remaining 13 payload bytes are retained verbatim
    because their meaning is not established by the available disassembly.
    In particular, they are not treated as an echoed address or length.
    """

    status: int
    uninterpreted_payload: bytes
    checksum: int
    vendor_response: VendorResponse

    @property
    def succeeded(self) -> bool:
        """Whether the original driver's write status byte is zero."""
        return self.status == 0


def parse_eeprom_write_response(report: bytes) -> EepromWriteResponse:
    """Parse an EEPROM Write (0x07) response without performing I/O.

    The original writer waits for command 0x07 and treats payload byte 0 as
    status. It does not inspect the rest of the response, so the remaining
    13 bytes are exposed unchanged rather than assigned speculative fields.
    """
    response = parse_vendor_response(report)

    if response.command_id != EEPROM_WRITE_COMMAND:
        raise ValueError(
            f"Unexpected EEPROM write response command: 0x{response.command_id:02X}"
        )

    if len(response.payload) != 14:
        raise ValueError(
            f"Invalid EEPROM write response payload length: {len(response.payload)}"
        )

    return EepromWriteResponse(
        status=response.payload[0],
        uninterpreted_payload=response.payload[1:],
        checksum=response.checksum,
        vendor_response=response,
    )


class EepromWriteAttemptOutcome(str, Enum):
    """Outcome of one host-level EEPROM write attempt, without device I/O."""

    FEATURE_SET_FAILED = "feature-set-failed"
    ACK_TIMEOUT = "ack-timeout"
    ACK_REJECTED = "ack-rejected"
    ACKNOWLEDGED = "acknowledged"


class EepromWriteChunkDisposition(str, Enum):
    """What the original Windows writer does after an attempt sequence."""

    RETRY_PENDING = "retry-pending"
    ACKNOWLEDGED = "acknowledged"
    ACK_RETRIES_EXHAUSTED_CONTINUE = "ack-retries-exhausted-continue"
    FEATURE_SET_FAILED_ABORT = "feature-set-failed-abort"


@dataclass(frozen=True, slots=True)
class EepromWriteAttempt:
    """Offline record of one Feature SET plus its matching ACK outcome.

    ``feature_set_succeeded`` records the result of the lower-level helper
    after its own internal send retries. A successful Feature SET may still
    have no ACK or a non-zero ACK status. This model never sends HID reports.
    """

    feature_set_succeeded: bool
    response: EepromWriteResponse | None = None

    def __post_init__(self) -> None:
        if type(self.feature_set_succeeded) is not bool:
            raise TypeError("feature_set_succeeded must be a bool")
        if self.response is not None and not isinstance(
            self.response, EepromWriteResponse
        ):
            raise TypeError("response must be an EepromWriteResponse or None")
        if not self.feature_set_succeeded and self.response is not None:
            raise ValueError("a failed Feature SET cannot have a write ACK")

    @property
    def outcome(self) -> EepromWriteAttemptOutcome:
        """Classify this one attempt without inferring EEPROM contents."""
        if not self.feature_set_succeeded:
            return EepromWriteAttemptOutcome.FEATURE_SET_FAILED
        if self.response is None:
            return EepromWriteAttemptOutcome.ACK_TIMEOUT
        if not self.response.succeeded:
            return EepromWriteAttemptOutcome.ACK_REJECTED
        return EepromWriteAttemptOutcome.ACKNOWLEDGED


@dataclass(frozen=True, slots=True)
class EepromWriteChunkAssessment:
    """Interpret a recorded sequence using the recovered legacy retry policy.

    ``ack_attempt_limit`` is the number of outer attempts governed by
    ``[OPT].Retry`` (3 with the supplied driver's default configuration).
    It is distinct from the up-to-three Feature SET retries inside
    ``0x0044F930``. This assessment is an offline diagnostic, not a writer.
    """

    request: EepromWriteRequest
    attempts: tuple[EepromWriteAttempt, ...]
    ack_attempt_limit: int = 3

    def __post_init__(self) -> None:
        if not isinstance(self.request, EepromWriteRequest):
            raise TypeError("request must be an EepromWriteRequest")
        try:
            immutable_attempts = tuple(self.attempts)
        except TypeError as exc:
            raise TypeError("attempts must be a sequence of EepromWriteAttempt") from exc
        if not immutable_attempts:
            raise ValueError("at least one write attempt is required")
        if any(not isinstance(item, EepromWriteAttempt) for item in immutable_attempts):
            raise TypeError("all attempts must be EepromWriteAttempt values")
        object.__setattr__(self, "attempts", immutable_attempts)

        if (
            isinstance(self.ack_attempt_limit, bool)
            or not isinstance(self.ack_attempt_limit, int)
        ):
            raise TypeError("ack_attempt_limit must be an integer")
        if self.ack_attempt_limit < 1:
            raise ValueError("ack_attempt_limit must be positive")
        if len(immutable_attempts) > self.ack_attempt_limit:
            raise ValueError("attempt sequence exceeds ack_attempt_limit")

        terminal = {
            EepromWriteAttemptOutcome.FEATURE_SET_FAILED,
            EepromWriteAttemptOutcome.ACKNOWLEDGED,
        }
        if any(item.outcome in terminal for item in immutable_attempts[:-1]):
            raise ValueError("attempts cannot continue after a terminal outcome")

    @property
    def disposition(self) -> EepromWriteChunkDisposition:
        """Return the recovered legacy control-flow outcome for this chunk."""
        last = self.attempts[-1].outcome
        if last is EepromWriteAttemptOutcome.FEATURE_SET_FAILED:
            return EepromWriteChunkDisposition.FEATURE_SET_FAILED_ABORT
        if last is EepromWriteAttemptOutcome.ACKNOWLEDGED:
            return EepromWriteChunkDisposition.ACKNOWLEDGED
        if len(self.attempts) >= self.ack_attempt_limit:
            return EepromWriteChunkDisposition.ACK_RETRIES_EXHAUSTED_CONTINUE
        return EepromWriteChunkDisposition.RETRY_PENDING

    @property
    def requires_readback(self) -> bool:
        """ACK state never substitutes for an independent EEPROM read-back."""
        return True


@dataclass(frozen=True, slots=True)
class EepromReadResponse:
    """Decoded 17-byte response to an EEPROM read command.

    The Windows driver's ReadEEPROM helper matches command 0x08, checks
    status byte 0, and copies exactly the requested number of bytes starting
    at full Input Report offset 6. The address and length echo are exposed
    for defensive correlation with the request.
    """

    status: int
    address: int
    length: int
    data: bytes
    padding: bytes
    checksum: int
    vendor_response: VendorResponse

    @property
    def succeeded(self) -> bool:
        """Whether the driver-defined EEPROM status byte is zero."""
        return self.status == 0


def parse_eeprom_read_response(
    report: bytes,
    *,
    request: EepromReadRequest | None = None,
) -> EepromReadResponse:
    """Parse an EEPROM Read (0x08) Input Report without performing I/O.

    Full 17-byte report layout, based on ReadEEPROM (0x0044F060) and the
    response queue copier (0x0044DE10):

        0      Input Report ID (0x09)
        1      command ID (0x08)
        2      status (0 means success in the driver)
        3..4   echoed EEPROM address, big-endian
        5      echoed requested length
        6..    data, followed by unused/padding bytes and checksum

    The generic vendor response parser validates the observed trailing
    checksum. If `request` is supplied, the echoed address and length must
    match it exactly.
    """
    response = parse_vendor_response(report)

    if response.command_id != EEPROM_READ_COMMAND:
        raise ValueError(
            f"Unexpected EEPROM response command: 0x{response.command_id:02X}"
        )

    if len(response.payload) != 14:
        raise ValueError(
            f"Invalid EEPROM response payload length: {len(response.payload)}"
        )

    status = response.payload[0]
    address = int.from_bytes(response.payload[1:3], "big")
    length = response.payload[3]

    if not 1 <= length <= MAX_KNOWN_READ_CHUNK:
        raise ValueError(
            f"Invalid EEPROM response length: {length}"
        )

    data_end = 4 + length
    data = response.payload[4:data_end]
    padding = response.payload[data_end:]

    if len(data) != length:
        raise ValueError(
            f"Truncated EEPROM data: received {len(data)}, expected {length}"
        )

    if request is not None:
        if address != request.address:
            raise ValueError(
                f"EEPROM response address mismatch: 0x{address:04X} != "
                f"0x{request.address:04X}"
            )
        if length != request.length:
            raise ValueError(
                f"EEPROM response length mismatch: {length} != {request.length}"
            )

    return EepromReadResponse(
        status=status,
        address=address,
        length=length,
        data=data,
        padding=padding,
        checksum=response.checksum,
        vendor_response=response,
    )


@dataclass(frozen=True, slots=True)
class EepromWriteReadbackComparison:
    """Offline comparison of requested EEPROM bytes against a read response."""

    address: int
    expected: bytes
    actual: bytes

    @property
    def matches(self) -> bool:
        """Whether the complete requested byte range matches the read-back."""
        return self.expected == self.actual

    @property
    def first_mismatch_address(self) -> int | None:
        """EEPROM address of the first differing byte, or None on a match."""
        for offset in range(min(len(self.expected), len(self.actual))):
            if self.expected[offset] != self.actual[offset]:
                return self.address + offset
        if len(self.expected) != len(self.actual):
            return self.address + min(len(self.expected), len(self.actual))
        return None


def collect_eeprom_readback_range(
    address: int,
    length: int,
    response: EepromReadResponse | Sequence[EepromReadResponse],
) -> bytes:
    """Collect an exact EEPROM address range from independent read responses.

    Responses may cover a larger range or arrive with overlapping coverage.
    Every requested byte must be present, overlapping values must agree, and
    any response covering the requested range must be a successful, correlated
    EEPROM Read (0x08) Input Report. Unrelated valid responses are ignored.

    This is an offline data assembler; it does not request or perform I/O.
    """
    if isinstance(address, bool) or not isinstance(address, int):
        raise TypeError("EEPROM read-back address must be an integer")
    if not 0 <= address <= 0xFFFF:
        raise ValueError("EEPROM read-back address is outside 0x0000..0xFFFF")
    if isinstance(length, bool) or not isinstance(length, int):
        raise TypeError("EEPROM read-back length must be an integer")
    if length <= 0 or address + length > 0x10000:
        raise ValueError("EEPROM read-back range is invalid")

    if isinstance(response, EepromReadResponse):
        responses = (response,)
    else:
        try:
            responses = tuple(response)
        except TypeError as exc:
            raise TypeError(
                "response must be an EepromReadResponse or a sequence of them"
            ) from exc
    if not responses:
        raise ValueError("at least one EEPROM read-back response is required")

    expected_end = address + length
    actual = bytearray(length)
    covered = bytearray(length)

    for item in responses:
        if not isinstance(item, EepromReadResponse):
            raise TypeError("all read-back items must be EepromReadResponse values")
        if isinstance(item.address, bool) or not isinstance(item.address, int):
            raise ValueError("EEPROM read-back address is invalid")
        if isinstance(item.length, bool) or not isinstance(item.length, int):
            raise ValueError("EEPROM read-back length is invalid")
        if not 1 <= item.length <= MAX_KNOWN_READ_CHUNK:
            raise ValueError("EEPROM read-back has an invalid declared length")
        if item.address < 0 or item.address + item.length > 0x10000:
            raise ValueError("EEPROM read-back address range is invalid")
        if len(item.data) != item.length:
            raise ValueError(
                "EEPROM read-back data length does not match its declared length"
            )
        vendor = item.vendor_response
        if not isinstance(vendor, VendorResponse):
            raise TypeError("read-back vendor_response must be a VendorResponse")
        if vendor.report_id != 0x09:
            raise ValueError("Unexpected EEPROM read-back Input Report ID")
        if vendor.command_id != EEPROM_READ_COMMAND:
            raise ValueError("Unexpected EEPROM read-back response command")
        if len(vendor.payload) != 14:
            raise ValueError("Invalid EEPROM read-back response payload length")
        if (
            vendor.payload[0] != item.status
            or int.from_bytes(vendor.payload[1:3], "big") != item.address
            or vendor.payload[3] != item.length
            or vendor.payload[4:4 + item.length] != item.data
        ):
            raise ValueError("EEPROM read-back fields do not match the vendor response")
        vendor_bytes = bytes((vendor.report_id, vendor.command_id)) + vendor.payload
        if vendor.checksum != calculate_checksum(vendor_bytes):
            raise ValueError("Invalid EEPROM read-back response checksum")

        overlap_start = max(address, item.address)
        overlap_end = min(expected_end, item.address + item.length)
        if overlap_start >= overlap_end:
            continue

        if not item.succeeded:
            raise ValueError(
                f"EEPROM read-back failed with status 0x{item.status:02X}"
            )

        for current_address in range(overlap_start, overlap_end):
            output_offset = current_address - address
            input_offset = current_address - item.address
            value = item.data[input_offset]
            if covered[output_offset] and actual[output_offset] != value:
                raise ValueError(
                    "conflicting EEPROM read-back data at "
                    f"0x{current_address:04X}"
                )
            actual[output_offset] = value
            covered[output_offset] = 1

    if not all(covered):
        first_missing = covered.index(0)
        missing_address = address + first_missing
        raise ValueError(
            "EEPROM read-back does not cover requested range "
            f"0x{address:04X}..0x{expected_end - 1:04X}; "
            f"first missing address is 0x{missing_address:04X}"
        )

    return bytes(actual)


def compare_eeprom_write_readback(
    request: EepromWriteRequest,
    response: EepromReadResponse | Sequence[EepromReadResponse],
) -> EepromWriteReadbackComparison:
    """Compare a write chunk with one or more successful EEPROM read responses.

    Read-back responses are assembled by their EEPROM addresses. This supports
    the canonical profile plan, where Main RGB bytes at ``0x00A0..0x00A6`` span
    requests ``0x009C + 10`` and ``0x00A6 + 2``. Unrelated valid responses are
    ignored; overlapping responses must agree byte-for-byte.

    This is a pure offline verifier. It does not send the write, request a
    read, or infer success from a Write ACK. Every byte in the write range must
    be independently covered by successful read data.
    """
    if not isinstance(request, EepromWriteRequest):
        raise TypeError("request must be an EepromWriteRequest")

    try:
        actual = collect_eeprom_readback_range(
            request.address,
            request.length,
            response,
        )
    except ValueError as exc:
        message = str(exc)
        if "does not cover requested range" in message:
            raise ValueError(
                message.replace("does not cover requested range", "does not cover write range")
            ) from exc
        raise
    return EepromWriteReadbackComparison(
        address=request.address,
        expected=request.data,
        actual=actual,
    )

