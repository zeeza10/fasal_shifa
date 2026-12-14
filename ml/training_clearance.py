"""Fail-closed evidence gate for model-training dataset clearance."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Sequence


class TrainingClearanceError(ValueError):
    """Raised when a dataset lacks explicit training clearance evidence."""


def require_training_clearance(
    clearance_path: Path,
    dataset_sha256: str,
    class_names: Sequence[str],
) -> dict[str, Any]:
    """Require a reviewed approval record matching this exact dataset and classes.

    This is a workflow guard, not legal verification. A human reviewer must
    establish that the evidence and approval are authentic and in scope.
    """
    try:
        payload = json.loads(clearance_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        raise TrainingClearanceError(
            f"Cannot read dataset clearance record: {error}"
        ) from error

    if not isinstance(payload, dict) or payload.get("schema_version") != 1:
        raise TrainingClearanceError(
            "Clearance record must be a JSON object with schema_version 1."
        )
    if payload.get("decision") != "APPROVED_FOR_TRAINING":
        raise TrainingClearanceError(
            "Dataset is not APPROVED_FOR_TRAINING; training is blocked."
        )
    if payload.get("dataset_sha256") != dataset_sha256:
        raise TrainingClearanceError(
            "Clearance record dataset_sha256 does not match the validated dataset."
        )
    approved_classes = payload.get("approved_classes")
    if (
        not isinstance(approved_classes, list)
        or any(not isinstance(name, str) for name in approved_classes)
        or set(approved_classes) != set(class_names)
        or len(approved_classes) != len(class_names)
    ):
        raise TrainingClearanceError(
            "Clearance record approved_classes must exactly match training classes."
        )
    permitted_uses = payload.get("permitted_uses")
    if not isinstance(permitted_uses, list) or "research_training" not in permitted_uses:
        raise TrainingClearanceError(
            "Clearance record does not explicitly permit research_training."
        )
    evidence = payload.get("evidence")
    if not isinstance(evidence, list) or not evidence or any(
        not isinstance(item, str) or not item.strip() for item in evidence
    ):
        raise TrainingClearanceError(
            "Clearance record must include non-empty evidence references."
        )
    reviewer = payload.get("reviewed_by")
    reviewed_at = payload.get("reviewed_at")
    if not isinstance(reviewer, str) or not reviewer.strip() or not isinstance(
        reviewed_at, str
    ) or not reviewed_at.strip():
        raise TrainingClearanceError(
            "Clearance record must identify the reviewer and review date."
        )
    return payload
