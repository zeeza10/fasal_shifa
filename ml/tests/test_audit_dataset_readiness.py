"""Tests for the private dataset readiness audit (standard library only)."""
from __future__ import annotations

import csv
import hashlib
import tempfile
import unittest
from pathlib import Path

from ml.audit_dataset_readiness import REQUIRED_COLUMNS if False else audit


COLUMNS = [
    "image_id", "relative_path", "sha256", "image_kind", "crop",
    "disease_or_condition_label", "label_status", "rights_status",
    "consent_status", "allowed_use_training", "split_group_id",
]


class DatasetReadinessAuditTests(unittest.TestCase):
    def _fixture(self, root: Path, row_count: int = 3):
        image_root = root / "images"
        image_root.mkdir()
        csv_path = root / "annotations.csv"
        rows = []
        for index in range(row_count):
            name = f"leaf-{index}.jpg"
            data = f"unique image bytes {index}".encode()
            (image_root / name).write_bytes(data)
            rows.append({
                "image_id": f"IMG-{index}",
                "relative_path": name,
                "sha256": hashlib.sha256(data).hexdigest(),
                "image_kind": "plant_leaf",
                "crop": "sugarcane",
                "disease_or_condition_label": "healthy",
                "label_status": "unreviewed",
                "rights_status": "pending_review",
                "consent_status": "pending",
                "allowed_use_training": "unknown",
                "split_group_id": f"farm-{index}",
            })
        with csv_path.open("w", newline="", encoding="utf-8") as handle:
            writer = csv.DictWriter(handle, fieldnames=COLUMNS)
            writer.writeheader()
            writer.writerows(rows)
        return csv_path, image_root

    def test_reports_counts_and_requires_human_review(self):
        with tempfile.TemporaryDirectory() as tmp:
            csv_path, image_root = self._fixture(Path(tmp))
            result = audit(csv_path, image_root, min_images_per_class=3, min_groups_per_class=3, decode_images=False)
            self.assertEqual(result["counts"]["annotation_rows"], 3)
            self.assertEqual(result["classes"]["sugarcane::healthy"]["independent_group_count"], 3)
            self.assertTrue(result["human_release_review_required"])
            self.assertFalse(result["training_authorized"])

    def test_detects_missing_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            csv_path, image_root = self._fixture(Path(tmp))
            (image_root / "leaf-0.jpg").unlink()
            result = audit(csv_path, image_root, decode_images=False)
            self.assertEqual(result["counts"]["missing_files"], 1)
            self.assertFalse(result["technical_checks_passed"])

    def test_detects_hash_mismatch(self):
        with tempfile.TemporaryDirectory() as tmp:
            csv_path, image_root = self._fixture(Path(tmp))
            (image_root / "leaf-0.jpg").write_bytes(b"changed bytes")
            result = audit(csv_path, image_root, decode_images=False)
            self.assertEqual(result["counts"]["hash_mismatches"], 1)

    def test_detects_duplicate_image_bytes(self):
        with tempfile.TemporaryDirectory() as tmp:
            csv_path, image_root = self._fixture(Path(tmp))
            duplicate = b"unique image bytes 0"
            (image_root / "copy.jpg").write_bytes(duplicate)
            rows = list(csv.DictReader(csv_path.open(encoding="utf-8")))
            rows.append({
                **rows[0],
                "image_id": "IMG-COPY",
                "relative_path": "copy.jpg",
            })
            with csv_path.open("w", newline="", encoding="utf-8") as handle:
                writer = csv.DictWriter(handle, fieldnames=COLUMNS)
                writer.writeheader()
                writer.writerows(rows)
            result = audit(csv_path, image_root, decode_images=False)
            self.assertGreaterEqual(result["counts"]["duplicate_hashes"], 1)

    def test_class_below_minimum_is_not_technically_ready(self):
        with tempfile.TemporaryDirectory() as tmp:
            csv_path, image_root = self._fixture(Path(tmp))
            result = audit(csv_path, image_root, min_images_per_class=10, decode_images=False)
            self.assertFalse(result["technical_checks_passed"])
            self.assertIn("below_image_count_floor", result["classes"]["sugarcane::healthy"]["technical_blockers"])

    def test_rejects_unsafe_relative_path(self):
        with tempfile.TemporaryDirectory() as tmp:
            csv_path, image_root = self._fixture(Path(tmp))
            rows = list(csv.DictReader(csv_path.open(encoding="utf-8")))
            rows[0]["relative_path"] = "../outside.jpg"
            with csv_path.open("w", newline="", encoding="utf-8") as handle:
                writer = csv.DictWriter(handle, fieldnames=COLUMNS)
                writer.writeheader()
                writer.writerows(rows)
            result = audit(csv_path, image_root, decode_images=False)
            self.assertEqual(result["counts"]["unsafe_paths"], 1)


if __name__ == "__main__":
    unittest.main()
