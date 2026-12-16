# Fasal Shifa Model Training Runbook

## Current decision

**TRAINING STATUS: BLOCKED — NO DATASET APPROVED**

The current dataset approval and clearance reports dated 2026-12-13 state that no candidate dataset is approved for training. The three supplied ZIP archives also lack verified source/rights-holder records and authoritative label review. Do not extract them into the training corpus, generate training splits from them, train a model, or export a model for app use until a new human-reviewed approval record exists.

This runbook describes the controlled pipeline. It does not grant data rights or approve labels.

## Model roles

1. `ml/train_plant_classifier.py`: binary `non_plant` / `plant` gate. It is intended to reject non-plant inputs before disease classification.
2. `ml/train_cnn.py`: 20-class crop/disease classifier. It must only receive the exact approved class set declared in the script and an approved dataset.

These are separate models and require separate, matching approval records and split manifests.

## Required dataset layout

For each model, prepare a dedicated dataset root with exactly one directory per declared class:

- Plant gate: `non_plant/`, `plant/`
- Disease classifier: the 20 class directory names in `ml/train_cnn.py`

Only original, source-traceable images with reviewed labels belong in these roots. Do not include pre-augmented copies as independent originals. Keep raw archives immutable and separate from curated training data.

## Required evidence before training

For every image, maintain a reviewed annotation/provenance row with at least:

- relative image path
- class name approved by a qualified crop reviewer
- source group ID (farm/plant/session/source image group)
- original source or rights-holder reference
- license/permission evidence and attribution requirements
- original-vs-augmented status
- label reviewer and review status

A class-folder name alone is not sufficient evidence of label correctness. Hash-based duplicate detection does not establish ownership or diagnosis.

## Controlled pipeline

1. Inventory ZIP contents without extraction using `ml/dataset_qc.py`.
2. Resolve source, rights holder, license scope, attribution and commercial-use terms. Record a human-reviewed decision.
3. Review labels and map only supported source labels to the exact model class names.
4. Curate original images into the model-specific class directory structure.
5. Run image decoding, dimensions, corruption and duplicate QC. Manually review perceptual-hash candidates.
6. Create `path,class_name,group_id` annotations. A source group must represent genuinely related images that must remain together.
7. Create a deterministic group-safe manifest:
   `py -3.11 -m ml.create_group_split_manifest --annotations <reviewed.csv> --output <split_manifest.json> --seed 42`
8. Validate the manifest and compute the exact dataset digest through `ml/group_split.py`.
9. Obtain a human-reviewed clearance JSON for this exact dataset digest and exact class list. The clearance gate requires:
   - `schema_version: 1`
   - `decision: APPROVED_FOR_TRAINING`
   - exact `dataset_sha256`
   - exact `approved_classes`
   - `permitted_uses` containing `research_training`
   - non-empty `evidence`
   - `reviewed_by` and `reviewed_at`
10. Run unit tests and the training command only after all prior gates pass.
11. Evaluate only on the held-out test split. Review per-class precision/recall/F1, confusion matrix, class support, calibration and field performance.
12. Export TFLite only as a research artifact, verify Keras/TFLite parity, and keep it out of the production app until separate deployment approval and field validation.

## Training commands (only after approval)

Plant/non-plant gate:

```powershell
py -3.11 -m unittest ml.test_training_clearance ml.test_training_utils ml.test_group_split
py -3.11 -m ml.train_plant_classifier --data <plant_gate_dataset> --split-manifest <plant_gate_split.json> --clearance <plant_gate_clearance.json> --output ml/artifacts/plant_classifier
```

20-class disease model:

```powershell
py -3.11 -m unittest ml.test_training_clearance ml.test_training_utils ml.test_group_split
py -3.11 -m ml.train_cnn --data <disease_dataset> --split-manifest <disease_split.json> --clearance <disease_clearance.json> --output ml/artifacts/disease_classifier
```

Do not replace placeholders with the current ZIP archives while their clearance status remains blocked.

## Fail-closed behavior

Both training entry points require `--clearance`. The clearance record must match the validated dataset SHA-256 and exact class list. A missing, blocked, stale or mismatched approval must stop training before output directories or model artifacts are created.

## Current next action

Continue source/rights-holder and label review for each archive independently. The unlabeled WFD archive must remain excluded until an authoritative label map and source provenance are obtained. The cotton archives must remain excluded until original-image rights, class definitions and supplied split leakage are resolved. Do not infer wheat disease labels from filenames or visual guesses.
