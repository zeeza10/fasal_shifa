# Model Evaluation Report

## Status: BLOCKED — no trained model to evaluate

The 2026-12-13 licensing gate found no dataset approved for training. No
acquisition, training, or evaluation was started; see the
[dataset training approval report](./DATASET_TRAINING_APPROVAL_REPORT.md).

No model was trained, so accuracy, per-class precision/recall/F1, confusion,
calibration, out-of-distribution performance, Android latency, and memory use
are **N/A**, not zero. No classifier performance is claimed.

The training pipeline now requires a group-safe train/validation/test
manifest. Validation is used for model selection; the independent `test` split
is used only for evaluation. Each run records image-content and manifest
hashes. The report contains per-class metrics and a confusion matrix. TFLite
export compares a held-out test sample against the selected Keras checkpoint
and blocks export on shape/dtype/parity failure. None of these steps has been
run because no verified dataset manifest is available.

## Required evidence before enabling diagnosis

1. Establish dataset source, usage rights, image-level labels, expert review,
   and farm/plant/session groups.
2. Keep an external Pakistan field set untouched by training, selection, and
   calibration; report its exact provenance and hashes.
3. Report overall and per-class precision, recall, F1, confusion matrix,
   sensitivity/specificity, confidence calibration, and false-positive rates.
4. Evaluate people, faces, animals, vehicles, buildings, food, unrelated
   photographs, unsupported crops, low-quality images, and out-of-distribution
   inputs using licensed examples.
5. Calibrate thresholds separately from the held-out field test; report
   uncertainty and abstention behavior.
6. Verify TFLite parity, Android offline operation, latency, peak memory,
   model size, and runtime failure handling on supported devices.
7. Publish dataset and model versions/hashes, exact split manifests, test
   procedures, and limitations.

Current automated tests validate fail-closed interfaces and synthetic image
quality checks. The fake plant-classifier backends in interface tests are not
classifier evidence and do not prove that the app rejects real non-plant
images.
