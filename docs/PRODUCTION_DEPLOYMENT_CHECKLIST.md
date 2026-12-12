# Production Deployment Checklist

**Release decision: NOT READY.** A debug APK exists; no production diagnosis
must be enabled until all blocking gates are resolved.

## Data and licensing

- [ ] Confirm source URL, author, license, attribution, and commercial
  redistribution rights for each uploaded archive.
- [ ] Resolve image-level class labels for `wfd_dataset.zip`; its archive has
  flat hashed filenames and no class directories.
- [ ] Review the generated dataset manifest and manually investigate exact and
  perceptual duplicate candidates.
- [ ] Add source/farm/plant identifiers and build group-disjoint train,
  validation, and external-test splits.
- [ ] Obtain expert-reviewed, permissioned Pakistan field images and a licensed
  non-plant/hard-negative set.
- [ ] Meet per-class data needs without counting duplicates or
  pre-augmented/synthetic images as original photographs.

## Models and evaluation

- [ ] Train and version each advertised crop/disease model only after data
  clearance.
- [x] Prepare fail-closed plant-validation interface, preprocessing contract,
  capability registry, and Android smoke-test harness.
- [ ] Supply and independently evaluate a licensed plant/non-plant model;
  without it, real non-plant rejection is unavailable.
- [ ] Implement and validate leaf localization, crop identification, disease
  classification, and OOD rejection models.
- [ ] Calibrate thresholds on independent data and document per-class
  performance and uncertainty.
- [ ] Verify TFLite tensor shapes, label order, preprocessing, model hash, and
  TensorFlow/TFLite parity.
- [ ] Test latency, memory, and rejection behavior on supported Android devices.
- [ ] Keep all diagnosis, sync, and treatment-report paths fail-closed until
  these checks pass.

## App security and release

- [ ] Generate/provision a protected production keystore; provide its path and
  credentials only through the protected build environment variables
  documented in the Android release QA report.
- [ ] Review Android package ID, target SDK, permissions, and release manifest.
- [ ] Configure authenticated HTTPS backend sync; obtain explicit consent and
  define retention/deletion policy before sending farmer or scan data. The
  current app intentionally has no auth token or consent flow, so sync is
  blocked.
- [ ] Decide whether farmer details/history require encrypted local storage.
- [ ] Complete privacy, security, crash, offline, restart, and real-device QA.
- [ ] Build and test a signed release APK/AAB and record its hash/version.
- [ ] Complete agricultural expert review and user-facing diagnostic
  limitations/advice.
- [ ] Approve the release only when every required gate is evidenced.

## Current blockers

- No trained plant, leaf, crop-identification, or disease model is bundled.
- Plant/non-plant service currently defaults to unavailable; its fake-backend
  tests do not demonstrate real classifier operation.
- Uploaded data source/license/label provenance is not confirmed.
- Current exact-unique preflight has Cotton Alternaria at 19 and Wheat
  Septoria at 97 in the prepared folders; 100 is a development minimum, not a
  launch target.
- No independent Pakistan field evaluation or non-plant rejection evidence.
- Release signing is fail-closed but no production keystore is configured;
  authenticated sync and explicit consent are not implemented.
