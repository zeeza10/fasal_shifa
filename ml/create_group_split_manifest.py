"""Create deterministic, class-aware train/validation/test group assignments."""
from __future__ import annotations

import argparse
import csv
import json
import random
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any, Sequence


SPLIT_RATIOS = {"train": 0.70, "validation": 0.15, "test": 0.15}


class GroupSplitCreationError(ValueError):
    """Raised when source annotations cannot be split safely."""


def _assign_groups(
    groups: dict[str, list[dict[str, str]]],
    seed: int,
) -> dict[str, str]:
    if len(groups) < 3:
        raise GroupSplitCreationError(
            "At least three independent source groups are required."
        )

    group_classes = {
        group_id: Counter(record["class_name"] for record in records)
        for group_id, records in groups.items()
    }
    class_group_counts: Counter[str] = Counter()
    class_totals: Counter[str] = Counter()
    for counts in group_classes.values():
        class_group_counts.update(counts.keys())
        class_totals.update(counts)

    unsupported = sorted(name for name, count in class_group_counts.items() if count < 3)
    if unsupported:
        details = ", ".join(
            f"{name} ({class_group_counts[name]} independent groups)"
            for name in unsupported
        )
        raise GroupSplitCreationError(
            "Every class must occur in at least three independent groups "
            "to appear in train, validation, and test. Insufficient: " + details
        )

    rng = random.Random(seed)
    tie_break = {group_id: rng.random() for group_id in groups}
    # Place groups containing rare classes first; larger groups break ties.
    ordered = sorted(
        groups,
        key=lambda group_id: (
            min(class_group_counts[name] for name in group_classes[group_id]),
            -sum(group_classes[group_id].values()),
            tie_break[group_id],
            group_id,
        ),
    )

    classes = sorted(class_totals)
    split_names = list(SPLIT_RATIOS)
    assigned_counts = {
        split: Counter() for split in split_names
    }
    assigned_group_counts = Counter()
    assignments: dict[str, str] = {}

    def score(candidate_split: str, group_id: str) -> float:
        trial = {split: assigned_counts[split].copy() for split in split_names}
        trial[candidate_split].update(group_classes[group_id])
        score_value = 0.0
        for class_name in classes:
            total = class_totals[class_name]
            for split in split_names:
                target = total * SPLIT_RATIOS[split]
                actual = trial[split][class_name]
                score_value += ((actual - target) / max(target, 1.0)) ** 2
                # Strongly discourage leaving a split without this class.
                if actual == 0:
                    score_value += 8.0
        total_images = sum(class_totals.values())
        for split in split_names:
            target = total_images * SPLIT_RATIOS[split]
            actual = sum(trial[split].values())
            score_value += 0.20 * ((actual - target) / max(target, 1.0)) ** 2
        # Mild balancing of independent group counts.
        expected_groups = len(groups) * SPLIT_RATIOS[candidate_split]
        score_value += 0.03 * (
            (assigned_group_counts[candidate_split] + 1 - expected_groups)
            / max(expected_groups, 1.0)
        ) ** 2
        return score_value

    for group_id in ordered:
        choices = sorted(
            split_names,
            key=lambda split: (
                score(split, group_id),
                assigned_group_counts[split],
                split_names.index(split),
            ),
        )
        selected = choices[0]
        assignments[group_id] = selected
        assigned_counts[selected].update(group_classes[group_id])
        assigned_group_counts[selected] += 1

    missing = {
        class_name: [
            split for split in split_names if assigned_counts[split][class_name] == 0
        ]
        for class_name in classes
    }
    missing = {name: splits for name, splits in missing.items() if splits}
    if missing:
        details = "; ".join(
            f"{name}: {', '.join(splits)}" for name, splits in sorted(missing.items())
        )
        raise GroupSplitCreationError(
            "Could not produce class-complete group splits without leakage. "
            "Collect more independent groups or review class/group composition. "
            + details
        )
    return assignments


def create_group_split_manifest(
    records: Sequence[dict[str, str]],
    seed: int = 42,
) -> dict[str, Any]:
    if seed < 0:
        raise GroupSplitCreationError("Seed must be a non-negative integer.")

    groups: dict[str, list[dict[str, str]]] = defaultdict(list)
    seen_paths: set[str] = set()
    for index, record in enumerate(records):
        raw_path = record.get("path")
        raw_class_name = record.get("class_name")
        raw_group_id = record.get("group_id")
        if (
            not isinstance(raw_path, str) or not raw_path.strip()
            or not isinstance(raw_class_name, str) or not raw_class_name.strip()
            or not isinstance(raw_group_id, str) or not raw_group_id.strip()
        ):
            raise GroupSplitCreationError(
                f"Record {index} requires path, class_name, and group_id."
            )
        path, class_name, group_id = (
            raw_path.strip(), raw_class_name.strip(), raw_group_id.strip()
        )
        if path in seen_paths:
            raise GroupSplitCreationError(f"Duplicate annotated path: {path}")
        seen_paths.add(path)
        groups[group_id].append(
            {"path": path, "class_name": class_name, "group_id": group_id}
        )

    assignments = _assign_groups(dict(groups), seed)
    output_records = [
        {**record, "split": assignments[group_id]}
        for group_id in sorted(groups)
        for record in sorted(groups[group_id], key=lambda item: item["path"])
    ]
    split_class_counts = {
        split: dict(Counter(
            record["class_name"] for record in output_records
            if record["split"] == split
        ))
        for split in SPLIT_RATIOS
    }
    return {
        "schema_version": 1,
        "split_method": "seeded_greedy_class_aware_group_assignment",
        "seed": seed,
        "target_group_ratios": SPLIT_RATIOS,
        "split_class_counts": split_class_counts,
        "group_counts": dict(Counter(assignments.values())),
        "records": output_records,
    }


def main() -> None:
    parser = argparse.ArgumentParser(
        description=(
            "Create class-aware group-safe splits from reviewed CSV columns "
            "path,class_name,group_id."
        )
    )
    parser.add_argument("--annotations", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    try:
        with args.annotations.open("r", encoding="utf-8-sig", newline="") as handle:
            records = list(csv.DictReader(handle))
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
