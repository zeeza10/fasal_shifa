# Plant Classifier Data Requirements

## Purpose and clearance decision

The first classifier should answer only whether an image contains a plant. It
must not claim to verify a leaf, crop species, or disease. A separate leaf/
crop check is required before a scan can be treated as a crop-leaf image.

**No candidate dataset is fully cleared for this project today.** The strongest
public source for explicit positive and negative image labels is Open Images
V7, but its maintainers state that image licenses must be checked individually.
PlantVillage and PlantDoc are potential positive-plant sources, not
plant-versus-non-plant datasets.

## Candidate comparison

| Candidate | Owner/source | License and commercial use | Labels, size, and reliability | Duplicate/split evidence | Decision |
| --- | --- | --- | --- | --- | --- |
| [Open Images V7](https://storage.googleapis.com/openimages/web/factsfigures_v7.html) | Google LLC provides annotations; images originate from Flickr contributors. | Google states annotations are CC BY 4.0 and images are listed as CC BY 2.0, but explicitly disclaims warranties and requires users to verify each image's license. CC BY permits commercial reuse with attribution if valid for that image. | About 9M images and 20,638 image-label classes. The V7 documentation reports 7,337,077 training images with human-verified labels and explicit positive/negative labels; it says verified negatives are reliable, but unmentioned classes are unknown. Machine-generated labels have substantial false positives and should not be used as ground truth. Per-target-class counts have not been tallied. | Official train/validation/test splits exist; cross-split duplicates for a selected subset have not been checked. | **Best candidate to investigate for both labels**, not cleared to download/use until each image's rights and class counts are audited. |
| [PlantVillage](https://github.com/spMohanty/PlantVillage-Dataset) / [HF card](https://huggingface.co/datasets/mohanty/PlantVillage) | Dataset paper authors Sharada Mohanty, David Hughes, and Marcel Salathé; current repository is maintained by the dataset contributors. | HF README metadata declares CC BY-SA 3.0. Commercial reuse is permitted by that license with attribution and ShareAlike; the original repository has no separate root license file in the reviewed listing. Rights-chain and model ShareAlike implications require legal review. | README reports 54,306 images, 14 crop species, 26 diseases. HF card lists 38 labels and 43,596 train/10,709 test examples (one fewer than the stated total). Leaf-level grouping is provided/claimed for the split. Primarily controlled leaf imagery; not a negative-image dataset and not a field-domain substitute. Per-class counts were not published in the reviewed card. | Card says 80/20 split preserves leaf IDs. Verify the exact data revision and image overlap before use; no cross-source leakage audit. | **Conditional positive-only source**, blocked pending rights review, class-count reconciliation, and domain-gap assessment. |
| [PlantDoc](https://github.com/pratikkayal/PlantDoc-Dataset) | Dataset authors Davinder Singh, Naman Jain, Pranjali Jain, Pratik Kayal, Sudhakar Kumawat, and Nipun Batra. | [Repository license](https://github.com/pratikkayal/PlantDoc-Dataset/blob/master/LICENSE.txt) is CC BY 4.0, which permits commercial reuse with attribution if the licensors had authority. The paper says images were scraped from the internet; per-image source rights are not supplied in the reviewed README. | Paper/repository report 2,598 samples, 13 plant species, up to 17 disease classes, and about 300 human hours of annotation. Per-class counts were not stated in the reviewed README. Labels are human-annotated but independent agronomist verification is not documented. | Repository has train/test folders; source-group IDs and a leakage audit were not found. | **Conditional field-style positive source**, but blocked until source URLs/rights and split grouping are verified. |
| [iNaturalist observations](https://www.inaturalist.org/) | User-submitted observations; each photograph has its own contributor and license. | No single dataset-wide license was established in this audit. Exclude NC/ND, unlicensed, or otherwise incompatible photographs; verify each item. | Taxon labels can help construct positives and negatives, but observation labels do not establish that a crop leaf is correctly diagnosed. | Must deduplicate by observation/contributor/series and split by observation/source group. | Not selected as a ready-to-use dataset; item-level rights and annotation review are prerequisites. |

The Open Images V7 documentation reports 58,783,034 human-verified train
image-level labels (21,144,175 positive and 37,638,859 negative); it states
that verification practically removes false positives but may leave false
negatives. Use only explicit human-verified labels. A missing `plant` label is
not a negative label. The documentation and license caveat are in the [V7
facts and figures](https://storage.googleapis.com/openimages/web/factsfigures_v7.html)
and [download guide](https://storage.googleapis.com/openimages/web/download_v7.html).

## Required positive and negative data

The binary training labels should be `plant` and `non_plant`, with a retained
subtype field for auditing. The deployed plant gate must fail closed on
uncertainty. Because a plant-level label does not prove a crop leaf is visible,
do not use the binary model as the final leaf/crop validation step.

**Positive examples must include:**

- Whole plants and close leaf images, healthy and diseased, across growth
  stages, crop species, cultivars, and symptom severity.
- Field, greenhouse, nursery, and realistic phone-camera settings, including
  natural backgrounds, shadows, clutter, occlusion, and varied lighting.
- Pakistan/South Asia field images collected under documented consent and
  agronomist-reviewed labels, plus separately tracked out-of-region data.
- Multiple independent farms, plants, capture sessions, devices, and seasons;
  repeated views of one plant must stay in one split.

**Negative examples must explicitly cover:**

- Human faces, full/partial bodies including bodies without visible faces.
- Animals, birds, and insects; vehicles; buildings and indoor scenes.
- Tools, equipment, food, soil, sky, water, fabric/patterns, screenshots,
  drawings, and other non-photographic depictions.
- Non-crop plants, flowers, trees, and plant products when the product's
  required outcome is specifically a crop-leaf scan.

For Open Images, use an explicit verified negative for the relevant class;
never infer `non_plant` from the absence of a positive label. For any external
image, preserve the original URL, author/rightsholder, license identifier,
license evidence, and required attribution. Remove images with uncertain
rights instead of assigning them a license based on the host platform.

## Collection and evaluation gates

1. Define the product's target population and desired false-accept/false-reject
   rates before choosing sample counts. The existing 100-images-per-class
   script preflight is not a sufficient model-quality target.
2. Maintain an auditable registry for every image: source URL, contributor/
   rights holder, license, commercial permission, attribution text, original
   label, reviewer, capture group, file hash, and permission status.
3. Use a trained, reviewed positive/negative label; record ambiguous or mixed
   images as `uncertain` and exclude them from binary training until adjudicated.
4. Deduplicate exact hashes and manually resolve perceptual-hash candidates.
   Keep original and augmented versions in the same source group; preferably
   generate augmentation only after splitting.
5. Split by capture/source group, not image. Keep the final test set from
   distinct farms/devices/sessions and preferably a separate field collection.
   The existing splitter is seeded group-level but not class-stratified; check
   class coverage and group distribution and improve its assignment if needed.
6. Report confusion matrix, per-subtype recall, false plant acceptance for
   every negative subtype, calibration, and confidence intervals. Select
   thresholds on validation data only; report final metrics once on untouched
   test data.
7. Test threshold stability across lighting, devices, crop/background, and
   geographic subgroups. Do not call quality heuristics or ML Kit a plant
   classifier.

## Acquisition decision

Do not download Open Images, PlantVillage, PlantDoc, or iNaturalist photographs
until the relevant image-level rights and attribution have been reviewed.
Open Images V7 is the recommended first *metadata/licensing audit* because its
official documentation includes verified positive and negative labels.
PlantVillage and PlantDoc can be assessed as positive-only supplements after
their rights and leakage concerns are resolved. No photos were downloaded in
this audit.
