# AI Engineering Status

## Release status: NOT READY

Fasal Shifa currently provides offline crop/disease advisory content and
photo-quality checks. It does **not** provide an operational AI disease
diagnosis or reliable plant/non-plant rejection. No verified model is bundled,
and no disease or plant classifier was trained in this sprint.

## Current safeguards

- Camera and gallery photos are validated before they are shown in the leaf
  preview and use the same image inspection and detector path.
- Android ML Kit face detection rejects photos in which it detects a face.
  This is a face-only safety check, not a plant classifier; it cannot establish
  that a face-free image contains a plant. A real face photo was rejected in
  the Android emulator integration test; the UI also showed the rejection,
  kept the preview empty, and left diagnosis disabled. See
  [the emulator screenshot](../artifacts/scan-face-rejected-emulator.png).
- Missing plant model, model loading/inference errors, invalid outputs, and
  model-version mismatches fail closed as unavailable or inconclusive.
- Green-pixel heuristics are not used to identify plants.
- Other non-plant images (including bodies without detected faces, animals,
  vehicles, buildings, food, and unrelated objects) cannot be reliably
  rejected without a trained, version-checked plant/non-plant classifier.
- The scan screen states that disease diagnosis is unavailable for the
  selected crop; photo-quality checks are not a diagnosis.
- Unknown disease identifiers and unregistered model versions cannot be saved
  as confirmed scan records.
- Advisory library content is reference material and must not be interpreted
  as an AI prediction.

## Model and pipeline status

| Component | Status |
| --- | --- |
| Plant/non-plant interface and TFLite adapter | Implemented; deployment blocked without a verified artifact |
| Leaf localization and crop identification | Not implemented; no models |
| Disease capability registry | Implemented; no disease class is operational |
| Group-safe manifest validation and exact-byte duplicate rejection | Implemented |
| Dataset-content version hashing and training configuration | Implemented |
| Checkpoints and held-out test metrics/confusion matrix | Implemented in training scripts; no run performed |
| TFLite export and conversion-parity check | Implemented in training scripts; no artifact exported |
| Android model smoke test | Added; intentionally skips while the model asset is absent |
| Independent Pakistan field validation | Not available |

Dataset ZIP archives remain unchanged and blocked pending documented ownership,
license, label mapping, and provenance. Their contents were not used for
training, validation, testing, or evaluation.

## Before launch

Resolve each item in [RELEASE_BLOCKERS.md](RELEASE_BLOCKERS.md). The class-level
status and known unique-image counts are in
[MODEL_CAPABILITY_MATRIX.md](MODEL_CAPABILITY_MATRIX.md); reproducible training
steps are in [TRAINING_PIPELINE_STATUS.md](TRAINING_PIPELINE_STATUS.md).
