"""Create deterministic train/validation/test assignments at source-group level."""

from __future__ import annotations

import argparse
import csv
import json
import random
from pathlib import Path
from typing import Any, Sequence


class GroupSplitCreationError(ValueError):
    """Raised when source annotations cannot be split safely."""


def create_group_split_manifest(
    records: Sequence[dict[str, str]],
    seed: int = 42,
) -> dict[str, Any]:
    if seed < 0:
        raise GroupSplitCreationError("Seed must be a non-negative integer.")

    groups: dict[str, list[dict[str, str]]] = {}
    seen_paths: set[str] = set()
    for index, record in enumerate(records):
        raw_path = record.get("path")
        raw_class_name = record.get("class_name")
        raw_group_id = record.get("group_id")
        if (
            not isinstance(raw_path, str)
            or not raw_path.strip()
            or not isinstance(raw_class_name, str)
            or not raw_class_name.strip()
            or not isinstance(raw_group_id, str)
            or not raw_group_id.strip()
        ):
            raise GroupSplitCreationError(
                f"Record {index} requires path, class_name, and group_id."
            )
        path = raw_path.strip()
        class_name = raw_class_name.strip()
        group_id = raw_group_id.strip()
        if path in seen_paths:
            raise GroupSplitCreationError(f"Duplicate annotated path: {path}")
        seen_paths.add(path)
        groups.setdefault(group_id, []).append(
            {"path": path, "class_name": class_name, "group_id": group_id}
        )

    group_ids = sorted(groups)
    if len(group_ids) < 3:
        raise GroupSplitCreationError(
            "At least three independent source groups are required."
        )
    random.Random(seed).shuffle(group_ids)

    train_count = max(1, int(len(group_ids) * 0.70))
    validation_count = max(1, int(len(group_ids) * 0.15))
    if train_count + validation_count >= len(group_ids):
        train_count = len(group_ids) - 2
        validation_count = 1
    assignments = {
        group_id: (
            "train"
            if index < train_count
            else "validation"
            if index < train_count + validation_count
            else "test"
        )
        for index, group_id in enumerate(group_ids)
    }

    output_records = [
        {
            **record,
            "split": assignments[record["group_id"]],
        }
        for group_id in sorted(groups)
        for record in sorted(groups[group_id], key=lambda item: item["path"])
    ]
    return {
        "schema_version": 1,
        "split_method": "seeded_group_shuffle",
        "seed": seed,
        "target_group_ratios": {
            "train": 0.70,
            "validation": 0.15,
            "test": 0.15,
        },
        "records": output_records,
    }


def main() -> None:
    parser = argparse.ArgumentParser(
        description=(
            "Create group-safe splits from a reviewed CSV with path,class_name,"
            "group_id columns. Run the manifest validator before training."
        )
    )
    parser.add_argument("--annotations", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    try:
        with args.annotations.open(
            "r",
            encoding="utf-8-sig",
            newline="",
        ) as annotation_file:
            records = list(csv.DictReader(annotation_file))
        manifest = create_group_split_manifest(records, args.seed)
    except (OSError, csv.Error, GroupSplitCreationError) as error:
        raise SystemExit(f"Cannot create split manifest: {error}") from error

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(
        json.dumps(manifest, indent=2, sort_keys=True) + "\n",
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
