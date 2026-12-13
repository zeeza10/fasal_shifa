# Dataset Class Distribution Report

**Audit date:** 2026-12-13  
**Approved classes for training:** None

This report reproduces counts from the old archive index and historical
prepared-folder manifest. The counts are **not verified ground truth** and do
not imply permission to train. Original files, authoritative label maps, and
rights evidence remain incomplete. See the [master clearance report](./DATASET_LICENSING_AND_CLEARANCE_MASTER_REPORT.md).

## Local archive folder counts

| Archive | Original folder label | Files | Notes |
|---|---|---:|---|
| `wfd_dataset.zip` | `unlabeled` | 2,414 | No label mapping found; not a wheat-disease class. |
| `Cotton_Crop_Dataset.zip` | Fusarium | 39 | Source and diagnostic meaning unverified. |
| `Cotton_Crop_Dataset.zip` | Healthy cotton leaf | 501 | Folder label only; duplicates present. |
| `Cotton_Crop_Dataset.zip` | Healthy cotton plant | 498 | Whole-plant vs leaf domain differs. |
| `Cotton_Crop_Dataset.zip` | Mealybug | 30 | Pest label, not a crop disease class. |
| `Cotton_Crop_Dataset.zip` | american bollworm | 38 | Pest label, not a crop disease class. |
| `Cotton_Crop_Dataset.zip` | diseased cotton leaf | 357 | Disease unspecified. |
| `Cotton_Crop_Dataset.zip` | diseased cotton plant | 918 | Disease unspecified; whole-plant imagery. |
| `Cotton_Crop_Dataset.zip` | red anti | 3 | Meaning not established. |
| `Cotton_Crop_Dataset.zip` | thrips | 14 | Pest label, not a crop disease class. |
| Cotton leaf disease archive, original folders | Alternaria Leaf Spot | 173 | Folder name only; no source license or independent label review. |
| Cotton leaf disease archive, original folders | Bacterial Blight | 218 | Same limitation. |
| Cotton leaf disease archive, original folders | Fusarium Wilt | 337 | Same limitation. |
| Cotton leaf disease archive, original folders | Healthy Leaf | 333 | Same limitation. |
| Cotton leaf disease archive, original folders | Verticillium Wilt | 312 | Same limitation. |
| Cotton leaf disease archive, augmented folders | aug_Alternaria_Leaf | 987 | Pre-augmented; exclude as independent samples. |
| Cotton leaf disease archive, augmented folders | aug_Bacterial_Blight | 1,027 | Pre-augmented; exclude as independent samples. |
| Cotton leaf disease archive, augmented folders | aug_Fusarium_Wilt | 957 | Pre-augmented; exclude as independent samples. |
| Cotton leaf disease archive, augmented folders | aug_Healthy_Leaf | 1,015 | Pre-augmented; exclude as independent samples. |
| Cotton leaf disease archive, augmented folders | aug_Verticillium_Wilt | 977 | Pre-augmented; exclude as independent samples. |

## Historical prepared-folder counts

| Prepared folder label | Files | Exact unique | Source/label concern |
|---|---:|---:|---|
| `cotton_alternaria_leaf_spot` | 25 | 19 | Source card describes mixed real and synthetic content; provenance not mapped per image. |
| `cotton_bacterial_blight` | 250 | 250 | Counts match one card class, but file-level source/license records are absent. |
| `cotton_healthy` | 257 | 257 | Same source-mapping limitation. |
| `cotton_leaf_curl_disease` | 431 | 431 | Same source-mapping limitation. |
| `lemon_black_spot` | 190 | 190 | Counts match general citrus card; not established as lemon-specific. |
| `lemon_canker` | 241 | 241 | Same citrus-to-lemon mismatch. |
| `lemon_greening` | 220 | 220 | Same citrus-to-lemon mismatch. |
| `lemon_healthy` | 290 | 290 | Not reconciled with lemon card's 210 raw healthy examples. |
| `maize_common_rust` | 100 | 100 | Numeric-label source and authoritative mapping absent. |
| `maize_gray_leaf_spot` | 2,395 | 2,379 | Source and per-image provenance not retained. |
| `maize_healthy` | 1,859 | 1,859 | Source mapping and sample overlap unverified. |
| `maize_northern_leaf_blight` | 100 | 100 | Existing source map is not authoritative; Mendeley class says Corn Leaf Blight. |
| `sugarcane_healthy` | 430 | 430 | Counts match one card class; no source groups. |
| `sugarcane_red_rot` | 197 | 132 | 65 repeated copies beyond exact-unique images. |
| `sugarcane_rust` | 314 | 284 | Counts map to BrownRust; duplicates and label mapping need review. |
| `sugarcane_smut` | 316 | 316 | Source mapping, labels, and image rights unverified. |
| `wheat_healthy` | 2,705 | 2,216 | Source mapping absent; exact duplicates present. |
| `wheat_powdery_mildew` | 442 | 435 | Source annotations are bounding boxes; not independently reviewed whole-image labels. |
| `wheat_rust` | 17,716 | 11,783 | Severity labels collapsed; exact source labels include `S` in current HF metadata. |
| `wheat_septoria_leaf_blotch` | 97 | 97 | Original source/license and expert review not documented in prepared manifest. |

No rice class or rice image source was found. All historical prepared-folder
counts are from [`DATASET_COMPLETION_REPORT.md`](./DATASET_COMPLETION_REPORT.md);
the current workspace does not contain the corresponding `fasal_dataset`
image directory.
