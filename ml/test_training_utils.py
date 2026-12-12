import json
import tempfile
import unittest
from pathlib import Path

from ml.training_utils import load_training_config


class TrainingConfigTests(unittest.TestCase):
    def test_default_and_cli_overrides_are_reproducible(self) -> None:
        config = load_training_config(
            None,
            {"epochs": 12, "batch_size": None, "seed": 7, "min_images": None},
        )

        self.assertEqual(config["epochs"], 12)
        self.assertEqual(config["batch_size"], 32)
        self.assertEqual(config["seed"], 7)
        self.assertEqual(config["augmentation"]["rotation_factor"], 0.08)

    def test_json_config_and_cli_values_merge_with_cli_precedence(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "config.json"
            path.write_text(
                json.dumps({"epochs": 8, "batch_size": 16}),
                encoding="utf-8",
            )
            config = load_training_config(path, {"epochs": 10})

        self.assertEqual(config["epochs"], 10)
        self.assertEqual(config["batch_size"], 16)

    def test_rejects_unknown_keys_and_invalid_values(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "config.json"
            path.write_text(json.dumps({"optimizer": "unknown"}), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "Unknown training config keys"):
                load_training_config(path, {})

            path.write_text(json.dumps({"epochs": 0}), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "must be positive"):
                load_training_config(path, {})

            path.write_text(json.dumps({"seed": -1}), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "non-negative"):
                load_training_config(path, {})


if __name__ == "__main__":
    unittest.main()
