"""Shared Input Report dispatch helpers for typed protocol readers."""

from __future__ import annotations

from contextlib import nullcontext
from functools import wraps
from math import isfinite
from time import monotonic
from typing import Callable


DEFAULT_MAX_UNRELATED_INPUT_REPORTS = 256


class InputReportDispatchError(RuntimeError):
    """The transport could not safely dispatch an Input Report stream.

    Reports are never silently dropped by :class:`HidrawTransport` when its
    bounded pending queue fills or an operation observes too many unrelated
    reports.
    """


def read_correlated_input_report(
    transport: object,
    report_id: int,
    command_id: int,
    *,
    timeout: float = 1.0,
    max_length: int = 64,
    max_unrelated_reports: int = DEFAULT_MAX_UNRELATED_INPUT_REPORTS,
    consume_unmatched: Callable[[bytes], bool] | None = None,
) -> bytes | None:
    """Read an Input Report matching a report/command pair.

    Production ``HidrawTransport`` instances expose ``read_input_report_for``;
    that method owns the bounded FIFO and retains unmatched reports for other
    typed readers. Older transport doubles may expose only ``read_input_report``.
    For those legacy doubles this helper preserves the previous filtering
    behavior, where unrelated reports are ignored (or explicitly consumed).

    This function never transmits a request.
    """
    for value, name in ((report_id, "report_id"), (command_id, "command_id")):
        if isinstance(value, bool) or not isinstance(value, int) or not 0 <= value <= 0xFF:
            raise ValueError(f"{name} must be an integer in range 0..255")
    if not isinstance(timeout, (int, float)) or not isfinite(timeout) or timeout < 0:
        raise ValueError("Timeout must be finite and non-negative")
    if isinstance(max_length, bool) or not isinstance(max_length, int) or max_length < 1:
        raise ValueError("max_length must be a positive integer")
    if (
        isinstance(max_unrelated_reports, bool)
        or not isinstance(max_unrelated_reports, int)
        or max_unrelated_reports < 1
    ):
        raise ValueError("max_unrelated_reports must be a positive integer")
    if consume_unmatched is not None and not callable(consume_unmatched):
        raise TypeError("consume_unmatched must be callable or None")

    targeted_reader = getattr(transport, "read_input_report_for", None)
    if callable(targeted_reader):
        return targeted_reader(
            report_id,
            command_id,
            timeout=timeout,
            max_length=max_length,
            max_unrelated_reports=max_unrelated_reports,
            consume_unmatched=consume_unmatched,
        )

    legacy_reader = getattr(transport, "read_input_report", None)
    if not callable(legacy_reader):
        raise TypeError("transport must provide read_input_report_for or read_input_report")

    deadline = monotonic() + timeout
    unrelated = 0
    while True:
        remaining = deadline - monotonic()
        if remaining <= 0:
            return None

        report = legacy_reader(timeout=remaining, max_length=max_length)
        if report is None:
            continue
        report = bytes(report)
        if len(report) >= 2 and report[0] == report_id and report[1] == command_id:
            return report

        unrelated += 1
        consumed = consume_unmatched(report) if consume_unmatched is not None else False
        if type(consumed) is not bool:
            raise TypeError("consume_unmatched must return bool")
        if unrelated > max_unrelated_reports:
            raise InputReportDispatchError(
                "Too many unrelated HID reports while waiting for "
                f"report 0x{report_id:02X}/command 0x{command_id:02X}"
            )




def transport_protocol_session(transport: object):
    """Return the transport's exclusive protocol session, or a no-op context.

    Real HidrawTransport instances provide a re-entrant lock. Small legacy
    test doubles remain supported, but they do not gain cross-thread safety.
    """
    factory = getattr(transport, "protocol_session", None)
    return factory() if callable(factory) else nullcontext()


def serialized_transport_method(method):
    """Hold ``self.transport``'s protocol session for the entire method."""
    @wraps(method)
    def wrapped(self, *args, **kwargs):
        with transport_protocol_session(self.transport):
            return method(self, *args, **kwargs)
    return wrapped


def serialized_transport_function(function):
    """Hold the first ``transport`` argument's session for the whole call."""
    @wraps(function)
    def wrapped(transport, *args, **kwargs):
        with transport_protocol_session(transport):
            return function(transport, *args, **kwargs)
    return wrapped
