import json
import tempfile
import unittest
from pathlib import Path

from ml.training_clearance import (
    TrainingClearanceError,
    require_training_clearance,
)


class TrainingClearanceTests(unittest.TestCase):
    def setUp(self) -> None:
        self.payload = {
            "schema_version": 1,
            "decision": "APPROVED_FOR_TRAINING",
            "dataset_sha256": "abc123",
            "approved_classes": ["plant", "non_plant"],
            "permitted_uses": ["research_training"],
            "evidence": ["reviewed-source-record.md"],
            "reviewed_by": "qualified-human-reviewer",
            "reviewed_at": "2026-12-16",
        }

    def _write_payload(self, directory: str, payload: dict) -> Path:
        path = Path(directory) / "clearance.json"
        path.write_text(json.dumps(payload), encoding="utf-8")
        return path

    def test_accepts_exact_approved_dataset_and_classes(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            path = self._write_payload(directory, self.payload)
            result = require_training_clearance(
                path, "abc123", ["plant", "non_plant"]
            )

        self.assertEqual(result["decision"], "APPROVED_FOR_TRAINING")

    def test_rejects_blocked_decision(self) -> None:
        payload = {**self.payload, "decision": "BLOCKED_NO_LICENSE"}
        with tempfile.TemporaryDirectory() as directory:
            path = self._write_payload(directory, payload)
            with self.assertRaisesRegex(
                TrainingClearanceError, "not APPROVED_FOR_TRAINING"
            ):
                require_training_clearance(path, "abc123", ["plant", "non_plant"])

    def test_rejects_dataset_hash_mismatch(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            path = self._write_payload(directory, self.payload)
            with self.assertRaisesRegex(TrainingClearanceError, "does not match"):
                require_training_clearance(
                    path, "different-hash", ["plant", "non_plant"]
                )

    def test_rejects_class_set_mismatch(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            path = self._write_payload(directory, self.payload)
            with self.assertRaisesRegex(TrainingClearanceError, "approved_classes"):
                require_training_clearance(path, "abc123", ["plant", "other"])

    def test_rejects_missing_evidence(self) -> None:
        payload = {**self.payload, "evidence": []}
        with tempfile.TemporaryDirectory() as directory:
            path = self._write_payload(directory, payload)
            with self.assertRaisesRegex(TrainingClearanceError, "evidence"):
                require_training_clearance(path, "abc123", ["plant", "non_plant"])


if __name__ == "__main__":
    unittest.main()
