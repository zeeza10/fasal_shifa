# Computer Vision Audit and Launch Status

## Verified baseline

- `assets/models/` contains `labels.txt` only. No trained `.tflite` file is
  bundled.
- The 20 labels represent Cotton, Wheat, Sugarcane, Maize, and Lemon/Citrus
  advisory classes. Rice is not supported.
- The model training script exports only a disease classifier. There are no
  plant/non-plant, leaf-localization, or crop-identification models or runners.
- The app does not currently run disease inference. The detector service checks
  image bytes and basic quality, then returns an inconclusive response because
  the required model assets and validated pipeline are absent.
- Image-quality sampling measures mean luminance and Laplacian variance from a
  64x64 sample. Its provisional thresholds have not been calibrated; noise,
  leaf visibility, subject size, and plant identity are not assessed.
- The training script now requires an explicit source-grouped
  train/validation/test manifest and rejects exact duplicate bytes and groups
  crossing splits. No verified manifest exists, and no Pakistan field
  evaluation has been completed.
- Historical scan records previously had no model/version marker. They now
  load as unverified, cannot appear as confirmed disease results, and cannot be
  synced or exported as treatment PDFs.

## Safeguards implemented

1. The detector returns a structured response with status, reason, image
   metrics, nullable plant/crop/disease values, predictions, model version, and
   elapsed time.
2. Empty, undecodable, below-224-pixel, very dark, overexposed, and very blurry
   images are rejected. The metrics explicitly report that thresholds are
   unvalidated and full quality assessment is unavailable.
3. Missing model assets stop the flow. Even if asset files are later added,
   the service returns `pipelineNotValidated` until actual validated inference
   runners are implemented.
4. Hard-coded demo diagnoses were removed. The UI never stores or navigates to a
   diagnosis for the current model-less pipeline.
5. Unknown crop IDs are preserved only as unverified history data, not mapped
   to Cotton. Unknown disease IDs no longer map to Cotton Healthy.
6. Only structurally validated records with known crop/disease labels and a
   model version can enter confirmed history, sync, or generate treatment PDFs.
7. Camera/gallery errors and quality/model reasons have bilingual messages.
8. Backend sync rejects HTTP and requires bearer authentication plus explicit
   consent. The app supplies neither, and sync payloads omit local image paths.
9. Release builds no longer use debug signing and fail without protected
   keystore credentials supplied through environment variables.

## Verification

- `flutter analyze`: no issues.
- `flutter test`: all 19 tests passed, including structured image rejection,
  missing-model behavior, unknown labels, legacy records, sync/PDF safeguards,
  and existing localization/PDF checks.
- Debug APK build status is recorded in
  [AI test results](AI_TEST_RESULTS.md).

## Not validated / launch blockers

- No trained disease model or any of the three prerequisite plant/leaf/crop
  models are bundled.
- Model inference, calibration, out-of-distribution rejection, plant-vs-animal
  separation, and crop identity are not implemented.
- No licensed, representative non-plant test corpus is available. The app
  cannot claim it rejects people, animals, objects, or background-only photos.
- Pakistan field performance, per-class recall, false-positive rates, and
  treatment outcomes have not been evaluated.
- Commercial licensing/attribution review and production keystore setup remain
  launch requirements.

The current app is a safe photo-quality checker and offline advisory library,
not a validated crop-disease detector. Do not market or deploy it as a
production diagnosis system until the blockers above are resolved.
