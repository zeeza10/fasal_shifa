# TensorFlow Lite Integration Report

## Status: INTERFACE READY; NO DEPLOYABLE MODEL

`tflite_flutter` is declared and the app has a fail-closed plant-validation
interface plus an adapter that loads `assets/models/plant_nonplant_classifier.tflite`
when a reviewed model is supplied. The default backend is explicitly missing,
so no plant classifier is currently loaded or invoked.

The adapter checks float32 tensor shapes (`[1,224,224,3]` input and `[1,2]`
output), validates normalized probability outputs and confidence thresholds,
and maps model loading/inference failures to unavailable results. The shared
preprocessor uses RGB, bilinear 224x224 resize, and float32
`pixel / 127.5 - 1.0`, matching the training pipeline contract. The model
contract records no deployed versions or calibrated thresholds.

`assets/models/` contains no `.tflite` file. Leaf localization, crop
identification, plant/non-plant classification, and disease classification
are not integrated. Android ML Kit face detection is an additional face-only
safety check: detected faces are rejected before preview, but a face-free
image is not thereby considered a plant. The Android real-photo integration
test passed with a human-face photo, and the gallery selection was verified
through the Scan Leaf UI. Other unrelated objects remain unsupported until a
verified plant/non-plant model is deployed. The scan screen keeps camera and
gallery on the same validation path and explicitly says disease diagnosis is
unavailable.

## Verification path

- Unit tests cover missing model, backend load failure, version mismatch,
  invalid output, non-plant interface rejection, and image preprocessing.
- `integration_test/tflite_offline_smoke_test.dart` checks Android-runtime
  tensor shapes/types and an offline inference if the asset exists. It skips
  while the asset is absent; that skip is not a successful runtime test.
- Model and disease capability status is documented in
  [MODEL_CAPABILITY_MATRIX.md](MODEL_CAPABILITY_MATRIX.md).

Before deployment, provide verified models and calibrated thresholds; verify
immutable label order, model/version hashes, Keras/TFLite parity, supported
Android devices, offline behavior, latency, memory, and error handling. A
model file by itself does not activate disease diagnosis.
