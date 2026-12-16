#!/usr/bin/env python3
"""Validate Fasal Shifa field-image annotation CSVs.

This tool checks metadata consistency and, optionally, file presence/SHA-256.
It does NOT verify consent documents, ownership, expert qualifications, image
content, disease diagnosis, privacy compliance, or legal clearance.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import re
import sys
from datetime import date
from pathlib import Path, PurePosixPath

REQUIRED_COLUMNS = {
    "image_id", "file_name", "relative_path", "sha256", "source_type",
    "source_reference", "rights_status", "permission_record_id",
    "consent_status", "allowed_use_research", "allowed_use_training",
    "allowed_use_app_demo", "allowed_use_commercial", "capture_date",
    "image_kind", "crop", "disease_or_condition_label", "label_status",
    "reviewer_id", "session_id", "split_group_id",
}
ENUMS = {
    "source_type": {"original_field_capture", "owner_supplied_original", "other"},
    "rights_status": {"pending_review", "cleared", "rejected", "unknown"},
    "consent_status": {"not_requested", "pending", "granted", "refused", "not_applicable"},
    "label_status": {
        "unreviewed", "expert_reviewed", "second_review_required",
        "adjudicated", "uncertain", "rejected",
    },
    "image_kind": {"plant_leaf", "whole_plant", "other_plant_part", "non_plant", "uncertain"},
}
BOOLEAN_VALUES = {"true", "false", "unknown"}
SHA256_RE = re.compile(r"^[0-9a-fA-F]{64}$")
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp", ".bmp", ".tif", ".tiff"}


def digest(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def safe_relative_path(raw: str) -> bool:
    # CSV paths must be portable relative POSIX paths, never absolute or traversal.
    p = PurePosixPath(raw.replace("\\", "/"))
    return bool(raw) and not p.is_absolute() and ".." not in p.parts and not re.match(r"^[A-Za-z]:", raw)


def validate(csv_path: Path, image_root: Path | None, release: bool) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    warnings: list[str] = []
    try:
        with csv_path.open("r", encoding="utf-8-sig", newline="") as stream:
            reader = csv.DictReader(stream)
            headers = set(reader.fieldnames or [])
            missing = sorted(REQUIRED_COLUMNS - headers)
            if missing:
                errors.append("Missing required columns: " + ", ".join(missing))
                return errors, warnings

            seen_ids: dict[str, int] = {}
            seen_hashes: dict[str, int] = {}
            row_count = 0
            for line_no, raw in enumerate(reader, start=2):
                row_count += 1
                row = {k: (v or "").strip() for k, v in raw.items() if k is not None}
                prefix = f"row {line_no}"
                if not any(row.values()):
                    warnings.append(f"{prefix}: blank row ignored")
                    continue

                for field in ("image_id", "file_name", "relative_path", "sha256",
                              "source_type", "source_reference", "rights_status",
                              "consent_status", "capture_date", "image_kind",
                              "label_status", "session_id", "split_group_id"):
                    if not row.get(field):
                        errors.append(f"{prefix}: {field} is required")

                image_id = row.get("image_id", "")
                if image_id:
                    if image_id in seen_ids:
                        errors.append(f"{prefix}: duplicate image_id {image_id!r} (first seen row {seen_ids[image_id]})")
                    else:
                        seen_ids[image_id] = line_no

                sha = row.get("sha256", "").lower()
                if sha and not SHA256_RE.fullmatch(sha):
                    errors.append(f"{prefix}: sha256 must contain exactly 64 hexadecimal characters")
                elif sha:
                    if sha in seen_hashes:
                        errors.append(f"{prefix}: duplicate sha256 (first seen row {seen_hashes[sha]}); review duplicate image")
                    else:
                        seen_hashes[sha] = line_no

                for field, allowed in ENUMS.items():
                    value = row.get(field, "")
                    if value and value not in allowed:
                        errors.append(f"{prefix}: invalid {field}={value!r}; allowed: {', '.join(sorted(allowed))}")

                for field in ("allowed_use_research", "allowed_use_training",
                              "allowed_use_app_demo", "allowed_use_commercial"):
                    value = row.get(field, "")
                    if value and value not in BOOLEAN_VALUES:
                        errors.append(f"{prefix}: {field} must be true, false, or unknown")

                capture_date = row.get("capture_date", "")
                if capture_date:
                    try:
                        date.fromisoformat(capture_date)
                    except ValueError:
                        errors.append(f"{prefix}: capture_date must use YYYY-MM-DD")

                relative_path = row.get("relative_path", "")
                if relative_path and not safe_relative_path(relative_path):
                    errors.append(f"{prefix}: relative_path must be a safe relative path without '..'")

                if row.get("file_name") and Path(row["file_name"]).suffix.lower() not in IMAGE_SUFFIXES:
                    warnings.append(f"{prefix}: file_name has an unrecognized image extension")

                if image_root is not None and relative_path and safe_relative_path(relative_path):
                    root = image_root.resolve()
                    target = (root / Path(*PurePosixPath(relative_path).parts)).resolve()
                    if target != root and root not in target.parents:
                        errors.append(f"{prefix}: resolved image path escapes image root")
                    elif not target.is_file():
                        errors.append(f"{prefix}: image file not found: {relative_path}")
                    elif sha and SHA256_RE.fullmatch(sha):
                        actual = digest(target)
                        if actual.lower() != sha:
                            errors.append(f"{prefix}: SHA-256 mismatch for {relative_path}")

                if release:
                    # A strict metadata gate only; human evidence review remains mandatory.
                    if row.get("rights_status") != "cleared":
                        errors.append(f"{prefix}: release check requires rights_status=cleared")
                    if row.get("allowed_use_training") != "true":
                        errors.append(f"{prefix}: release check requires allowed_use_training=true")
                    if row.get("consent_status") != "granted":
                        errors.append(f"{prefix}: release check requires consent_status=granted")
                    if not row.get("permission_record_id") or not row.get("source_reference"):
                        errors.append(f"{prefix}: release check requires permission_record_id and source_reference")
                    if row.get("label_status") not in {"expert_reviewed", "adjudicated"}:
                        errors.append(f"{prefix}: release check requires expert_reviewed or adjudicated label")
                    if not row.get("reviewer_id") or not row.get("crop") or not row.get("disease_or_condition_label"):
                        errors.append(f"{prefix}: release check requires reviewer_id, crop, and disease_or_condition_label")
                    if row.get("image_kind") == "non_plant":
                        errors.append(f"{prefix}: non_plant image cannot enter the crop disease classifier training manifest")
                    if not row.get("privacy_review_status") or not row.get("quality_status"):
                        errors.append(f"{prefix}: release check requires completed privacy_review_status and quality_status fields")
                    if row.get("disease_or_condition_label") == "unknown_or_uncertain":
                        errors.append(f"{prefix}: uncertain diagnosis cannot enter supervised disease-class training")

            if row_count == 0:
                warnings.append("CSV contains a header but no annotation rows")
    except OSError as exc:
        errors.append(f"Cannot read CSV: {exc}")
    except csv.Error as exc:
        errors.append(f"Invalid CSV: {exc}")
    return errors, warnings


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv_file", type=Path, help="Annotation CSV to validate")
    parser.add_argument("--image-root", type=Path, help="Optional root folder for file existence and SHA-256 checks")
    parser.add_argument("--release-check", action="store_true",
                        help="Apply stricter metadata checks for a proposed training manifest; not legal approval")
    args = parser.parse_args()

    errors, warnings = validate(args.csv_file, args.image_root, args.release_check)
    for item in warnings:
        print(f"WARNING: {item}")
    for item in errors:
        print(f"ERROR: {item}")
    if errors:
        print(f"\nFAILED: {len(errors)} error(s), {len(warnings)} warning(s).")
        return 1
    print(f"PASSED: no metadata errors; {len(warnings)} warning(s).")
    if args.release_check:
        print("NOTE: This is only a metadata gate. Humans must verify underlying rights, consent, privacy, image content, labels, and dataset sign-off.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
