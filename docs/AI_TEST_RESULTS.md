# AI and Image-Validation Test Results

## Automated checks

| Check | Result |
| --- | --- |
| `flutter analyze` | Passed — no issues found |
| `flutter test` | Passed — all 19 tests passed |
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
| `python -m unittest ml.test_dataset_qc ml.test_group_split` | Passed — all 9 tests |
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
- Rejection of human faces, animals, objects, soil/backgrounds, or unrelated
  plant species: no detector and no licensed negative test corpus exist.
- Pakistan field sensitivity, specificity, and false-positive rates: no
  independent field test set exists.

## Build and launch readiness

The current app is a development build with a safe photo-quality precheck and
offline advisory library. It is not a production disease detector. The Android
debug APK build passed and produced
`build/app/outputs/flutter-apk/app-debug.apk` (approximately 211 MiB). Debug
build success does not resolve missing models, data rights, field validation,
or release-signing requirements.
