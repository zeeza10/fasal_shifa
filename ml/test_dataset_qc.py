import io
import tempfile
import unittest
import zipfile
from pathlib import Path

from PIL import Image

from ml.dataset_qc import inspect_archives, render_report


def _png_bytes(color: tuple[int, int, int], compress_level: int = 6) -> bytes:
    buffer = io.BytesIO()
    Image.new("RGB", (24, 18), color).save(
        buffer,
        format="PNG",
        compress_level=compress_level,
    )
    return buffer.getvalue()


class DatasetQCTests(unittest.TestCase):
    def test_report_distinguishes_excluded_images_from_corrupt_images(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            archive_path = Path(directory) / "unlabeled.zip"
            with zipfile.ZipFile(archive_path, "w") as archive:
                archive.writestr("source/sample.png", _png_bytes((35, 120, 45)))
            manifest = inspect_archives([archive_path])

        report = render_report(manifest)
        self.assertIn("- Corrupt or skipped: 0", report)
        self.assertIn("- Excluded as augmented or unlabeled: 1", report)
        self.assertIn("- Exact-unique decoded images: 0", report)

    def test_scans_labels_splits_and_exact_duplicates(self) -> None:
        image = _png_bytes((35, 120, 45))
        reencoded_image = _png_bytes((35, 120, 45), compress_level=1)
        self.assertNotEqual(image, reencoded_image)
        with tempfile.TemporaryDirectory() as directory:
            archive_path = Path(directory) / "cotton.zip"
            with zipfile.ZipFile(archive_path, "w") as archive:
                archive.writestr("dataset/train/Alternaria/a.png", image)
                archive.writestr("dataset/train/Alternaria/b.png", image)
                archive.writestr(
                    "dataset/train/Alternaria/c.png",
                    reencoded_image,
                )
                archive.writestr(
                    "dataset/test/Healthy/c.png",
                    _png_bytes((180, 180, 180)),
                )

            manifest = inspect_archives([archive_path])

        summary = manifest["summary"]
        self.assertEqual(summary["image_file_count"], 4)
        self.assertEqual(summary["decoded_image_count"], 4)
        self.assertEqual(summary["exact_duplicate_group_count"], 1)
        self.assertEqual(summary["perceptual_same_hash_group_count"], 1)
        groups = {
            (group["split"], group["class_label"]): group
            for group in summary["groups"]
        }
        self.assertEqual(groups[("train", "Alternaria")]["exact_unique_images"], 2)
        self.assertEqual(groups[("test", "Healthy")]["decoded_images"], 1)

    def test_scans_one_level_of_nested_zip_without_extracting(self) -> None:
        nested_bytes = io.BytesIO()
        with zipfile.ZipFile(nested_bytes, "w") as nested:
            nested.writestr(
                "Cotton_Original_Dataset/Alternaria/a.png",
                _png_bytes((35, 120, 45)),
            )

        with tempfile.TemporaryDirectory() as directory:
            archive_path = Path(directory) / "outer.zip"
            with zipfile.ZipFile(archive_path, "w") as archive:
                archive.writestr(
                    "source/Cotton_Original_Dataset.zip",
                    nested_bytes.getvalue(),
                )
            manifest = inspect_archives([archive_path])

        self.assertEqual(manifest["summary"]["decoded_image_count"], 1)
        self.assertEqual(
            manifest["records"][0]["class_label"],
            "Alternaria",
        )
        self.assertIn("Cotton_Original_Dataset.zip", manifest["records"][0]["container"])

    def test_scans_existing_dataset_directory(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "prepared"
            class_directory = root / "cotton_healthy"
            class_directory.mkdir(parents=True)
            (class_directory / "sample.png").write_bytes(
                _png_bytes((35, 120, 45))
            )

            manifest = inspect_archives([], [root])

        self.assertEqual(manifest["summary"]["decoded_image_count"], 1)
        self.assertEqual(manifest["records"][0]["class_label"], "cotton_healthy")
        self.assertIsNone(manifest["records"][0]["split"])

    def test_directory_parser_records_split_and_class_for_split_first_layout(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / "cotton_dataset"
            samples = {
                ("Train", "Alternaria", "train.png"): (35, 120, 45),
                ("Validation", "Alternaria", "validation.png"): (50, 130, 55),
                ("Test", "Healthy", "test.png"): (180, 180, 180),
            }
            for parts, color in samples.items():
                image_path = root.joinpath(*parts)
                image_path.parent.mkdir(parents=True, exist_ok=True)
                image_path.write_bytes(_png_bytes(color))

            manifest = inspect_archives([], [root])

        records = {
            (record["split"], record["class_label"]): record
            for record in manifest["records"]
        }
        self.assertEqual(set(records), {
            ("train", "Alternaria"),
            ("validation", "Alternaria"),
            ("test", "Healthy"),
        })
        self.assertTrue(all(
            record["label_status"] == "unverified_folder_label"
            for record in records.values()
        ))
        self.assertTrue(all(
            record["training_eligibility"] == "not_assessed"
            for record in records.values()
        ))

    def test_rejects_archive_path_traversal(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            archive_path = Path(directory) / "unsafe.zip"
            with zipfile.ZipFile(archive_path, "w") as archive:
                archive.writestr("../outside.png", _png_bytes((10, 10, 10)))

            with self.assertRaisesRegex(ValueError, "Unsafe archive member path"):
                inspect_archives([archive_path])


if __name__ == "__main__":
    unittest.main()
