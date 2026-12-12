import json
import tempfile
import unittest
from pathlib import Path

from ml.group_split import SplitManifestError, load_group_split_manifest


class GroupSplitManifestTests(unittest.TestCase):
    def _dataset(self, root: Path) -> tuple[list[str], list[dict[str, str]]]:
        classes = ["class_a", "class_b"]
        records = []
        for class_name in classes:
            class_dir = root / class_name
            class_dir.mkdir()
            for split in ("train", "validation", "test"):
                name = f"{split}.jpg"
                (class_dir / name).write_bytes(f"{class_name}:{split}".encode())
                records.append(
                    {
                        "path": f"{class_name}/{name}",
                        "class_name": class_name,
                        "group_id": f"{class_name}:{split}",
                        "split": split,
                    }
                )
        return classes, records

    def _write_manifest(self, root: Path, records: list[dict[str, str]]) -> Path:
        manifest_path = root / "splits.json"
        manifest_path.write_text(
            json.dumps({"schema_version": 1, "records": records}),
            encoding="utf-8",
        )
        return manifest_path

    def test_accepts_complete_grouped_three_way_split(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "data"
            root.mkdir()
            classes, records = self._dataset(root)
            manifest_path = self._write_manifest(root.parent, records)

            result = load_group_split_manifest(
                root,
                manifest_path,
                classes,
                min_train_images=1,
            )

        self.assertEqual(len(result["records"]), 6)
        self.assertEqual(result["counts"]["test"]["class_a"], 1)
        self.assertEqual(len(result["manifest_sha256"]), 64)
        self.assertEqual(len(result["dataset_sha256"]), 64)
        self.assertEqual(len(result["records"][0]["image_sha256"]), 64)

    def test_dataset_version_changes_when_image_content_changes(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "data"
            root.mkdir()
            classes, records = self._dataset(root)
            manifest_path = self._write_manifest(root.parent, records)
            original = load_group_split_manifest(
                root,
                manifest_path,
                classes,
                min_train_images=1,
            )
            (root / "class_a" / "train.jpg").write_bytes(b"changed content")
            updated = load_group_split_manifest(
                root,
                manifest_path,
                classes,
                min_train_images=1,
            )

        self.assertEqual(original["manifest_sha256"], updated["manifest_sha256"])
        self.assertNotEqual(original["dataset_sha256"], updated["dataset_sha256"])

    def test_rejects_source_group_across_splits(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "data"
            root.mkdir()
            classes, records = self._dataset(root)
            records[1]["group_id"] = records[0]["group_id"]
            manifest_path = self._write_manifest(root.parent, records)

            with self.assertRaisesRegex(SplitManifestError, "appears in both"):
                load_group_split_manifest(
                    root,
                    manifest_path,
                    classes,
                    min_train_images=1,
                )

    def test_rejects_exact_duplicate_bytes(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "data"
            root.mkdir()
            classes, records = self._dataset(root)
            (root / "class_b" / "test.jpg").write_bytes(
                (root / "class_a" / "test.jpg").read_bytes()
            )
            manifest_path = self._write_manifest(root.parent, records)

            with self.assertRaisesRegex(SplitManifestError, "Exact duplicate"):
                load_group_split_manifest(
                    root,
                    manifest_path,
                    classes,
                    min_train_images=1,
                )

    def test_rejects_unmapped_images(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "data"
            root.mkdir()
            classes, records = self._dataset(root)
            (root / "class_a" / "extra.jpg").write_bytes(b"unmapped")
            manifest_path = self._write_manifest(root.parent, records)

            with self.assertRaisesRegex(SplitManifestError, "missing from split"):
                load_group_split_manifest(
                    root,
                    manifest_path,
                    classes,
                    min_train_images=1,
                )


if __name__ == "__main__":
    unittest.main()
