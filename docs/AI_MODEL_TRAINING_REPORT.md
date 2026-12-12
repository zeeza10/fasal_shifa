# AI Model Training Report

## Status: NO TRAINING RUN; DEPLOYMENT BLOCKED

No model was trained, evaluated, exported, or added to app assets during this
work. The uploaded archives remain unchanged and blocked pending provenance;
they were not used for training, validation, testing, or evaluation.

## Training infrastructure

- Disease classifier: MobileNetV2 transfer-learning experiment with 20
  advisory labels, 224x224 RGB float32 inputs, and `pixel / 127.5 - 1.0`
  normalization.
- Plant/non-plant classifier: separate two-class MobileNetV2 experiment with
  ordered labels `non_plant`, `plant`; confidence thresholds remain unset until
  calibration.
- Both require an explicit group-disjoint train/validation/test manifest and
  reject exact duplicate bytes, unsafe/missing paths, incomplete manifest
  coverage, class-directory mismatches, and source groups crossing splits.
- The manifest validator records per-image SHA-256 values plus dataset-content
  and manifest hashes.
- Training parameters are resolved from a JSON config plus CLI overrides and
  persisted with the run. Best checkpoints are selected on validation data.
- Evaluation is run only on the held-out test split and records per-class
  precision, recall, F1, and confusion matrix.
- TFLite export validates CPU interpreter tensor shape/dtype and compares
  predictions to the selected Keras checkpoint before writing the artifact.
- Artifacts are research-only and are not written into app assets.

The pipeline does not certify licensing, expert label quality, group-ID
truthfulness, or Pakistan field representativeness. It has not been run because
no verified dataset and split manifest are available. The 100-image training
minimum is a preflight threshold, not a launch-quality recommendation.

## Prepared-folder counts

The exact-unique counts are documented in
[MODEL_CAPABILITY_MATRIX.md](MODEL_CAPABILITY_MATRIX.md) and
[DATASET_COMPLETION_REPORT.md](DATASET_COMPLETION_REPORT.md). Cotton Alternaria
has 19 and Wheat Septoria has 97; both are below the current preflight
minimum. Other classes meeting the count remain `MODEL_NOT_TRAINED` because
the data is not cleared and no model exists.

## Decision

Do not train on the uploaded ZIPs or claim model accuracy. Continue only after
source, commercial/redistribution rights, authoritative labels, expert review,
and group metadata are verified. No performance numbers are available; all
model evaluation results are N/A.
