# AI Training Execution Plan

## Current gate

Training is **not authorized to start**: there is no fully cleared plant/
non-plant dataset and no crop dataset that passes the combined rights,
provenance, label-quality, and split gates. The public dataset metadata audit
did not fetch image files. No metrics or model artifacts are claimed.

This plan uses the existing research scripts in `ml/`. Training outputs must
remain research-only and outside Flutter app assets until a separate release
approval.

## Dataset and provenance manifest

Keep the existing training manifest shape (`schema_version: 1`, records with
`path`, `class_name`, `group_id`, and `split`) and maintain a provenance sidecar
for every image. Add/check the following fields before importing any image:

```csv
path,class_name,group_id,split,source_dataset,source_url,image_url,rights_holder,license_spdx,license_evidence_url,commercial_permission,attribution,original_label,review_status,reviewer_id,site_id,plant_id,capture_session,sha256,duplicate_cluster
```

Requirements:

- `source_url`, `rights_holder`, `license_spdx`, `license_evidence_url`, and
  `commercial_permission` must be verified; missing or conflicting fields
  block the record. Keep attribution and any ShareAlike/other obligations.
- `original_label` must preserve the publisher's exact label. Store any
  normalized label separately with a reviewed mapping and rationale.
- `review_status` must distinguish expert-confirmed, source-curated but
  unverified, ambiguous, and rejected. Only the approved status is eligible.
- `group_id` must represent the real acquisition group (farm/plot/plant/
  session, or source observation/photographer/series), not a generated image
  filename. Augmented derivatives inherit their original group's ID.
- Keep original source files immutable. Hash raw bytes and record perceptual
  duplicate clusters separately; every image must map exactly once to a split.

The existing manifest validator rejects missing group IDs, duplicate paths,
exact duplicate bytes, unsafe paths, absent classes, and missing split
coverage. It does not validate license evidence, label correctness, source
group truth, or per-class balance.

## Split design

1. Quarantine uncleared data before building the training directory.
2. Deduplicate exact hashes across all selected sources and adjudicate
   perceptual-hash candidate pairs. Do not place an augmented image in a
   different split from its source.
3. Create a deterministic, group-disjoint 70/15/15 train/validation/test split
   (seed 42) as the starting target. Assign whole farms/plots/plant sessions
   and preserve a separate source group across all classes where applicable.
4. The current `create_group_split_manifest.py` shuffles groups but does not
   stratify classes. Before accepting its output, verify each class's group
   and image distribution in all splits; implement a constrained
   group-stratified assignment if the simple shuffle produces imbalance.
5. Preserve an additional untouched field test set from distinct Pakistan
   farms/devices/seasons. Do not use it to tune thresholds or hyperparameters.
6. Run manifest validation and manual split review. Save manifest hash,
   dataset-content hash, source revisions, and per-class/per-group counts.

The current `min_images=100` is only a development preflight. It is not a
sample-size justification, a generalization guarantee, or a release gate.
Determine sample sizes from the target performance and desired confidence
intervals before collection.

## Initial research configuration

The current training utilities default to the following config. It can be
saved as JSON and passed to the existing scripts after all data gates pass:

```json
{
  "epochs": 30,
  "batch_size": 32,
  "seed": 42,
  "min_images": 100,
  "learning_rate": 0.001,
  "fine_tune_learning_rate": 0.00001,
  "fine_tune_layers": 25,
  "early_stopping_patience": 5,
  "reduce_lr_patience": 2,
  "augmentation": {
    "horizontal_flip": true,
    "rotation_factor": 0.08,
    "zoom_factor": 0.12,
    "contrast_factor": 0.12
  }
}
```

The current plant classifier is MobileNetV2 with ImageNet initialization,
224x224 RGB input, float32 normalization `pixel / 127.5 - 1.0`, a frozen-base
phase followed by fine-tuning, dropout 0.25, and a two-unit softmax ordered
`non_plant`, `plant`. Adam, categorical cross-entropy, validation-accuracy
checkpoint selection, early stopping, and learning-rate reduction are already
implemented. Validate augmentation suitability for plants (including
class-preserving transformations) before accepting the defaults. Review
licenses for any pretrained weights separately before deployment.

For a single-crop disease model, use only that crop's reviewed classes and
explicitly define unknown/uncertain handling. `ml/train_cnn.py` currently
hard-codes the existing 20-class label list; it cannot train a single-crop
subset as-is. Parameterize it for an explicit approved class list (with focused
tests) or implement a single-crop runner before using the command below. Do
not mix crops just to satisfy the current 20-class script. The default
100-per-class preflight should be raised or justified by study design before a
candidate is considered for field use.

## Evaluation protocol

### Plant/non-plant gate

- Report a confusion matrix, balanced accuracy, AUROC, calibration, and
  per-subtype metrics on the held-out test and independent field test.
- Report false plant acceptance separately for faces, bodies without faces,
  animals, vehicles, buildings, tools/food, backgrounds, unrelated plants,
  and depictions. Report plant false rejection across crops and conditions.
- Use only explicit, verified negative labels. A source's unmentioned class
  is unknown, not negative.
- Choose operating thresholds on validation data using a pre-registered
  false-accept/false-reject objective. Include confidence intervals and
  subgroup counts; no aggregate score may hide a weak negative subtype.
- Add uncertainty/abstention behavior. Out-of-distribution or low-confidence
  results must not become `plant` or a diagnosis by default.

### Crop disease model

- Use the existing held-out test evaluator for per-class precision, recall,
  F1, and confusion matrix; report class support and confidence intervals.
- Add field sensitivity/specificity, calibration, abstention, and
  site/device/season subgroup analyses. Confirm disease labels with expert
  adjudication and document uncertainty.
- Do not select or report a "best" model using the test set. Tune on validation
  only, then evaluate once on the locked test set and independent field set.
- Establish numerical launch criteria with an agronomist before training;
  there are no validated thresholds today.

## TFLite and Android deployment gates

1. Export only after held-out evaluation and licensing approval. Record the
   model SHA-256, dataset/manifest hashes, label order, preprocessing, source
   licenses, calibration thresholds, and model version.
2. Preserve the current tensor contract: float32 input `[1, 224, 224, 3]`,
   RGB, bilinear resize, `pixel / 127.5 - 1.0`; confirm output shape and label
   ordering. The existing exporter uses `TFLITE_BUILTINS` and
   `tf.lite.Optimize.DEFAULT`, then checks float32 tensor types and Keras/TFLite
   output parity on one test sample with `atol=0.1, rtol=0.1`; retain
   multi-sample parity tests for release.
3. Run offline Android inference on supported devices. Measure latency,
   memory, loading failure behavior, invalid/non-finite outputs, and behavior
   for unsupported inputs. The integration smoke test must no longer skip.
4. Calibrate and validate thresholds on representative held-out data before
   integrating results. No label may be shown as a disease if the model,
   threshold, crop identity, or validation state is unavailable.
5. Bundle only approved artifacts. Keep research checkpoints and unapproved
   TFLite files out of app assets; require explicit release approval.

## Execution commands after clearance

```powershell
python -m ml.create_group_split_manifest --annotations <reviewed-annotations.csv> --output <split-manifest.json> --seed 42
python -m ml.train_plant_classifier --data <cleared-plant-data> --split-manifest <plant-split-manifest.json> --config <reviewed-config.json>
# After parameterizing/validating train_cnn for the approved crop classes:
python -m ml.train_cnn --data <cleared-single-crop-data> --split-manifest <crop-split-manifest.json> --config <reviewed-config.json>
flutter test integration_test/tflite_offline_smoke_test.dart -d <android-device-id>
```

These commands are not run because the required data and approvals are not
available. They must not be run against the blocked archives or historical
prepared folders.
