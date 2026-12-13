# Dataset Quality-Control Report

**Audit date:** 2026-12-13  
**Training-approved datasets:** 0  
**New QC runs on cleared data:** 0

No source passed legal clearance, so no dataset was admitted to a training
pipeline and no new image-level QC, label correction, image filtering, split
creation, or class rebalancing was performed. The figures below are the
pre-existing archive inventory/QC results from
[DATASET_COMPLETION_REPORT.md](./DATASET_COMPLETION_REPORT.md). They are
integrity findings only and do not verify rights, label correctness, or model
fitness.

## Existing aggregate QC evidence

| Measure from existing manifest | Recorded result |
|---|---:|
| Manifest version/hash | `dd67f1b0d02901bb8ed64bd3ef89de70b1b8dc4a8c17693f1439315cc6d2e2a1` |
| Records indexed | 39,723 |
| Successfully decoded | 32,346 |
| Corrupt or skipped | 0 |
| Excluded as unlabeled or pre-augmented | 7,377 |
| Exact duplicate groups | 6,448 |
| Exact-duplicate files beyond unique copies | 6,798 |
| Exact-unique decoded images | 25,548 |
| Cross-class exact-duplicate groups | 32 |
| Cross-split exact-duplicate groups | 3 |
| Cross-source exact-duplicate groups | 0 |
| Perceptual-hash candidate pairs requiring review | 2,441 |
| Perceptual-hash groups with multiple files | 6,715 |
| License status recorded by the QC manifest | `not_verified` |

“Corrupt or skipped: 0” is the old tool's recorded field; it does not mean all
files were eligible or all image content was decoded. The 7,377 excluded
records include unlabeled material and pre-augmented copies. Perceptual-hash
matches are candidates, not confirmed duplicates, and none was deleted or
merged.

## Archive-level findings available from the old report

| Source | Existing inventory | QC / label caveats |
|---|---|---|
| `wfd_dataset.zip` | 2,414 JPEG records in one unlabeled folder | No class map, source groups, or split assignment; excluded as unlabeled. |
| `Cotton_Crop_Dataset.zip` | 2,398 folder-labeled files across nine folders | 22 exact-duplicate groups, 2 cross-class groups, and 3 exact-duplicate groups across supplied train/val/test folders; labels and splits are unverified. |
| `Cotton Leaf Image Dataset for Disease Classificati.zip` | 1,373 original-folder files plus 4,963 augmented-folder files | 222 exact-duplicate groups and 25 cross-class groups in indexed contents; no source groups or trusted split assignments; augmented files are not independent originals. |
| Historical `fasal_dataset` | 28,575 historical records; physical directory is absent from the current repository | 22,024 distinct exact hashes, 5 cross-class exact-duplicate groups; source mapping incomplete and no assigned splits/groups. |

## QC gate for a future cleared dataset

After licensing approval, run the established QC tools on an immutable
acquisition and its separate processed copy. Record counts per original label,
decode failures, dimensions, image-quality distributions, exact and reviewed
near-duplicates, cross-crop contamination, source/farm/plant/session groups,
and every exclusion reason. Do not repair labels or remove data silently.
Create group-disjoint train/validation/test manifests only after rights and
labels are reviewed. The existing QC report does not satisfy these future
requirements.
