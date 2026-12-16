"""Unit tests for ml/validate_field_annotations.py (stdlib only)."""
from __future__ import annotations

import csv
import hashlib
import tempfile
import unittest
from pathlib import Path

from ml.validate_field_annotations import REQUIRED_COLUMNS, validate


def valid_row(**overrides):
    row = {name: "" for name in REQUIRED_COLUMNS}
    row.update({
        "image_id": "IMG-001", "file_name": "leaf.jpg",
        "relative_path": "leaf.jpg",
        "sha256": hashlib.sha256(b"image-bytes").hexdigest(),
        "source_type": "original_field_capture",
        "source_reference": "FIELD-SESSION-001",
        "rights_status": "pending_review",
        "permission_record_id": "PERM-001",
        "consent_status": "pending",
        "allowed_use_research": "unknown",
        "allowed_use_training": "unknown",
        "allowed_use_app_demo": "unknown",
        "allowed_use_commercial": "unknown",
        "capture_date": "2026-12-16", "image_kind": "plant_leaf",
        "crop": "unknown", "disease_or_condition_label": "unknown_or_uncertain",
        "label_status": "unreviewed", "reviewer_id": "",
        "session_id": "SESSION-001", "split_group_id": "GROUP-001",
        "privacy_review_status": "", "quality_status": "",
    })
    row.update(overrides)
    return row


class ValidateFieldAnnotationsTests(unittest.TestCase):
    def write_csv(self, path: Path, rows, fieldnames=None):
        names = list(fieldnames or (list(REQUIRED_COLUMNS) + [
            "privacy_review_status", "quality_status"
        ]))
        with path.open("w", encoding="utf-8", newline="") as stream:
            writer = csv.DictWriter(stream, fieldnames=names)
            writer.writeheader()
            writer.writerows(rows)

    def test_header_only_csv_warns_without_errors(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            self.write_csv(path, [])
            errors, warnings = validate(path, None, False)
            self.assertEqual(errors, [])
            self.assertTrue(any("no annotation rows" in item for item in warnings))

    def test_missing_required_column_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            columns = sorted(REQUIRED_COLUMNS - {"image_id"})
            self.write_csv(path, [], columns)
            errors, _ = validate(path, None, False)
            self.assertTrue(any("image_id" in item for item in errors))

    def test_valid_metadata_row_passes_basic_check(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            self.write_csv(path, [valid_row()])
            errors, _ = validate(path, None, False)
            self.assertEqual(errors, [])

    def test_duplicate_image_ids_are_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            first = valid_row()
            second = valid_row(file_name="leaf-2.jpg", relative_path="leaf-2.jpg",
                               sha256=hashlib.sha256(b"second-image").hexdigest())
            self.write_csv(path, [first, second])
            errors, _ = validate(path, None, False)
            self.assertTrue(any("duplicate image_id" in item for item in errors))

    def test_duplicate_sha256_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            first = valid_row()
            second = valid_row(image_id="IMG-002", file_name="leaf-2.jpg",
                               relative_path="leaf-2.jpg")
            self.write_csv(path, [first, second])
            errors, _ = validate(path, None, False)
            self.assertTrue(any("duplicate sha256" in item for item in errors))

    def test_invalid_date_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            self.write_csv(path, [valid_row(capture_date="16-12-2026")])
            errors, _ = validate(path, None, False)
            self.assertTrue(any("capture_date" in item for item in errors))

    def test_invalid_enum_value_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            self.write_csv(path, [valid_row(image_kind="human_face")])
            errors, _ = validate(path, None, False)
            self.assertTrue(any("invalid image_kind" in item for item in errors))

    def test_invalid_boolean_value_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            self.write_csv(path, [valid_row(allowed_use_training="yes")])
            errors, _ = validate(path, None, False)
            self.assertTrue(any("allowed_use_training must be" in item for item in errors))

    def test_malformed_sha256_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            self.write_csv(path, [valid_row(sha256="not-a-hash")])
            errors, _ = validate(path, None, False)
            self.assertTrue(any("64 hexadecimal" in item for item in errors))

    def test_path_traversal_is_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            self.write_csv(path, [valid_row(relative_path="../outside/leaf.jpg")])
            errors, _ = validate(path, None, False)
            self.assertTrue(any("safe relative path" in item for item in errors))

    def test_image_root_detects_missing_image(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp) / "images"
            root.mkdir()
            csv_path = Path(tmp) / "annotations.csv"
            self.write_csv(csv_path, [valid_row()])
            errors, _ = validate(csv_path, root, False)
            self.assertTrue(any("image file not found" in item for item in errors))

    def test_image_root_detects_hash_mismatch(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp) / "images"
            root.mkdir()
            (root / "leaf.jpg").write_bytes(b"different-image-bytes")
            csv_path = Path(tmp) / "annotations.csv"
            self.write_csv(csv_path, [valid_row()])
            errors, _ = validate(csv_path, root, False)
            self.assertTrue(any("SHA-256 mismatch" in item for item in errors))

    def test_image_root_rejects_symlink_escape(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            root = base / "images"
            root.mkdir()
            outside = base / "outside.jpg"
            outside.write_bytes(b"outside")
            try:
                (root / "leaf.jpg").symlink_to(outside)
            except (OSError, NotImplementedError):
                self.skipTest("Symlink creation is unavailable on this platform")
            csv_path = base / "annotations.csv"
            self.write_csv(csv_path, [valid_row()])
            errors, _ = validate(csv_path, root, False)
            self.assertTrue(any("escapes image root" in item for item in errors))

    def test_release_check_rejects_unapproved_metadata(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            self.write_csv(path, [valid_row()])
            errors, _ = validate(path, None, True)
            self.assertTrue(any("rights_status=cleared" in item for item in errors))
            self.assertTrue(any("allowed_use_training=true" in item for item in errors))
            self.assertTrue(any("consent_status=granted" in item for item in errors))

    def test_release_check_rejects_non_plant_images(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "annotations.csv"
            row = valid_row(
                rights_status="cleared", consent_status="granted",
                allowed_use_training="true", label_status="expert_reviewed",
                reviewer_id="AGRO-001", crop="sugarcane",
                disease_or_condition_label="healthy", image_kind="non_plant",
                privacy_review_status="passed", quality_status="passed",
            )
            self.write_csv(path, [row])
            errors, _ = validate(path, None, True)
            self.assertTrue(any("non_plant image" in item for item in errors))


if __name__ == "__main__":
    unittest.main()
