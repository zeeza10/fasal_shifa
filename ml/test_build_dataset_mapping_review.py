import unittest

from ml.build_dataset_mapping_review import build_review_rows


class DatasetMappingReviewTests(unittest.TestCase):
    def setUp(self) -> None:
        self.mapping = {
            "datasets": [
                {
                    "source_id": "cotton_leaf_original",
                    "archive": "cotton_outer.zip",
                    "container": "Cotton_Original_Dataset.zip",
                    "classes": [
                        {
                            "source_label": "Alternaria Leaf Spot",
                            "canonical_id": "cotton__alternaria_leaf_spot",
                            "mapping_status": "candidate_requires_expert_review",
                        }
                    ],
                },
                {
                    "source_id": "cotton_crop_mixed",
                    "archive": "cotton_crop.zip",
                    "classes": [
                        {
                            "source_label": "Fusarium",
                            "canonical_id": None,
                            "mapping_status": "unresolved_generic_disease_label",
                        }
                    ],
                },
                {
                    "source_id": "wfd_unlabeled",
                    "archive": "wfd.zip",
                    "classes": [],
                },
            ]
        }

    def test_nested_source_mapping_is_scoped_to_original_container(self) -> None:
        qc = {
            "records": [
                {
                    "archive": "cotton_outer.zip",
                    "container": "cotton_outer.zip!Cotton_Original_Dataset.zip",
                    "member": "Alternaria/a.jpg",
                    "class_label": "Alternaria Leaf Spot",
                    "status": "ok",
                    "origin": "originality_unverified",
                    "sha256": "a" * 64,
                }
            ]
        }
        rows, summary = build_review_rows(qc, self.mapping)
        self.assertEqual(rows[0]["source_id"], "cotton_leaf_original")
        self.assertEqual(rows[0]["candidate_class_id"], "cotton__alternaria_leaf_spot")
        self.assertEqual(rows[0]["review_action"], "human_label_and_rights_review_required")
        self.assertFalse(summary["training_authorized"])

    def test_augmented_images_are_excluded(self) -> None:
        qc = {
            "records": [
                {
                    "archive": "cotton_outer.zip",
                    "container": "cotton_outer.zip!Cotton_Augmented_Dataset.zip",
                    "member": "aug_Alternaria/a.jpg",
                    "class_label": "aug_Alternaria",
                    "status": "excluded_augmented",
                    "origin": "augmented",
                }
            ]
        }
        rows, _ = build_review_rows(qc, self.mapping)
        self.assertEqual(rows[0]["review_action"], "exclude_pre_augmented_pending_parentage_review")
        self.assertIsNone(rows[0]["candidate_class_id"])

    def test_unlabeled_wfd_is_quarantined(self) -> None:
        qc = {
            "records": [
                {
                    "archive": "wfd.zip",
                    "container": "wfd.zip",
                    "member": "sample.jpg",
                    "class_label": None,
                    "status": "excluded_unlabeled",
                    "origin": "originality_unverified",
                }
            ]
        }
        rows, _ = build_review_rows(qc, self.mapping)
        self.assertEqual(rows[0]["source_id"], "wfd_unlabeled")
        self.assertEqual(rows[0]["review_action"], "quarantine_unlabeled_no_inferred_label")

    def test_unresolved_label_is_not_autocorrected(self) -> None:
        qc = {
            "records": [
                {
                    "archive": "cotton_crop.zip",
                    "container": "cotton_crop.zip",
                    "member": "Fusarium/sample.jpg",
                    "class_label": "Fusarium",
                    "status": "ok",
                    "origin": "originality_unverified",
                }
            ]
        }
        rows, _ = build_review_rows(qc, self.mapping)
        self.assertIsNone(rows[0]["candidate_class_id"])
        self.assertEqual(rows[0]["review_action"], "human_label_and_rights_review_required")
        self.assertEqual(rows[0]["mapping_status"], "unresolved_generic_disease_label")

    def test_every_row_remains_blocked(self) -> None:
        rows, summary = build_review_rows({"records": [{}]}, self.mapping)
        self.assertEqual(rows[0]["training_eligibility"], "blocked_until_human_clearance")
        self.assertFalse(summary["class_labels_approved"])
        self.assertFalse(summary["images_modified"])


if __name__ == "__main__":
    unittest.main()
