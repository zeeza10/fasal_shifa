# Sugarcane 11-class training runbook

## Scope

This is a research-only training route for the 11 labels reported by the
Sugarcane mirror audit. It is separate from the 20-class multi-crop model.
The class directories must be named exactly as listed in
`ml/train_sugarcane.py`.

| Directory | Source label in the mirror |
| --- | --- |
| `sugarcane_banded_chlorosis` | Banded Chlorosis |
| `sugarcane_brown_spot` | Brown Spot |
| `sugarcane_brown_rust` | BrownRust |
| `sugarcane_dried` | Dried |
| `sugarcane_grassy_shoot` | Grassy shoot |
| `sugarcane_healthy` | Healthy |
| `sugarcane_pokkah_boeng` | Pokkah Boeng |
| `sugarcane_sett_rot` | Sett Rot |
| `sugarcane_smut` | Smut |
| `sugarcane_viral_disease` | Viral Disease |
| `sugarcane_yellow_leaf` | Yellow Leaf |

## Mandatory gate before any run

The mirror is still pending legal/source clarification because the cited
Mendeley records disagree on image count and creator metadata. Do not download,
prepare, or train it for this project until the dataset owner/rightsholder
clarifies the authoritative release, image ownership, and applicable license
scope in writing. A repository-level CC BY statement is not by itself proof
that every mirrored image is authorized.

Before training, also require:

- reviewed image-level labels and source/farm/plant/session group identifiers;
- an approved annotation/release manifest and permission record;
- exact duplicate and near-duplicate review, including cross-label conflicts;
- a group-isolated train/validation/test manifest with every class represented
  in each split and at least 100 train images per class;
- a separate, untouched Pakistan field evaluation set.

The 100-image setting is only a development preflight threshold, not a claim of
sufficient data or model quality.

## Expected prepared data layout

Each class directory contains its reviewed images, optionally nested by
source group. The manifest CSV used by
`ml/create_group_split_manifest.py` must have `path,class_name,group_id`
columns. Paths are relative to the dataset root and use forward slashes.

Example:

```text
private_data/sugarcane_11/
  sugarcane_banded_chlorosis/
  sugarcane_brown_spot/
  sugarcane_brown_rust/
  sugarcane_dried/
  sugarcane_grassy_shoot/
  sugarcane_healthy/
  sugarcane_pokkah_boeng/
  sugarcane_sett_rot/
  sugarcane_smut/
  sugarcane_viral_disease/
  sugarcane_yellow_leaf/
```

Do not commit private images, farm coordinates, farmer identities, or
permission records to the public repository.

## Commands after written clearance and reviewed data preparation

Run from the repository root:

First generate the split manifest, then run a no-training preflight. The
preflight validates every image, group boundary, duplicate hash, and per-class
split coverage, and prints the exact dataset hash:

```powershell
py -3.11 -m ml.create_group_split_manifest --annotations private_data/sugarcane_11/reviewed_annotations.csv --output private_data/sugarcane_11/split_manifest.json --seed 42
py -3.11 -m ml.train_sugarcane --data private_data/sugarcane_11/images --split-manifest private_data/sugarcane_11/split_manifest.json --config ml/configs/sugarcane_training.json --preflight-only
```

Only after an authorized human reviewer verifies the source rights, permission
scope, consent, labels, privacy, quality, and exact dataset version, create a
private `private_data/sugarcane_11/training_clearance.json` record. Its
`dataset_sha256` must exactly match the preflight output and its classes must
match all 11 trainer labels:

```json
{
  "schema_version": 1,
  "decision": "APPROVED_FOR_TRAINING",
  "dataset_sha256": "REPLACE_WITH_EXACT_PREFLIGHT_HASH",
  "approved_classes": [
    "sugarcane_banded_chlorosis",
    "sugarcane_brown_spot",
    "sugarcane_brown_rust",
    "sugarcane_dried",
    "sugarcane_grassy_shoot",
    "sugarcane_healthy",
    "sugarcane_pokkah_boeng",
    "sugarcane_sett_rot",
    "sugarcane_smut",
    "sugarcane_viral_disease",
    "sugarcane_yellow_leaf"
  ],
  "permitted_uses": ["research_training"],
  "evidence": ["REPLACE_WITH_VERIFIABLE_PERMISSION_AND_REVIEW_REFERENCES"],
  "reviewed_by": "REVIEWER_IDENTIFIER",
  "reviewed_at": "YYYY-MM-DD"
}
```

This file is a human attestation, not an automatic legal determination. Do not
fill it with placeholder values or approve the currently pending mirror.
Keep the actual clearance evidence private and never commit it to Git.

Only then start training:

```powershell
py -3.11 -m ml.train_sugarcane --data private_data/sugarcane_11/images --split-manifest private_data/sugarcane_11/split_manifest.json --config ml/configs/sugarcane_training.json --clearance private_data/sugarcane_11/training_clearance.json
```

The trainer writes research artifacts under
`ml/artifacts/sugarcane_11_class`, including a held-out test report, training
history, hashes, labels, a TFLite file, and a Keras/TFLite parity result.
Artifacts are not automatically copied into Flutter assets and do not activate
diagnosis.

## What this trainer does not establish

It does not establish data rights, label correctness, Pakistan field accuracy,
confidence calibration, out-of-distribution rejection, or production
readiness. Do not change `assets/models/model_contract.json` to enable this
model until those independent gates pass.
