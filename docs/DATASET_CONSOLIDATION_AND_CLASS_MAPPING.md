# Dataset Consolidation and Class Mapping Plan

**Status: REVIEW REQUIRED — NOT APPROVED FOR TRAINING**

This plan defines how the three supplied Google Drive ZIP archives are to be consolidated. It is based on the QC report generated locally on 2026-12-16. It does not certify image ownership, license scope, class correctness, or training permission.

## Non-negotiable rules

- Keep the original ZIP archives immutable. Do not overwrite, rename, or delete source files.
- Do not extract images into a model training directory during this review phase.
- Preserve every source class label verbatim in the audit record.
- Do not merge classes merely because their names look similar.
- Keep pre-augmented images separate from original photographs.
- Do not use the source archive's existing train/val/test folders as approved splits. Exact duplicates already cross split boundaries, and farm/plant/session group IDs are absent.
- Do not train either model until a human-reviewed clearance record matches the final dataset digest and exact class list.

The machine-readable proposed map is `ml/configs/gdrive_dataset_class_mapping.json`.

## 1. Cotton Leaf Image Dataset for Disease Classification

The nested `Cotton_Original_Dataset.zip` contains 1,373 decoded images across five source folders. Its class-local exact-unique counts total 1,174. These five labels are the strongest candidate for a first cotton disease review corpus:

| Source label (preserve exactly) | Candidate canonical ID | Decoded | Class-local exact unique |
|---|---|---:|---:|
| Alternaria Leaf Spot | `cotton__alternaria_leaf_spot` | 173 | 173 |
| Bacterial Blight | `cotton__bacterial_blight` | 218 | 195 |
| Fusarium Wilt | `cotton__fusarium_wilt` | 337 | 321 |
| Healthy Leaf | `cotton__healthy_leaf` | 333 | 174 |
| Verticillium Wilt | `cotton__verticillium_wilt` | 312 | 311 |

These are **candidate mappings only**. A qualified crop reviewer must confirm that folder labels match the visible symptoms and that healthy examples are genuinely healthy cotton leaves. The duplicate-heavy Healthy Leaf and Bacterial Blight folders require exact-duplicate reconciliation before any curated count is reported.

The nested `Cotton_Augmented_Dataset.zip` has 4,963 pre-augmented files. Keep all of them excluded from the original-image pool until the augmentation method, parent-image links, and rights to create/use derivatives are documented. Augmented variants must never be counted as independent source photographs or split across train/validation/test.

## 2. Cotton_Crop_Dataset.zip

This archive has 2,398 decoded images and nine source labels. It is a **separate review corpus**, not an extension of the five-class Cotton Leaf dataset.

| Exact source label | QC files | Mapping decision |
|---|---:|---|
| Fusarium | 39 | Unresolved generic disease name. Do not silently map to Fusarium Wilt. |
| Healthy cotton leaf | 501 | Possible semantic match to `cotton__healthy_leaf`; merge only after expert review and source/duplicate reconciliation. |
| Healthy cotton plant | 498 | Keep separate pending decision on whole-plant versus leaf imagery and task scope. |
| Mealybug | 25 | Pest label; exclude from disease classifier. |
| american bollworm | 38 | Pest label; preserve spelling in source record; exclude from disease classifier. |
| diseased cotton leaf | 357 | Broad symptom label, not a specific diagnosis; do not map to a named disease. |
| diseased cotton plant | 918 | Broad symptom label, not a specific diagnosis; do not map to a named disease. |
| red anti | 3 | Ambiguous source label; do not autocorrect or infer the intended pest. |
| thrips | 14 | Pest label; exclude from disease classifier. |

The archive's existing train/val/test layout is retained only as source metadata. QC found cross-split exact duplicates, so the supplied split assignment is not accepted for evaluation. New group-safe splits must be generated only after source groups and labels are reviewed.

## 3. wfd_dataset.zip

The archive contains 2,414 indexed images without class labels. Keep it in an **unlabeled quarantine**. Do not assign labels using filenames, visual guesses, or a model's own predictions. Reconsider only after source provenance and qualified annotation/adjudication are available.

## 4. Duplicate and count interpretation

The combined QC inventory reported:

- 11,148 indexed image files.
- 3,771 decoded labeled images.
- 3,524 exact-unique decoded images across sources.
- 244 exact-duplicate groups / 247 duplicate files beyond unique copies.
- 27 cross-class exact-duplicate groups.
- 3 cross-split exact-duplicate groups.
- 55 perceptual candidate pairs requiring manual review.
- 0 corrupt or skipped images in this QC run.
- License status: not verified.

The 3,524 figure is an inventory-level exact-unique count, **not** an approved training count. Do not derive a final class total by simply adding per-folder unique counts: cross-class duplicate copies must be resolved. Perceptual matches are candidates, not automatic duplicates.

## 5. Consolidation workflow

1. Preserve all three ZIPs and their hashes as immutable source inputs.
2. Complete the source/rights-holder/license and attribution register for each archive and nested archive.
3. Confirm whether commercial/research training, modification, redistribution, and derivative use are permitted.
4. Have a qualified crop reviewer approve or reject source labels and document uncertainty.
5. Review exact duplicates, especially cross-class and cross-split groups. Resolve label conflicts without deleting the source files.
6. Review all reported perceptual candidates manually.
7. Obtain original-image/farm/plot/plant/session grouping evidence. Do not invent group IDs from filenames.
8. Build a curated copy into a new, versioned dataset directory only after the preceding review gates pass. Retain a source-to-curated path and SHA-256 trace for every image.
9. Generate a fresh 70/15/15 group-safe split using `ml.create_group_split_manifest`; never reuse the supplied split labels as proof of independence.
10. Run the dataset manifest validator and record the exact content digest.
11. Obtain human clearance for that exact digest and exact class list.

## 6. Training decision

**Training remains blocked.** No images from these three archives may be passed to `ml/train_cnn.py` or `ml/train_plant_classifier.py` until the required evidence and explicit clearance exist. The plant/non-plant gate also needs its own separately sourced and reviewed plant/non-plant dataset; the cotton disease archives do not automatically satisfy that requirement.
