#!/usr/bin/env python3
"""Audit private field-image annotations and files before dataset review.

This is a technical readiness report, NOT legal clearance or diagnosis approval.
It never changes source images or annotation CSVs. Keep generated reports private.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path, PurePosixPath
from typing import Any

IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp", ".bmp", ".tif", ".tiff"}
REQUIRED_COLUMNS = {
    "image_id", "relative_path", "sha256", "image_kind", "crop",
    "disease_or_condition_label", "label_status", "rights_status",
    "consent_status", "allowed_use_training", "split_group_id",
}
APPROVED_LABEL_STATUSES = {"expert_reviewed", "adjudicated"}


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def safe_path(raw: str) -> bool:
    if not raw or "\\" in raw:
        return False
    parsed = PurePosixPath(raw)
    return (
        not parsed.is_absolute()
        and not any(part in {"", ".", ".."} for part in raw.split("/"))
        and not (parsed.parts and ":" in parsed.parts[0])
    )


def audit(
    csv_path: Path,
    image_root: Path,
    min_images_per_class: int = 100,
    min_groups_per_class: int = 3,
    decode_images: bool = True,
) -> dict[str, Any]:
    root = image_root.resolve(strict=True)
    if not root.is_dir():
        raise ValueError("Image root must be a directory.")

    report: dict[str, Any] = {
        "schema_version": 1,
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "technical_checks_passed": False,
        "human_release_review_required": True,
        "training_authorized": False,
        "thresholds": {
            "min_images_per_class": min_images_per_class,
            "min_independent_groups_per_class": min_groups_per_class,
        },
        "errors": [],
        "warnings": [],
        "counts": {},
        "classes": {},
        "image_decode": {"checked": 0, "failed": 0, "skipped": 0},
        "rights_summary": {},
        "limitations": [
            "This audit cannot prove ownership, license authority, consent validity, or permitted use.",
            "This audit cannot verify agronomist qualifications or the correctness of disease labels.",
            "A passing technical report is not training clearance or deployment approval.",
            "Near-duplicate images and farm/source independence require separate human review.",
        ],
    }
    errors: list[str] = report["errors"]
    warnings: list[str] = report["warnings"]

    try:
        with csv_path.open("r", encoding="utf-8-sig", newline="") as handle:
            reader = csv.DictReader(handle)
            headers = set(reader.fieldnames or [])
            missing = sorted(REQUIRED_COLUMNS - headers)
            if missing:
                errors.append("Missing required CSV columns: " + ", ".join(missing))
                return report
            rows = list(reader)
    except (OSError, csv.Error) as exc:
        errors.append(f"Cannot read annotation CSV: {exc}")
        return report

    class_images: Counter[str] = Counter()
    class_groups: dict[str, set[str]] = defaultdict(set)
    rights: Counter[str] = Counter()
    consent: Counter[str] = Counter()
    label_status: Counter[str] = Counter()
    seen_ids: set[str] = set()
    seen_hashes: dict[str, str] = {}
    seen_paths: set[str] = set()
    annotated_files: set[str] = set()
    non_plant = 0
    missing_files = 0
    hash_mismatches = 0
    unsafe_paths = 0
    duplicate_ids = 0
    duplicate_hashes = 0
    invalid_rows = 0

    try:
        from PIL import Image, UnidentifiedImageError
        pillow_available = True
    except ImportError:
        Image = None  # type: ignore[assignment,misc]
        UnidentifiedImageError = OSError  # type: ignore[assignment,misc]
        pillow_available = False
        if decode_images:
            warnings.append("Pillow is not installed; image decoding/dimension checks were skipped.")

    for line_no, row in enumerate(rows, start=2):
        row = {key: (value or "").strip() for key, value in row.items() if key}
        if not any(row.values()):
            continue
        invalid = False
        image_id = row.get("image_id", "")
        if not image_id:
            errors.append(f"CSV row {line_no}: image_id is empty")
            invalid = True
        elif image_id in seen_ids:
            duplicate_ids += 1
            errors.append(f"CSV row {line_no}: duplicate image_id {image_id!r}")
            invalid = True
        seen_ids.add(image_id)

        relative = row.get("relative_path", "")
        if not safe_path(relative):
            unsafe_paths += 1
            errors.append(f"CSV row {line_no}: unsafe relative_path")
            invalid = True
            target = None
        else:
            target = (root / Path(*PurePosixPath(relative).parts)).resolve()
            if target != root and root not in target.parents:
                unsafe_paths += 1
                errors.append(f"CSV row {line_no}: image path resolves outside image root")
                invalid = True
                target = None
            elif not target.is_file():
                missing_files += 1
                errors.append(f"CSV row {line_no}: image file is missing: {relative}")
                invalid = True
                target = None
            else:
                annotated_files.add(relative)

        class_name = row.get("disease_or_condition_label", "") or "UNLABELLED"
        crop = row.get("crop", "") or "UNKNOWN_CROP"
        class_key = f"{crop}::{class_name}"
        if row.get("image_kind") == "non_plant":
            non_plant += 1
            warnings.append(f"CSV row {line_no}: non-plant image excluded from class counts")
        elif row.get("image_kind") in {"plant_leaf", "whole_plant", "other_plant_part"}:
            class_images[class_key] += 1
            group_id = row.get("split_group_id", "")
            if group_id:
                class_groups[class_key].add(group_id)
            else:
                warnings.append(f"CSV row {line_no}: missing split_group_id")
        else:
            warnings.append(f"CSV row {line_no}: image_kind is uncertain or unsupported")

        rights[row.get("rights_status", "MISSING") or "MISSING"] += 1
        consent[row.get("consent_status", "MISSING") or "MISSING"] += 1
        label_status[row.get("label_status", "MISSING") or "MISSING"] += 1

        declared_hash = row.get("sha256", "").lower()
        if target is not None and target.is_file():
            actual_hash = sha256_file(target)
            if len(declared_hash) != 64 or any(c not in "0123456789abcdef" for c in declared_hash):
                errors.append(f"CSV row {line_no}: sha256 is not 64 hexadecimal characters")
                invalid = True
            elif actual_hash != declared_hash:
                hash_mismatches += 1
                errors.append(f"CSV row {line_no}: SHA-256 mismatch for {relative}")
                invalid = True
            if declared_hash in seen_hashes:
                duplicate_hashes += 1
                errors.append(
                    f"CSV row {line_no}: duplicate image bytes also recorded at {seen_hashes[declared_hash]}"
                )
                invalid = True
            elif declared_hash:
                seen_hashes[declared_hash] = relative

            if decode_images and pillow_available:
                try:
                    with Image.open(target) as image:
                        image.verify()
                    with Image.open(target) as image:
                        width, height = image.size
                    report["image_decode"]["checked"] += 1
                    if width < 64 or height < 64:
                        warnings.append(f"CSV row {line_no}: very small image ({width}x{height})")
                except (OSError, UnidentifiedImageError, ValueError) as exc:
                    report["image_decode"]["failed"] += 1
                    errors.append(f"CSV row {line_no}: image cannot be decoded ({type(exc).__name__})")
                    invalid = True
        elif decode_images and not pillow_available:
            report["image_decode"]["skipped"] += 1

        if invalid:
            invalid_rows += 1

    disk_images = {
        path.relative_to(root).as_posix()
        for path in root.rglob("*")
        if path.is_file() and path.suffix.lower() in IMAGE_SUFFIXES
    }
    unannotated = sorted(disk_images - annotated_files)
    if unannotated:
        warnings.append(f"{len(unannotated)} image file(s) under image root are not referenced by the CSV.")

    class_report: dict[str, Any] = {}
    for class_key in sorted(set(class_images) | set(class_groups)):
        image_count = class_images[class_key]
        group_count = len(class_groups[class_key])
        blockers = []
        if image_count < min_images_per_class:
            blockers.append("below_image_count_floor")
        if group_count < min_groups_per_class:
            blockers.append("below_independent_group_floor")
        class_report[class_key] = {
            "image_count": image_count,
            "independent_group_count": group_count,
            "technical_blockers": blockers,
        }

    if not rows:
        warnings.append("Annotation CSV contains headers but no annotation rows.")
    if non_plant:
        warnings.append(f"{non_plant} non-plant row(s) found; do not include them in the disease classifier.")
    if any(value < min_images_per_class for value in class_images.values()):
        warnings.append("One or more classes are below the configured image-count floor.")
    if any(len(class_groups[key]) < min_groups_per_class for key in class_groups):
        warnings.append("One or more classes have too few independent source groups.")

    report["classes"] = class_report
    report["rights_summary"] = {
        "rights_status": dict(rights),
        "consent_status": dict(consent),
        "label_status": dict(label_status),
        "training_permission_true_rows": sum(
            1 for row in rows if (row.get("allowed_use_training") or "").strip().lower() == "true"
        ),
    }
    report["counts"] = {
        "annotation_rows": len(rows),
        "unique_image_ids": len(seen_ids),
        "unique_annotated_files": len(annotated_files),
        "image_files_on_disk": len(disk_images),
        "unannotated_image_files": len(unannotated),
        "non_plant_rows": non_plant,
        "missing_files": missing_files,
        "hash_mismatches": hash_mismatches,
        "unsafe_paths": unsafe_paths,
        "duplicate_image_ids": duplicate_ids,
        "duplicate_hashes": duplicate_hashes,
        "invalid_rows": invalid_rows,
    }

    technical_blocker = bool(errors) or not class_images
    if any(item["technical_blockers"] for item in class_report.values()):
        technical_blocker = True
    report["technical_checks_passed"] = not technical_blocker
    if not technical_blocker:
        warnings.append("Technical checks passed only; separate human rights, consent, privacy, and agronomic sign-off is still mandatory.")
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--annotations", type=Path, required=True)
    parser.add_argument("--image-root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--min-images-per-class", type=int, default=100)
    parser.add_argument("--min-groups-per-class", type=int, default=3)
    parser.add_argument("--skip-decode", action="store_true")
    args = parser.parse_args()
    if args.min_images_per_class < 1 or args.min_groups_per_class < 1:
        parser.error("minimum thresholds must be positive")

    try:
        report = audit(
            args.annotations,
            args.image_root,
            args.min_images_per_class,
            args.min_groups_per_class,
            not args.skip_decode,
        )
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    except (OSError, ValueError) as exc:
        parser.exit(2, f"Dataset audit could not run: {exc}\n")

    print(f"Report written: {args.output}")
    print(f"Technical checks passed: {report['technical_checks_passed']}")
    print(f"Human release review required: {report['human_release_review_required']}")
    print(f"Errors: {len(report['errors'])}; warnings: {len(report['warnings'])}")
    return 0 if report["technical_checks_passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
