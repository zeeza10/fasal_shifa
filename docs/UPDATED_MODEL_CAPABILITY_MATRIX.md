# Updated Model Capability Matrix

**As of 2026-12-13**

## Deployed capability status

| Capability | Model/artifact present | What currently runs | Real diagnosis available? | Blocking evidence |
| --- | --- | --- | --- | --- |
| Plant vs non-plant | No trained model or `.tflite` file | Image technical checks and Android ML Kit face detection | No | Face detection is not plant recognition; no fully cleared, group-split training corpus |
| Leaf localization | No | Nothing | No | No model or validated implementation |
| Crop identification | No | Nothing | No | No model or validated implementation |
| Crop disease classification | No crop model or `.tflite` file | Capability registry remains fail-closed | No crop/disease | No verified training dataset, model, thresholds, or independent evaluation |
| Photo quality | No AI model; provisional deterministic checks | Resolution, exposure, and sharpness prechecks | Not a diagnosis | Thresholds are uncalibrated engineering checks |
| Static crop advisory | Not an AI model | Offline reference/advisory library | No | Content must not be represented as model output |
| Android TFLite inference | No bundled model | Smoke test skips while asset is absent | No | There is no artifact to validate or run |

## Training-corpus and rights status

| Corpus/source | Current status | Next requirement |
| --- | --- | --- |
| Three ZIP archives in `C:\Users\MICRO\Downloads` | Blocked: unknown source/license; labels or splits are missing/unverified; one archive has 3 cross-split duplicate groups | Obtain owner/source/rights evidence; review original labels; resolve duplicates and groups |
| Historical `fasal_dataset` manifest | Not present as image files in the workspace; 28,575 records in the QC manifest, no assigned splits/groups, source mapping incomplete | Rebuild from source-linked, rights-cleared original files; preserve license and source metadata |
| Open Images V7 | Candidate metadata only; per-image licenses require verification | Audit class labels and image-level CC BY 2.0 licenses; create exact attribution and group records |
| PlantVillage / PlantDoc | Positive-plant candidates only; licenses are declared, but rights-chain, domain, and leakage checks remain | Resolve ShareAlike/third-party rights, identify source groups, and review labels |
| Project-AgML and InriaXagriscienceFM references | Public cards include license declarations, but several source-to-file mappings and per-image rights are unresolved | Reconcile source versions, class counts, labels, original licenses, and group metadata |
| Mendeley maize, Mendeley sugarcane, Zenodo wheat powdery mildew | Explicit CC BY 4.0 source-record declarations found; not necessarily model-ready | Verify image/source rights and annotation quality; prepare group-safe splits; test crop suitability |

No source is currently cleared for training the application model. Dataset
counts, license declarations, and research scripts do not establish model
quality or commercial readiness. See
[`DATASET_CLEARANCE_REPORT.md`](./DATASET_CLEARANCE_REPORT.md) for per-source
evidence and [`FIRST_CROP_MODEL_RECOMMENDATION.md`](./FIRST_CROP_MODEL_RECOMMENDATION.md)
for the conditional cotton clearance-first recommendation.

## Deployment status

There is no approved model version, class-specific threshold, disease output,
or Android TFLite inference result. Do not enable diagnosis or use advisory
examples as predictions. A model must pass the data, evaluation, calibration,
TFLite parity, Android runtime, and release-approval gates in
[`AI_TRAINING_EXECUTION_PLAN.md`](./AI_TRAINING_EXECUTION_PLAN.md) before the
matrix can be changed to `MODEL_READY`.
