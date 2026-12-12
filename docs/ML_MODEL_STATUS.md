# Machine-Learning Model Status

## Launch status: blocked

There is no trained or bundled production inference model. `assets/models/`
contains only `labels.txt`. The Flutter app currently performs no disease
classification and intentionally returns an inconclusive result for every
otherwise readable photo.

| Required stage | Expected asset | Status |
| --- | --- | --- |
| Plant vs. non-plant validation | `plant_nonplant_classifier.tflite` | Missing; no inference runner or licensed negative test set |
| Leaf/plant localization | `plant_leaf_detector.tflite` | Missing; no inference runner or bounding-box test set |
| Crop identification | `crop_identifier.tflite` | Missing; no inference runner or crop-level validation |
| Disease classification | `crop_disease_model.tflite` | Not trained or bundled; labels and training/export script exist |

The service also returns `pipelineNotValidated` if all expected files are
present but validated inference runners have not been implemented. Copying an
arbitrary `.tflite` file into the app cannot enable diagnosis.

## Disease model/training information

`ml/train_cnn.py` defines a 20-class MobileNetV2 disease classifier with a
minimum of 100 training images per class. It now requires an explicit
group-based train/validation/test manifest, rejects groups crossing splits and
exact duplicate image bytes, evaluates only the held-out test split, and writes
experimental outputs to `ml/artifacts` by default. It does not train the
prerequisite plant, localization, or crop-identification stages. The code
cannot independently prove rights, label expertise, source provenance, or
group-ID accuracy. No verified manifest has been supplied and no model was
trained.

Known dataset counts from the existing preparation work:

| Class/source | Available count | Remaining issue |
| --- | ---: | --- |
| Cotton Alternaria | 25 | Below the script's 100-image training minimum; at least 75 more are needed just to meet that minimum |
| Wheat Septoria | 97 | Below the minimum; at least 3 more are needed just to meet it |
| Maize healthy | 1,859 | Public-source count; local field representativeness remains unverified |
| Maize gray leaf spot | 2,395 | Public-source count; local field representativeness remains unverified |
| Lemon healthy | 290 | Public-source count; additional citrus classes are not necessarily lemon-specific |

Meeting the 100-image minimum is only a training precondition, not evidence of
adequate performance or launch readiness. The complete class-by-class
provenance, label quality, source-group splits, and rights must be checked
before training or redistribution.

Three user-provided ZIP archives were inventoried but not merged into the
training data. The WFD archive has 2,414 images without a class mapping; the
Cotton Crop archive mixes diseases, healthy plants, and pest classes; and a
nested cotton-leaf archive has 173 decodable Alternaria-labeled images plus
other classes. Its 4,963 pre-augmented images were excluded. Source/license
evidence, expert label provenance, and cross-source duplicate review are
pending, so these images do not change the prepared class counts above.

The PlantVillage mirror with unverified license metadata is excluded from
commercial release data. Public-dataset license and attribution obligations
must be retained. No public benchmark score should be represented as Pakistan
field accuracy.

## Required data and validation work

1. Provide or arrange permissioned, expert-labeled Pakistan field photos for
   each supported crop and disease, plus healthy leaves. Capture multiple farms,
   cultivars, growth stages, devices, lighting conditions, and disease
   severities. Keep farm/plant/session identifiers for group-based splits.
2. Provide licensed non-plant and hard-negative images (people, animals,
   objects, soil, sky, hands, machinery, and non-leaf plant parts), and leaf
   bounding boxes/masks for localization. Exclude private or identifiable
   imagery unless consent and retention terms permit it.
3. Keep train, validation, and external test sets source-grouped. Obtain
   independent agronomist review for labels and a separate Pakistan field
   evaluation.
4. Calibrate per-stage confidence/rejection thresholds and report per-class
   sensitivity, specificity, false-positive rates, calibration, and
   out-of-distribution performance before enabling result creation.
5. Review dataset/model licenses for commercial distribution, record
   attribution, and complete Android release signing and device tests.

Until then, request from the project owner: permissioned local photos for
underrepresented classes (especially Cotton Alternaria and Wheat Septoria),
the relevant farm/crop labels and collection metadata, and confirmation of
commercial usage/redistribution rights. Public downloads alone cannot supply
Pakistan field validation.
