# Release Blockers

## Release decision: BLOCKED

Do not advertise AI disease detection, publish a production model, or ship a
production release until the following evidence is complete.

## Data and model

- [ ] Obtain source URL, owner/author, license, attribution, commercial-use and
  redistribution rights for each dataset. The three uploaded archives remain
  unchanged and `BLOCKED_PENDING_PROVENANCE`; see
  [DATASET_PROVENANCE_REGISTER.md](DATASET_PROVENANCE_REGISTER.md).
- [ ] Obtain authoritative image-level labels, expert review, and source/farm/
  plant/session group metadata. Do not infer labels from filenames or train/
  validation/test folder names alone.
- [ ] Assemble separately licensed plant and non-plant data, including
  representative hard negatives for people, animals, vehicles, buildings,
  food, and unrelated objects. Prevent related captures from crossing splits.
- [ ] Meet class balance and expert-approved data requirements. The current
  100-image training minimum is only a development preflight threshold.
- [ ] Train only after data clearance. Independently evaluate all classes and
  rejection behavior on a held-out Pakistan field set never used for training,
  model selection, or calibration.
- [ ] Calibrate plant/non-plant and disease confidence thresholds on designated
  calibration data. Review false accepts, false rejections, and out-of-scope
  inputs.
- [ ] Record dataset and model hashes, exact split manifests, licenses,
  per-class precision/recall/F1, confusion matrices, calibration results, and
  model-card limitations.
- [ ] Pass TensorFlow/TFLite parity and on-device Android shape, latency,
  memory, offline, and failure-path tests. Confirm that the Flutter
  preprocessing and model contract match.
- [ ] Promote each capability through the registry only after all evidence is
  approved; otherwise keep it unavailable.

## App security, privacy, and operations

- [ ] Provision a production signing keystore in a protected secret manager.
  Configure `FASAL_SHIFA_KEYSTORE_PATH`, `FASAL_SHIFA_KEYSTORE_PASSWORD`,
  `FASAL_SHIFA_KEY_ALIAS`, and `FASAL_SHIFA_KEY_PASSWORD` only in the
  protected build environment. Never commit keystore files or credentials.
- [ ] Configure production endpoint and bearer-token issuance/rotation in a
  secret manager. The app currently sends no authenticated sync requests.
- [ ] Add and review an explicit consent flow, data-minimization policy,
  retention/deletion process, privacy notice, and user-facing explanation of
  any network transfer before enabling sync. Local image paths are not included
  in sync payloads.
- [ ] Review Android package ID, permissions, target SDK, release manifest,
  dependency licenses, and store privacy declarations.
- [ ] Complete camera/gallery permission, offline, restart, privacy, crash,
  security, and supported-device QA.
- [ ] Build and verify a signed release APK/AAB in CI; record its checksum,
  signing certificate fingerprint, source revision, and test evidence.
- [ ] Complete agricultural expert review of advisory content and ensure the
  app distinguishes reference material from diagnosis.

## Current known blockers

- No trained plant/non-plant, leaf-localization, crop-identification, or
  disease model is bundled. Android ML Kit face detection is integrated as a
  face-only rejection safeguard and passed an Android emulator test using one
  real face photo; it does not detect all people, animals, vehicles,
  buildings, food, or other unrelated objects. The
  [captured scan-screen result](../artifacts/scan-face-rejected-emulator.png)
  shows the face rejection and disabled diagnosis action.
- No uploaded dataset archive has confirmed source ownership, rights, or
  authoritative label provenance.
- Cotton Alternaria has 19 exact-unique prepared-folder images and Wheat
  Septoria has 97; neither meets the current 100-image development minimum.
- No independent Pakistan field evaluation or threshold-calibration evidence
  exists.
- Android inference integration test is skipped because the plant model asset
  is missing.
- Production signing credentials, authenticated sync, explicit sync consent,
  and real-device release QA are not configured.
