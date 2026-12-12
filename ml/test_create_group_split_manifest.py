import unittest

from ml.create_group_split_manifest import (
    GroupSplitCreationError,
    create_group_split_manifest,
)


class GroupSplitCreationTests(unittest.TestCase):
    def test_assigns_entire_groups_deterministically(self) -> None:
        annotations = [
            {
                "path": f"class_{index % 2}/group-{index}/image.jpg",
                "class_name": f"class_{index % 2}",
                "group_id": f"group-{index}",
            }
            for index in range(12)
        ]

        first = create_group_split_manifest(annotations, seed=7)
        second = create_group_split_manifest(annotations, seed=7)

        self.assertEqual(first, second)
        self.assertEqual(first["split_method"], "seeded_group_shuffle")
        group_splits: dict[str, set[str]] = {}
        for record in first["records"]:
            group_splits.setdefault(record["group_id"], set()).add(record["split"])
        self.assertTrue(all(len(splits) == 1 for splits in group_splits.values()))
        self.assertEqual(
            {record["split"] for record in first["records"]},
            {"train", "validation", "test"},
        )

    def test_rejects_duplicate_paths_and_too_few_groups(self) -> None:
        one_group = [
            {"path": "class_a/one.jpg", "class_name": "class_a", "group_id": "g1"},
            {"path": "class_a/two.jpg", "class_name": "class_a", "group_id": "g1"},
        ]
        with self.assertRaisesRegex(GroupSplitCreationError, "three independent"):
            create_group_split_manifest(one_group)

        duplicate_path = one_group + [
            {"path": "class_b/one.jpg", "class_name": "class_b", "group_id": "g2"},
            {"path": "class_b/one.jpg", "class_name": "class_b", "group_id": "g3"},
        ]
        with self.assertRaisesRegex(GroupSplitCreationError, "Duplicate annotated"):
            create_group_split_manifest(duplicate_path)


if __name__ == "__main__":
    unittest.main()
