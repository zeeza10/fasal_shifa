# Training Pipeline Status

## Safety status

The pipeline is implemented but has **not** been run on the user-provided
archives or any unverified dataset. No production model, evaluation metrics,
or deployable TFLite asset exists. The outputs produced by these scripts are
research artifacts and do not activate app diagnosis.

## Dataset manifest contract

Each dataset has one directory per class and a JSON manifest with
`schema_version: 1`. Every supported image must appear exactly once:

```json
{
  "schema_version": 1,
  "records": [
    {
      "path": "cotton_healthy/farm-001/plant-001/image-001.jpg",
      "class_name": "cotton_healthy",
      "group_id": "farm-001:plant-001",
      "split": "train"
    }
  ]
}
```

Paths are relative, use `/`, and must remain inside the dataset root. `group_id`
must represent a source group such as farm/plot/plant/session so related images
cannot cross train, validation, and test splits. The validator checks class
directories, manifest coverage, group split isolation, minimum train counts,
per-class validation/test coverage, image paths, and exact-byte duplicates.
Each image is SHA-256 hashed; a dataset-content digest and manifest digest are
recorded separately. Human review is still required to establish that group
IDs, class labels, ownership, and permissions are truthful.

`ml/create_group_split_manifest.py` can make a deterministic seeded 70/15/15
group-level assignment from a reviewed CSV with `path,class_name,group_id`
columns. It keeps every `group_id` in one split. Run the validator through a
training command after creation; it rejects a result that leaves any class
without train/validation/test coverage or required training examples. This
utility does not verify the annotations or guarantee balanced class counts.

## Training and evaluation outputs

`ml/train_cnn.py` trains the 20-class research disease model;
`ml/train_plant_classifier.py` trains a two-class research plant/non-plant
model (`non_plant`, `plant`). Both scripts support the same validated JSON
training configuration and command-line overrides:

```powershell
python -m ml.create_group_split_manifest --annotations <reviewed-annotations.csv> --output <split-manifest.json> --seed 42
python -m ml.train_cnn --data <verified-dataset-root> --split-manifest <split-manifest.json> --config <training-config.json>
python -m ml.train_plant_classifier --data <verified-plant-dataset-root> --split-manifest <plant-split-manifest.json> --config <training-config.json>
```

Training requires a complete group-safe three-way manifest and at least 100
training images in every class by default. Change the minimum only through an
approved experiment configuration; it is not evidence that the resulting
model is launch-quality.

The research output directory contains:

- The resolved `training_config.json`, dataset-content and split-manifest
  hashes, and per-split class counts.
- `checkpoints/best.keras`, selected on validation accuracy.
- `training_history.json`.
- `evaluation_report.json` computed only on the held-out `test` split, with
  per-class precision/recall/F1 and a labeled confusion matrix.
- A TFLite artifact, labels, model SHA-256, tensor contract, and Keras/TFLite
  parity result. Export stops if the CPU interpreter shape/dtype/parity check
  fails.

Preprocessing is shared with the Flutter contract: RGB, bilinear resize to
224x224, float32 values normalized as `pixel / 127.5 - 1.0`. Training outputs
are written outside app assets and marked research-only. The plant classifier
does not receive deployable confidence thresholds from training; thresholds
require separate calibration and review.

## Android inference verification

`integration_test/tflite_offline_smoke_test.dart` loads the bundled plant model
on the Android runtime, checks input/output tensor shapes and types, performs
one offline inference, and verifies finite normalized scores. It explicitly
skips while the model asset is absent; the current skip is not a pass or
evidence of Android model compatibility.

After a legally cleared, evaluated artifact is approved and bundled, run:

```powershell
flutter test integration_test/tflite_offline_smoke_test.dart -d <android-device-id>
```

Also record Android device/OS, model hash, latency, peak memory, offline
behavior, and failure handling. A real device and approved model are currently
unavailable, so those checks remain pending.
