# AI Image Validation Report

## Current behavior

Image validation is a fail-closed technical precheck, not plant or disease
recognition. A readable image that passes the provisional checks still returns
`inconclusive` because the plant, leaf, crop, and disease models are absent.
No disease result, confidence, or treatment is produced.

| Check | Current behavior | Result when it fails |
| --- | --- | --- |
| Image supplied | Rejects null or empty bytes | `rejected: noImage` |
| Decode | Decodes image before analysis | `rejected: invalidImage` |
| Resolution | Requires width and height of at least 224 pixels | `rejected: insufficientResolution` |
| Exposure | Measures sampled mean luminance; provisional accepted range is 18–242 on a 0–255 scale | `rejected: tooDark` or `overexposed` |
| Sharpness | Measures variance of a 4-neighbor Laplacian on a 64x64 luminance sample; provisional floor is 3 | `rejected: blurry` |
| Noise | Not measured | Reported as `null` |
| Plant/leaf/crop/disease identity | Not executed; required trained assets/runners do not exist | `inconclusive` with first missing model reason |

The exposure and sharpness numbers are uncalibrated engineering heuristics, not
validated agronomic thresholds. Responses set `thresholds_validated` and
`full_assessment_available` to false. Passing the checks does not mean an image
contains a plant or a leaf.

## Required inference order

The intended order is image quality → plant/non-plant validation → leaf
localization → crop identification → crop-specific disease classification.
The app currently performs no inference stage. It checks for required model
assets and then remains inconclusive; adding files alone will not enable a
diagnosis because validated inference runners and acceptance tests are also
required.

## Response shape

`DetectionResponse.toJson()` exposes status/reason, actual quality metrics,
nullable plant/crop/disease values, top predictions, model version, recapture
guidance, and elapsed time. With the current app, plant identity, crop,
disease, confidence values, model version, predictions, and record are null or
empty. The only possible positive-looking outcome is a technical quality pass;
the overall status remains `inconclusive`.

## User guidance

The Urdu and English scan screens instruct users to provide a clear, naturally
lit leaf photo and explicitly state that disease diagnosis is disabled. Camera
and gallery use the same validation flow. Permission/plugin failures and
quality failures have distinct messages.

## Test evidence and limits

Automated tests cover missing/corrupt images, undersized images, dark,
overexposed, and uniform/blurry images, and a technically clear synthetic image
that remains inconclusive without model assets. They do **not** prove
plant/non-plant or animal/object rejection. No real plant detector or licensed
negative-image benchmark is available, so claims about faces, animals, objects,
soil, or other non-leaf inputs are not supported.
