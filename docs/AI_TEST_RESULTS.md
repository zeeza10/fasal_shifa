# AI and Image-Validation Test Results

## Automated checks

| Check | Result |
| --- | --- |
| `flutter analyze` | Passed — no issues found |
| `flutter test` | Passed — all 34 tests passed |
| Structured response fields and no-image handling | Passed |
| Corrupt image and minimum-resolution rejection | Passed |
| Dark, overexposed, and blurry image rejection | Passed |
| Clear synthetic image with missing models | Passed — remains inconclusive with no labels, probabilities, model version, or history record |
| Legacy record provenance defaults | Passed — old records remain unverified |
| Unknown crop preservation | Passed — retained as unknown and cannot be considered a diagnosis |
| Unknown disease lookup | Passed — no fallback to Cotton Healthy |
| Unverified history/sync/PDF protections | Passed |
| Sync requires explicit consent and bearer authentication | Passed — no HTTP request is made without both |
| Sync rejects cleartext HTTP | Passed |
| Configured sync uses HTTPS endpoint and bearer header | Passed with a mocked HTTP client |
| Sync payload excludes local image paths and sync-state fields | Passed |
| Bilingual app widget and existing PDF smoke tests | Passed |

The synthetic image tests validate deterministic technical checks only. They
are not a substitute for real leaf, plant/non-plant, animal, object, or
out-of-distribution evaluation.

## Dataset and training-pipeline tests

| Check | Result |
| --- | --- |
| `python -m unittest discover -s ml -p 'test_*.py' -v` | Passed — all 15 tests |
| ZIP traversal rejection and nested ZIP inventory | Passed |
| Group split manifest source-leakage and exact-duplicate checks | Passed |
| Training CLI help/import | Passed; no training was started |
| Python syntax compilation | Passed |

## Not tested / not claimed

- Plant-vs-non-plant classifier: no model exists.
- Leaf localization: no model exists.
- Crop classification: no model exists.
- Disease accuracy, calibration, or class-specific thresholds: no trained
  disease model exists.
- General plant/non-plant classification and rejection of animals, bodies
  without detectable faces, vehicles, buildings, and unrelated objects: no
  trained classifier or licensed negative test corpus exists. Android ML Kit
  face detection is a limited safety check, not a plant classifier.
- Pakistan field sensitivity, specificity, and false-positive rates: no
  independent field test set exists.

## Build and launch readiness

The current app is a development build with a safe photo-quality precheck and
offline advisory library. It is not a production disease detector. The Android
debug APK build passed and produced
`build/app/outputs/flutter-apk/app-debug.apk` (approximately 211 MiB). Debug
build success does not resolve missing models, data rights, field validation,
or release-signing requirements.

## Android emulator verification

The Android debug app was installed and launched on `emulator-5554`. Selecting
a real human-face photograph from the Android photo picker ran the app's
gallery validation flow: ML Kit detected the face, the app displayed the
human-face rejection message, cleared the preview, and kept AI diagnosis
disabled. The captured app-state screenshot is
[scan-face-actual-validation.png](../artifacts/scan-face-actual-validation.png).
The no-image state with diagnosis unavailable is captured in
[scan-no-image-model-unavailable.png](../artifacts/scan-no-image-model-unavailable.png).
An Android integration test also exercised ML Kit against the real face
photograph and passed.

This verifies rejection of that face photograph only. No real leaf photograph
was available to verify plant acceptance. No TFLite model is installed, and
Android TFLite inference, general non-plant classification, and crop-disease
diagnosis remain unavailable and unverified.
