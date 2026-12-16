"""Tests for deterministic class-aware, group-safe dataset splitting."""
from __future__ import annotations

import unittest
from collections import defaultdict

from ml.create_group_split_manifest import (
    GroupSplitCreationError,
    create_group_split_manifest,
)


def fixture_records(group_count: int = 12):
    records = []
    for index in range(group_count):
        group = f"farm-{index:02d}"
        records.append({
            "path": f"healthy/{group}-healthy.jpg",
            "class_name": "healthy",
            "group_id": group,
        })
        records.append({
            "path": f"rust/{group}-rust.jpg",
            "class_name": "rust",
            "group_id": group,
        })
    return records


class ClassAwareGroupSplitTests(unittest.TestCase):
    def test_every_class_is_in_every_split_without_group_leakage(self):
        manifest = create_group_split_manifest(fixture_records(), seed=42)
        group_splits = defaultdict(set)
        class_splits = defaultdict(set)
        for record in manifest["records"]:
            group_splits[record["group_id"]].add(record["split"])
            class_splits[record["class_name"]].add(record["split"])

        self.assertTrue(all(len(splits) == 1 for splits in group_splits.values()))
        self.assertEqual(set(manifest["target_group_ratios"]), {"train", "validation", "test"})
        for splits in class_splits.values():
            self.assertEqual(splits, {"train", "validation", "test"})

    def test_same_seed_is_reproducible(self):
        first = create_group_split_manifest(fixture_records(), seed=7)
        second = create_group_split_manifest(fixture_records(), seed=7)
        self.assertEqual(first, second)

    def test_different_seed_can_change_group_assignment(self):
        first = create_group_split_manifest(fixture_records(), seed=7)
        second = create_group_split_manifest(fixture_records(), seed=19)
        first_map = {r["group_id"]: r["split"] for r in first["records"]}
        second_map = {r["group_id"]: r["split"] for r in second["records"]}
        self.assertNotEqual(first_map, second_map)

    def test_rejects_class_with_fewer_than_three_independent_groups(self):
        records = fixture_records()
        records = [r for r in records if r["class_name"] != "rust"]
        records.extend([
            {"path": "rust/one.jpg", "class_name": "rust", "group_id": "farm-00"},
            {"path": "rust/two.jpg", "class_name": "rust", "group_id": "farm-01"},
        ])
        with self.assertRaisesRegex(GroupSplitCreationError, "at least three"):
            create_group_split_manifest(records)

    def test_rejects_duplicate_annotated_paths(self):
        records = fixture_records()
        records.append(dict(records[0]))
        with self.assertRaisesRegex(GroupSplitCreationError, "Duplicate annotated path"):
            create_group_split_manifest(records)

    def test_rejects_negative_seed(self):
        with self.assertRaisesRegex(GroupSplitCreationError, "non-negative"):
            create_group_split_manifest(fixture_records(), seed=-1)


if __name__ == "__main__":
    unittest.main()
