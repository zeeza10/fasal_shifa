"""Unit tests for the research-only Sugarcane training entry point.

These tests intentionally run without TensorFlow or NumPy installed.
"""
from __future__ import annotations

import unittest

from ml.train_sugarcane import CLASS_NAMES, compute_class_weights


class SugarcaneTrainingTests(unittest.TestCase):
    def test_class_order_is_stable_and_contains_eleven_unique_labels(self):
        self.assertEqual(len(CLASS_NAMES), 11)
        self.assertEqual(len(set(CLASS_NAMES)), 11)
        self.assertEqual(CLASS_NAMES[0], "sugarcane_banded_chlorosis")
        self.assertEqual(CLASS_NAMES[-1], "sugarcane_yellow_leaf")

    def test_class_weights_are_balanced_and_indexed_by_label_order(self):
        counts = {name: 100 for name in CLASS_NAMES}
        counts["sugarcane_brown_spot"] = 200
        weights = compute_class_weights(counts)
        self.assertEqual(set(weights), set(range(11)))
        self.assertAlmostEqual(weights[0], 11 / 10)
        self.assertAlmostEqual(weights[1], 11 / 20)

    def test_missing_class_is_rejected(self):
        counts = {name: 100 for name in CLASS_NAMES[:-1]}
        with self.assertRaisesRegex(ValueError, "every sugarcane class"):
            compute_class_weights(counts)

    def test_zero_count_is_rejected(self):
        counts = {name: 100 for name in CLASS_NAMES}
        counts["sugarcane_healthy"] = 0
        with self.assertRaisesRegex(ValueError, "every sugarcane class"):
            compute_class_weights(counts)


if __name__ == "__main__":
    unittest.main()
