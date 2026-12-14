# TFLite Classification Engine

## Purpose

`TfliteClassificationEngine` is the shared, metadata-gated TensorFlow Lite
runtime for crop identification and crop-disease classification. It uses the
same preprocessing contract as the plant-screening service:

- RGB image input, resized to 224 x 224.
- Float32 tensor shape: [1, 224, 224, 3].
- Normalization: pixel / 127.5 - 1.0.
- One float32 output tensor with one probability per declared label.

## Model contract requirements

The selected section in `assets/models/model_contract.json` must declare:

- `asset`: bundled TFLite asset path.
- `version`: non-empty model version.
- `output_labels`: unique ordered labels, or `labels`: bundled newline-delimited labels file.
- `minimum_confidence`: calibrated threshold greater than 0.5 and no greater than 1.

The root contract must set `deployment_status` to
`validated_for_in_app_screening`. Research-only or unavailable models are
refused. Tensor shape, dtype, probability range, and probability sum are
checked at runtime.

## Example usage after an artifact is approved

```dart
final cropEngine = TfliteClassificationEngine(
  modelContractAsset: 'assets/models/model_contract.json',
  modelSection: 'crop_identifier',
);
final cropResult = await cropEngine.classify(imageBytes);
if (cropResult.accepted) {
  final cropId = cropResult.best!.label;
}
```

The same engine can be configured with `modelSection: 'disease_classifier'`
once the crop-specific disease model, labels, calibrated threshold, and
contract are approved.

## Current project state

This is runtime infrastructure only. The current checked-in model contract
still declares `deployment_status: not_available`; crop and disease model
versions, thresholds, and trained TFLite artifacts are absent. Therefore this
engine cannot currently return a diagnosis. It intentionally does not fall
back to demo predictions, image-color heuristics, or hardcoded labels.

The dataset clearance report currently approves no dataset for training.
Do not run training against blocked or pending-review sources. Once a source
has documented rights, provenance, expert-reviewed labels, duplicate review,
and group-disjoint splits, a separate approval must update the model contract
only after held-out evaluation, calibration, and field validation are complete.

## Required validation before app integration

- Add tests for contract rejection, missing assets, invalid tensor shapes,
  non-finite outputs, invalid probability distributions, and threshold
  abstention.
- Run Flutter analyzer and unit tests.
- Run Android integration tests on actual plant images and non-plant controls.
- Record model SHA-256, dataset and manifest hashes, label order, evaluation
  metrics, calibration, and device latency.
- Keep the final Android diagnosis path disabled until every required stage
  has an approved artifact.
