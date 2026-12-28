"""Offline Main RGB transaction coordinator.

This module models the ordering and outcome of a Main RGB write transaction.
It deliberately contains no HID transport calls and cannot send reports. A
caller records the result of each external operation, then supplies parsed
read-back responses for independent verification.

A write is attempted at most once per coordinator instance. In particular,
an ACK timeout, a rejected ACK, or a Feature SET error never triggers an
automatic write retry: all such outcomes require read-back first.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum
from typing import Sequence

from phantom_control.protocol.eeprom import EepromReadResponse, EepromWriteResponse
from phantom_control.protocol.lighting_draft import (
    MainRgbReadbackAssessment,
    MainRgbReadModifyWritePlan,
)


class MainRgbTransactionState(str, Enum):
    """States of one offline-coordinated Main RGB transaction."""

    PREFLIGHT = "preflight"
    READY = "ready"
    FEATURE_SET_PENDING = "feature-set-pending"
    ACK_WAIT = "ack-wait"
    READBACK_REQUIRED = "readback-required"
    READBACK = "readback"
    VERIFIED = "verified"
    FAILED = "failed"
    INDETERMINATE = "indeterminate"


class MainRgbAckOutcome(str, Enum):
    """Host/ACK outcome; never a substitute for EEPROM read-back."""

    NOT_ATTEMPTED = "not-attempted"
    FEATURE_SET_FAILED = "feature-set-failed"
    ACK_TIMEOUT = "ack-timeout"
    ACK_INVALID = "ack-invalid"
    ACK_UNAVAILABLE = "ack-unavailable"
    ACK_REJECTED = "ack-rejected"
    ACKNOWLEDGED = "acknowledged"


_TERMINAL_STATES = frozenset((
    MainRgbTransactionState.VERIFIED,
    MainRgbTransactionState.FAILED,
    MainRgbTransactionState.INDETERMINATE,
))


@dataclass(slots=True)
class MainRgbTransactionCoordinator:
    """Guard the lifecycle of one Main RGB write and its independent read-back.

    The plan must already have been built from a checksum-valid pre-write
    ``MainRgbProfile``. ``complete_preflight`` reconstructs the immutable plan
    to re-run its structural checks before the transaction can become READY.

    This class is intentionally an event-driven model, not a transport. The
    caller is responsible for performing any external operation and recording
    its result with the corresponding method. No method opens a device, sends
    a Feature Report, waits for an ACK, or issues EEPROM reads.
    """

    plan: MainRgbReadModifyWritePlan
    state: MainRgbTransactionState = field(
        default=MainRgbTransactionState.PREFLIGHT,
        init=False,
    )
    ack_outcome: MainRgbAckOutcome = field(
        default=MainRgbAckOutcome.NOT_ATTEMPTED,
        init=False,
    )
    feature_set_succeeded: bool | None = field(default=None, init=False)
    ack_response: EepromWriteResponse | None = field(default=None, init=False)
    readback_assessment: MainRgbReadbackAssessment | None = field(
        default=None,
        init=False,
    )
    error: str | None = field(default=None, init=False)
    feature_set_attempts: int = field(default=0, init=False)
    _history: list[MainRgbTransactionState] = field(
        default_factory=lambda: [MainRgbTransactionState.PREFLIGHT],
        init=False,
        repr=False,
    )

    def __post_init__(self) -> None:
        if not isinstance(self.plan, MainRgbReadModifyWritePlan):
            raise TypeError("plan must be a MainRgbReadModifyWritePlan")

    @property
    def history(self) -> tuple[MainRgbTransactionState, ...]:
        """Immutable state history, useful for diagnostics and UI rendering."""
        return tuple(self._history)

    @property
    def terminal(self) -> bool:
        """Whether the transaction has reached a final classification."""
        return self.state in _TERMINAL_STATES

    @property
    def write_retry_allowed(self) -> bool:
        """Automatic or manual write retry is forbidden in this transaction."""
        return False

    def _require_state(self, expected: MainRgbTransactionState) -> None:
        if self.state is not expected:
            raise RuntimeError(
                f"invalid Main RGB transaction state: {self.state.value}; "
                f"expected {expected.value}"
            )

    def _transition(self, state: MainRgbTransactionState) -> None:
        self.state = state
        self._history.append(state)

    def complete_preflight(self) -> None:
        """Revalidate the plan structure and move PREFLIGHT to READY."""
        self._require_state(MainRgbTransactionState.PREFLIGHT)
        # Reconstructing the frozen plan re-runs its validation, including
        # seven-byte write bounds, preserved A7, profile checksum and read
        # coverage. This remains entirely offline.
        validated = MainRgbReadModifyWritePlan(
            current_profile=self.plan.current_profile,
            write_request=self.plan.write_request,
            expected_profile=self.plan.expected_profile,
            readback_requests=self.plan.readback_requests,
        )
        self.plan = validated
        self._transition(MainRgbTransactionState.READY)

    def start_feature_set(self) -> None:
        """Record that the caller is about to perform the single Feature SET."""
        # A terminal transaction must report its invalid state even though a
        # Feature SET was already attempted. During a non-terminal transaction,
        # however, a second call is rejected by the one-shot guard first.
        if self.state in _TERMINAL_STATES:
            self._require_state(MainRgbTransactionState.READY)
        if self.feature_set_attempts != 0:
            raise RuntimeError(
                "Main RGB write may be attempted only once per transaction"
            )
        self._require_state(MainRgbTransactionState.READY)
        self.feature_set_attempts = 1
        self._transition(MainRgbTransactionState.FEATURE_SET_PENDING)

    def record_feature_set(self, succeeded: bool) -> None:
        """Record the host Feature SET result; failure still requires read-back.

        A host-side error does not prove that the device did not receive the
        report. Therefore a failed Feature SET is treated conservatively as an
        uncertain delivery outcome, not as permission to resend the write.
        """
        self._require_state(MainRgbTransactionState.FEATURE_SET_PENDING)
        if type(succeeded) is not bool:
            raise TypeError("succeeded must be a bool")
        self.feature_set_succeeded = succeeded
        if succeeded:
            self._transition(MainRgbTransactionState.ACK_WAIT)
            return

        self.ack_outcome = MainRgbAckOutcome.FEATURE_SET_FAILED
        self.error = (
            "Feature SET reported failure; delivery is uncertain and an "
            "independent EEPROM read-back is required"
        )
        self._transition(MainRgbTransactionState.READBACK_REQUIRED)

    def record_ack(self, response: EepromWriteResponse | None) -> None:
        """Record a parsed ACK, or ``None`` for an ACK timeout.

        Every ACK outcome transitions to READBACK_REQUIRED. A successful ACK
        does not establish EEPROM contents; a rejected ACK does not authorize
        a retry before inspecting the actual profile.
        """
        self._require_state(MainRgbTransactionState.ACK_WAIT)
        if response is None:
            self.ack_response = None
            self.ack_outcome = MainRgbAckOutcome.ACK_TIMEOUT
        else:
            if not isinstance(response, EepromWriteResponse):
                raise TypeError("response must be EepromWriteResponse or None")
            self.ack_response = response
            self.ack_outcome = (
                MainRgbAckOutcome.ACKNOWLEDGED
                if response.succeeded
                else MainRgbAckOutcome.ACK_REJECTED
            )
        self._transition(MainRgbTransactionState.READBACK_REQUIRED)

    def record_ack_invalid(self, reason: str) -> None:
        """Record a correlated but malformed ACK; read-back is still required."""
        self._require_state(MainRgbTransactionState.ACK_WAIT)
        if not isinstance(reason, str) or not reason.strip():
            raise ValueError("reason must be a non-empty string")
        self.ack_response = None
        self.ack_outcome = MainRgbAckOutcome.ACK_INVALID
        self.error = reason.strip()
        self._transition(MainRgbTransactionState.READBACK_REQUIRED)

    def record_ack_unavailable(self, reason: str) -> None:
        """Record an ACK dispatch/read error without authorizing a write retry."""
        self._require_state(MainRgbTransactionState.ACK_WAIT)
        if not isinstance(reason, str) or not reason.strip():
            raise ValueError("reason must be a non-empty string")
        self.ack_response = None
        self.ack_outcome = MainRgbAckOutcome.ACK_UNAVAILABLE
        self.error = reason.strip()
        self._transition(MainRgbTransactionState.READBACK_REQUIRED)

    def start_readback(self) -> None:
        """Record that the caller is starting the independent EEPROM read."""
        self._require_state(MainRgbTransactionState.READBACK_REQUIRED)
        self._transition(MainRgbTransactionState.READBACK)

    def complete_readback(
        self,
        responses: EepromReadResponse | Sequence[EepromReadResponse],
    ) -> MainRgbReadbackAssessment | None:
        """Assess parsed read responses and classify the transaction.

        A complete, valid eight-byte read-back that differs from the expected
        profile is FAILED. Missing, malformed, rejected or otherwise unusable
        read-back is INDETERMINATE because the final device state is unknown.
        """
        self._require_state(MainRgbTransactionState.READBACK)
        try:
            assessment = self.plan.assess_readback(responses)
        except (TypeError, ValueError) as exc:
            self.error = f"EEPROM read-back could not be verified: {exc}"
            self._transition(MainRgbTransactionState.INDETERMINATE)
            return None

        self.readback_assessment = assessment
        if assessment.verified:
            self.error = None
            self._transition(MainRgbTransactionState.VERIFIED)
            return assessment

        mismatch = assessment.first_mismatch_address
        if mismatch is not None:
            self.error = f"EEPROM read-back differs from expected profile at 0x{mismatch:04X}"
        elif not assessment.checksum_valid:
            self.error = "EEPROM read-back Main RGB checksum is invalid"
        elif not assessment.reserved_byte_preserved:
            self.error = "EEPROM reserved byte 0x00A7 was not preserved"
        else:
            self.error = "EEPROM read-back does not match the expected Main RGB profile"
        self._transition(MainRgbTransactionState.FAILED)
        return assessment

    def mark_readback_unavailable(self, reason: str) -> None:
        """Finish as INDETERMINATE when independent read-back cannot be obtained."""
        self._require_state(MainRgbTransactionState.READBACK)
        if not isinstance(reason, str) or not reason.strip():
            raise ValueError("reason must be a non-empty string")
        self.error = reason.strip()
        self._transition(MainRgbTransactionState.INDETERMINATE)

    def reject_preflight(self, reason: str) -> None:
        """Record a pre-write validation failure without attempting a write."""
        self._require_state(MainRgbTransactionState.PREFLIGHT)
        if not isinstance(reason, str) or not reason.strip():
            raise ValueError("reason must be a non-empty string")
        self.error = reason.strip()
        self._transition(MainRgbTransactionState.FAILED)


__all__ = [
    "MainRgbAckOutcome",
    "MainRgbTransactionCoordinator",
    "MainRgbTransactionState",
]
