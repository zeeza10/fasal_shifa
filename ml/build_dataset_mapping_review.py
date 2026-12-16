"""Build a non-destructive CSV review queue from a dataset QC manifest.

This utility does not extract, copy, rename, delete, relabel, split, or train images.
All proposed class IDs remain human-review candidates, never training approval.
"""
from __future__ import annotations

import argparse
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any


FIELDS = [
    "record_index", "source_id", "archive", "container", "member",
    "source_label", "candidate_class_id", "mapping_status", "review_action",
    "source_split", "origin", "qc_status", "sha256", "phash",
    "group_id", "license_status", "training_eligibility",
]


def _source_for_record(record: dict[str, Any], datasets: list[dict[str, Any]]) -> dict[str, Any] | None:
    archive = record.get("archive")
    container = record.get("container") or ""
    for dataset in datasets:
        if archive != dataset.get("archive"):
            continue
        required_container = dataset.get("container")
        if required_container and required_container not in container:
            continue
        return dataset
    return None


def build_review_rows(
    qc_manifest: dict[str, Any],
    mapping: dict[str, Any],
) -> tuple[list[dict[str, Any]], dict[str, Any]]:
    datasets = mapping.get("datasets")
    if not isinstance(datasets, list):
        raise ValueError("Mapping config must contain a datasets list.")

    rows: list[dict[str, Any]] = []
    counts: Counter[str] = Counter()
    per_source: dict[str, Counter[str]] = defaultdict(Counter)

    for index, record in enumerate(qc_manifest.get("records", [])):
        source = _source_for_record(record, datasets)
        source_id = source.get("source_id", "unmapped_source") if source else "unmapped_source"
        source_label = record.get("class_label")
        class_entry = None
        if source:
            class_entry = next(
                (
                    item for item in source.get("classes", [])
                    if item.get("source_label") == source_label
                ),
                None,
            )

        qc_status = record.get("status", "missing_status")
        origin = record.get("origin", "unknown")
        if origin == "augmented" or qc_status == "excluded_augmented":
            review_action = "exclude_pre_augmented_pending_parentage_review"
            mapping_status = "excluded_pre_augmented"
        elif source_id == "wfd_unlabeled" or source_label is None:
            review_action = "quarantine_unlabeled_no_inferred_label"
            mapping_status = "unlabeled_quarantine"
        elif qc_status != "ok":
            review_action = "exclude_from_candidate_pool_qc_not_ok"
            mapping_status = "not_eligible_qc_status"
        elif class_entry is None:
            review_action = "manual_source_label_mapping_required"
            mapping_status = "unmapped_or_unresolved_source_label"
        else:
            mapping_status = class_entry.get("mapping_status", "human_review_required")
            review_action = "human_label_and_rights_review_required"

        row = {
            "record_index": index,
            "source_id": source_id,
            "archive": record.get("archive"),
            "container": record.get("container"),
            "member": record.get("member"),
            "source_label": source_label,
            "candidate_class_id": (
                class_entry.get("canonical_id") if class_entry else None
            ),
            "mapping_status": mapping_status,
            "review_action": review_action,
            "source_split": record.get("split"),
            "origin": origin,
            "qc_status": qc_status,
            "sha256": record.get("sha256"),
            "phash": record.get("phash"),
            "group_id": record.get("group_id"),
            "license_status": record.get("license_status", "not_verified"),
            "training_eligibility": "blocked_until_human_clearance",
        }
        rows.append(row)
        counts[review_action] += 1
        per_source[source_id][review_action] += 1

    summary = {
        "schema_version": 1,
        "status": "REVIEW_QUEUE_ONLY_NOT_TRAINING_CLEARANCE",
        "source_record_count": len(qc_manifest.get("records", [])),
        "review_queue_row_count": len(rows),
        "review_actions": dict(sorted(counts.items())),
        "per_source_review_actions": {
            source_id: dict(sorted(source_counts.items()))
            for source_id, source_counts in sorted(per_source.items())
        },
        "training_authorized": False,
        "images_modified": False,
        "images_extracted_or_copied": False,
        "class_labels_approved": False,
    }
    return rows, summary


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--qc-manifest", type=Path, required=True)
    parser.add_argument(
        "--mapping",
        type=Path,
        default=Path("ml/configs/gdrive_dataset_class_mapping.json"),
    )
    parser.add_argument("--output-csv", type=Path, required=True)
    parser.add_argument("--summary", type=Path, required=True)
    args = parser.parse_args()

    qc = json.loads(args.qc_manifest.read_text(encoding="utf-8"))
    mapping = json.loads(args.mapping.read_text(encoding="utf-8"))
    rows, summary = build_review_rows(qc, mapping)

    args.output_csv.parent.mkdir(parents=True, exist_ok=True)
    args.summary.parent.mkdir(parents=True, exist_ok=True)
    with args.output_csv.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS)
        writer.writeheader()
        writer.writerows(rows)
    args.summary.write_text(
        json.dumps(summary, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(json.dumps(summary, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
