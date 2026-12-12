# Model Capability Matrix

## Status definitions

- `MODEL_READY`: an approved, versioned model has passed required independent
  evaluation. No class currently meets this state.
- `DATASET_INCOMPLETE`: the currently prepared folder has fewer than the
  100-image development minimum. This count is not a launch target.
- `MODEL_NOT_TRAINED`: no production model is registered for the class.
- `VALIDATION_PENDING`: a model exists, but required evaluation is incomplete.
- `DISABLED`: unknown or unsupported crop/disease identifier.

The counts below are exact-unique prepared-folder counts recorded in
`docs/DATASET_COMPLETION_REPORT.md`. They are inventory numbers only; the
source ownership, license, labels, field representativeness, and group splits
are not verified. These images are **not cleared for training**.

| Crop | Disease/advisory class ID | Unique images | Capability |
| --- | --- | ---: | --- |
| Cotton | `cotton_healthy` | 257 | `MODEL_NOT_TRAINED` |
| Cotton | `cotton_leaf_curl_disease` | 431 | `MODEL_NOT_TRAINED` |
| Cotton | `cotton_bacterial_blight` | 250 | `MODEL_NOT_TRAINED` |
| Cotton | `cotton_alternaria_leaf_spot` | 19 | `DATASET_INCOMPLETE` |
| Wheat | `wheat_healthy` | 2,216 | `MODEL_NOT_TRAINED` |
| Wheat | `wheat_rust` | 11,783 | `MODEL_NOT_TRAINED` |
| Wheat | `wheat_powdery_mildew` | 435 | `MODEL_NOT_TRAINED` |
| Wheat | `wheat_septoria_leaf_blotch` | 97 | `DATASET_INCOMPLETE` |
| Sugarcane | `sugarcane_healthy` | 430 | `MODEL_NOT_TRAINED` |
| Sugarcane | `sugarcane_red_rot` | 132 | `MODEL_NOT_TRAINED` |
| Sugarcane | `sugarcane_smut` | 316 | `MODEL_NOT_TRAINED` |
| Sugarcane | `sugarcane_rust` | 284 | `MODEL_NOT_TRAINED` |
| Maize | `maize_healthy` | 1,859 | `MODEL_NOT_TRAINED` |
| Maize | `maize_common_rust` | 100 | `MODEL_NOT_TRAINED` |
| Maize | `maize_gray_leaf_spot` | 2,379 | `MODEL_NOT_TRAINED` |
| Maize | `maize_northern_leaf_blight` | 100 | `MODEL_NOT_TRAINED` |
| Lemon | `lemon_healthy` | 290 | `MODEL_NOT_TRAINED` |
| Lemon | `lemon_canker` | 241 | `MODEL_NOT_TRAINED` |
| Lemon | `lemon_greening` | 220 | `MODEL_NOT_TRAINED` |
| Lemon | `lemon_black_spot` | 190 | `MODEL_NOT_TRAINED` |

Every listed class also has blockers for unverified provenance/usage rights,
absence of a registered production model, and missing independent Pakistan
field evaluation. A class count at or above 100 does not make it operational.
Unknown IDs return `DISABLED`; no output label should be silently mapped to a
different advisory.
