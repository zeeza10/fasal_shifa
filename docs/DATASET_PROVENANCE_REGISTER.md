# Dataset Provenance Register

For the expanded archive and Hugging Face audit, license-source distinctions,
and training-eligibility decisions, see
[DATASET_CLEARANCE_REPORT.md](./DATASET_CLEARANCE_REPORT.md).
The current crop-wide permission register is in
[DATASET_LICENSING_AND_CLEARANCE_MASTER_REPORT.md](./DATASET_LICENSING_AND_CLEARANCE_MASTER_REPORT.md).

All three user-provided ZIP archives remain unchanged in their original
locations. Their ZIP indexes and contained documentation were inspected
without extracting files. None of these archives has been used for model
training, validation, testing, or production model evaluation.

## `wfd_dataset.zip`

| Field | Verified information |
| --- | --- |
| Exact ZIP filename | `wfd_dataset.zip` |
| Original download URL | Not provided or present in the archive |
| Author or dataset owner | Not identified |
| License | Not provided; not verified |
| Commercial-use permission | Not established |
| Redistribution permission | Not established |
| Original class names | None found; archive has a single `wfd_dataset/` folder with 2,414 JPEG files |
| Authoritative label mapping | None found. No README, metadata, label, class, annotation, CSV, JSON, TXT, XML, YAML, or Markdown mapping file was present |
| Label verification method | None supplied; image filenames are hash-like and are not treated as labels |
| Verification status | **BLOCKED_PENDING_PROVENANCE** |

No Wheat Septoria or other disease labels are inferred for these files.

## `Cotton_Crop_Dataset.zip`

| Field | Verified information |
| --- | --- |
| Exact ZIP filename | `Cotton_Crop_Dataset.zip` |
| Original download URL | Not provided or present in the archive |
| Author or dataset owner | Not identified |
| License | Not provided; not verified |
| Commercial-use permission | Not established |
| Redistribution permission | Not established |
| Original class names | `Fusarium`, `Healthy cotton leaf`, `Healthy cotton plant`, `Mealybug`, `american bollworm`, `diseased cotton leaf`, `diseased cotton plant`, `red anti`, `thrips` |
| Authoritative label mapping | No separate mapping found. Train/val/test folder names are the only available class labels; labels and split provenance are unverified |
| Label verification method | None supplied; no expert label review evidence found |
| Verification status | **BLOCKED_PENDING_PROVENANCE** |

## `Cotton Leaf Image Dataset for Disease Classificati.zip`

| Field | Verified information |
| --- | --- |
| Exact ZIP filename | `Cotton Leaf Image Dataset for Disease Classificati.zip` |
| Original download URL | Not provided or present in the archive |
| Author or dataset owner | Not identified |
| License | Not provided; not verified |
| Commercial-use permission | Not established |
| Redistribution permission | Not established |
| Original class names | Nested original archive: `Alternaria Leaf Spot`, `Bacterial Blight`, `Fusarium Wilt`, `Healthy Leaf`, `Verticillium Wilt`. Nested augmented archive folders: `aug_Alternaria_Leaf`, `aug_Bacterial_Blight`, `aug_Fusarium_Wilt`, `aug_Healthy_Leaf`, `aug_Verticillium_Wilt` |
| Authoritative label mapping | No separate mapping found. Folder names are not treated as independently verified labels |
| Label verification method | None supplied; no expert label review evidence found. Augmented folders are identified by their names and are not eligible as original photographs |
| Verification status | **BLOCKED_PENDING_PROVENANCE** |

## Release and data-handling decision

Do not merge, train on, evaluate with, validate against, redistribute, or
publish results from these archives until their source, owner, license,
commercial and redistribution terms, authoritative labels, label-review
method, and source-group metadata are documented and approved. File-integrity
and duplicate inventory results in the dataset QC report do not establish
label correctness, ownership, or usage rights.
