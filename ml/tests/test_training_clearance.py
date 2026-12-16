"""Tests for the fail-closed training clearance gate."""
from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from ml.training_clearance import TrainingClearanceError, require_training_clearance


class TrainingClearanceTests(unittest.TestCase):
    def setUp(self) -> None:
        self.classes = ["crop_healthy", "crop_disease"]
        self.payload = {
            "schema_version": 1,
            "decision": "APPROVED_FOR_TRAINING",
            "dataset_sha256": "a" * 64,
            "approved_classes": self.classes,
            "permitted_uses": ["research_training"],
            "evidence": ["rights-holder permission record REF-001"],
            "reviewed_by": "independent-reviewer-id",
            "reviewed_at": "2026-12-16",
        }

    def write_record(self, directory: str) -> Path:
        path = Path(directory) / "clearance.json"
        path.write_text(json.dumps(self.payload), encoding="utf-8")
        return path

    def test_accepts_exact_dataset_and_class_scope(self):
        with tempfile.TemporaryDirectory() as directory:
            path = self.write_record(directory)
            result = require_training_clearance(path, "a" * 64, self.classes)
        self.assertEqual(result["decision"], "APPROVED_FOR_TRAINING")

    def test_rejects_pending_decision(self):
        self.payload["decision"] = "PENDING_LEGAL_REVIEW"
        with tempfile.TemporaryDirectory() as directory:
            path = self.write_record(directory)
            with self.assertRaisesRegex(TrainingClearanceError, "not APPROVED"):
                require_training_clearance(path, "a" * 64, self.classes)

    def test_rejects_dataset_hash_or_class_mismatch(self):
        with tempfile.TemporaryDirectory() as directory:
            path = self.write_record(directory)
            with self.assertRaisesRegex(TrainingClearanceError, "does not match"):
                require_training_clearance(path, "b" * 64, self.classes)
            with self.assertRaisesRegex(TrainingClearanceError, "approved_classes"):
                require_training_clearance(path, "a" * 64, ["crop_healthy"])

    def test_rejects_missing_evidence_or_research_permission(self):
        self.payload["evidence"] = []
        with tempfile.TemporaryDirectory() as directory:
            path = self.write_record(directory)
            with self.assertRaisesRegex(TrainingClearanceError, "evidence references"):
                require_training_clearance(path, "a" * 64, self.classes)
            self.payload["evidence"] = ["REF-001"]
            self.payload["permitted_uses"] = ["app_demo"]
            path.write_text(json.dumps(self.payload), encoding="utf-8")
            with self.assertRaisesRegex(TrainingClearanceError, "research_training"):
                require_training_clearance(path, "a" * 64, self.classes)


if __name__ == "__main__":
    unittest.main()
