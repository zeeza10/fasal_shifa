# FasalShifa Production Readiness Report

## Executive decision

**NOT PRODUCTION READY.** The app is a bilingual offline crop-advisory
application with a fail-closed photo-quality precheck. It is not currently a
crop-disease detector: no trained inference models are bundled, and a photo
cannot produce a confirmed disease result.

## Status by workstream

| Workstream | Status | Evidence / blocker |
| --- | --- | --- |
| Computer-vision baseline audit | COMPLETED | Inspected Flutter photo/result/history paths, label mapping, training/export script, assets, Android manifest, and release signing setup |
| Fail-closed image flow | COMPLETED | Structured rejection/inconclusive responses; no hard-coded demo diagnosis; unverified history cannot be presented, synced, or exported as treatment |
| Uploaded-data inventory and QC | COMPLETED | Added `ml/dataset_qc.py`; scanned all three ZIPs and the prepared dataset without extracting or relabeling; source and label rights remain unverified |
| Dataset source grouping | BLOCKED | Uploaded and prepared images have no farm/plant/session group identifiers sufficient to prove leakage-safe splits |
| Training-pipeline safeguards | COMPLETED | `ml/train_cnn.py` requires a group-safe three-way manifest, rejects exact duplicate bytes and unmapped images, evaluates on held-out test data, and exports research artifacts outside app assets |
| Model training | BLOCKED | Current prepared classes include Cotton Alternaria 25 and Wheat Septoria 97; no verified group-split manifest or rights-cleared upload data is available |
| Independent model evaluation | NOT STARTED | No trained model or independent Pakistan field test set |
| Plant/leaf/crop validation stages | BLOCKED | No plant/non-plant classifier, leaf detector, or crop identifier |
| TFLite inference integration | BLOCKED | No `.tflite` model; app returns inconclusive and does not invoke TFLite |
| Flutter static analysis and tests | COMPLETED | `flutter analyze` passed; `flutter test` passed all 19 tests, including secure-sync gates |
| Android debug build | COMPLETED | Debug APK built; it is not a release-signed deliverable |
| Release security and deployment | BLOCKED | Release builds now require a protected keystore supplied through environment variables; secure backend authentication and consent are not implemented |

## Verified application and ML findings

- `assets/models/` contains only the 20-class `labels.txt`.
- `ml/train_cnn.py` defines an ImageNet-pretrained MobileNetV2 disease model.
  It now requires an explicit source-grouped train/validation/test manifest,
  checks for exact duplicate image bytes, uses validation for model selection,
  evaluates the held-out test split, and exports to `ml/artifacts` by default.
  No verified manifest exists, and the script cannot independently prove data
  rights, label expertise, source provenance, or group-ID accuracy.
- The current Flutter detector checks image readability/resolution/exposure/
  sharpness, then fails closed because required models and validated inference
  runners do not exist.
- The camera/gallery flow uses the same post-capture checks. There is no live
  camera-frame quality feedback.
- Existing records lacking model provenance remain stored as unverified. An
  unknown crop is not mapped to Cotton; an unknown disease does not fall back
  to Cotton Healthy.
- The debug APK is approximately 211 MiB. No release APK/AAB or on-device
  inference benchmark was completed.

## Uploaded dataset findings

- `wfd_dataset.zip` contains 2,414 images in a flat, unlabeled layout. No
  image-to-class mapping was found, so these images cannot be treated as Wheat
  Septoria or any other disease class.
- `Cotton_Crop_Dataset.zip` contains 2,398 images split into train/val/test
  folders, but its classes mix pests, healthy plants/leaves, Fusarium, and
  nonspecific "diseased cotton" labels. The supplied folder split is not
  verified as farm/plant-group independent.
- The nested original cotton-leaf archive contains 1,373 images; its
  Alternaria Leaf Spot folder has 173 decodable images and 173 exact-unique
  files within that archive. The same upload also contains 4,963
  pre-augmented images, excluded from original-image counts. Labels,
  originality, cross-source duplicates, and license are unverified.
- No uploaded archive was merged into the prepared training dataset. No images
  were extracted, relabeled, or deleted. QC duplicate matches do not establish
  that labels are correct or that images are independent.
- Across the prepared dataset and all uploads, QC indexed 39,723 image records:
  32,346 decoded, 7,377 intentionally excluded as unlabeled or pre-augmented,
  and zero corrupt/skipped. It found 6,448 exact-duplicate groups (6,798
  redundant copies), including 32 cross-class and 3 cross-split groups.
  Perceptual-hash matches are candidates only and require manual review.

The three uploads remain blocked from training and redistribution until their
source, commercial-use rights, expert label provenance, and suitable
source-group split metadata are confirmed. See the
[provenance register](DATASET_PROVENANCE_REGISTER.md).

## Security and reliability observations

- `SharedPreferences` stores farmer details and scan history without an
  application-level encrypted-storage layer.
- The sync service now rejects non-HTTPS endpoints and requires a bearer token
  plus explicit privacy consent before sending farmer/scan metadata. The app
  currently supplies neither, so uploads remain disabled and data stays local.
  The payload omits local image paths and sync-state fields. Do not enable sync
  until authentication, consent, and retention controls are fully implemented
  and reviewed.
- The main Android manifest does not declare `INTERNET`; the debug/profile
  manifests do. Release sync remains unavailable; adding release network
  access requires an approved backend and manifest review.
- Android release builds no longer use debug signing. A release task now fails
  unless the protected keystore and credentials are supplied through the
  documented `FASAL_SHIFA_*` environment variables.
- No complete penetration test, privacy assessment, or real-device release
  test has been completed.

## Release gate

Production promotion is blocked until every item in
[the deployment checklist](PRODUCTION_DEPLOYMENT_CHECKLIST.md) is verified.
Do not advertise AI disease diagnosis or deploy this debug APK as a
production diagnostic tool.
