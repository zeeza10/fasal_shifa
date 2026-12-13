# First Crop Model Recommendation

## Decision

**No crop is ready for genuine model training today.** The most defensible
candidate to prioritize for clearance is **cotton**, using the
[Project-AgML Cotton Leaf Disease Classification Bangladesh 2 raw
config](https://huggingface.co/datasets/Project-AgML/cotton_leaf_disease_classification_bangladesh_2)
as a source to audit, not the existing mixed `fasal_dataset` folder.

This is a clearance-first recommendation, not approval to train or a claim
that the current crop labels are reliable.

## Evidence for cotton as the first candidate

- The card publishes a raw set of 2,137 images across seven classes, with
  documented per-class counts from 116 to 578: Bacterial Blight 250; Curl
  Virus 431; Healthy Leaf 257; Herbicide Growth Damage 280; Leaf Hopper
  Jassids 225; Leaf Redding 578; and Leaf Variegation 116.
- The source is Bangladesh-specific, which is more relevant to South Asian
  agriculture than unrelated single-crop laboratory imagery.
- The dataset card declares CC BY 4.0. That license permits commercial reuse
  with attribution if the depositor had the necessary rights.
- The raw configuration is the relevant source; its 7,000-image augmented
  configuration is not 7,000 independent observations and must not be split
  separately from its source images.

## Why training remains blocked

- The uploader's license declaration is not an independent audit of ownership
  or third-party image rights. The original source URLs and rights holders for
  each image have not been verified.
- The card's class distribution is documented, but independent agronomist
  review, diagnostic criteria, and label-error rates are not.
- The card does not provide farm/plant/session groups or a verified
  group-disjoint split. The existing 100-image training preflight is not a
  performance or readiness threshold.
- The historical prepared folder has only 250 bacterial blight, 431 curl, and
  257 healthy files attributed to this source, plus 25 files in an Alternaria
  folder from a different dataset that mixes real and synthetic images. Its
  290 healthy lemon and other crop counts also demonstrate that source-to-file
  mapping must be reconciled before use.
- Cotton leaf-curl and other diseases require crop-disease expertise; labels
  should not be inferred from directory names alone.

## Other crop candidates considered

| Crop | Evidence | Reason not selected as first training dataset |
| --- | --- | --- |
| Maize | Mendeley DOI `10.17632/hmkd6nbngr.1` lists CC BY 4.0 and five classes; its record says images were manually reviewed. | Original description says images come from field and public repositories; the HF mirror has 12,395 images while the Mendeley abstract says approximately 17,000; per-class counts and per-image provenance are absent. The local numeric-label extractor has no source URL and maps `Corn Leaf Blight`-like data to `Northern Leaf Blight` without an authoritative mapping. |
| Sugarcane | Project-AgML card reports 6,748 images across 11 classes. The separate Mendeley record `10.17632/69s3nh72rr.1` has CC BY 4.0 and describes 303 Maharashtra field images across healthy, red rot, and white leaf. | These are at least two datasets with different label sets and source groups. The Mendeley record does not publish per-class counts in the reviewed page; the prepared red-rot subset has 197 files but only 132 exact-unique images. Expert label review and splits are absent. |
| Wheat | Yellow Rust 19 card reports 20,421 examples and severity labels; the powdery-mildew source has 445 images and 2,033 boxes under a Zenodo CC BY 4.0 record. | The severity-label collapse into one rust class needs primary-source validation; the Yellow Rust 19 source license/owner was not independently confirmed. Powdery mildew boxes are not automatically whole-image disease labels. Prepared data has no capture-group split and contains substantial duplicates. |
| Lemon | Dedicated Project-AgML card declares CC BY 4.0 and reports 1,354 raw images in nine classes. | The present Fasal folder mixes citrus classes with lemon labels, and its 290 healthy count does not reconcile with the source card's 210. This is not a reason to choose lemon merely because it appears in the UI. |

## Go/no-go criteria for a cotton pilot

1. Obtain and preserve the original dataset card, source publication, and
   written/recorded evidence that the licensor can grant the required training
   and commercial rights; audit third-party images individually.
2. Freeze the raw, non-augmented revision and reconcile all seven class counts
   against source files. Record file hashes and attribution metadata.
3. Have a qualified crop-disease reviewer audit class definitions and a
   blinded sample from every class; correct/withdraw ambiguous labels.
4. Record farm/plot/plant/capture-session groups and collect additional
   independent images where class or group coverage is inadequate.
5. Create a group-disjoint train/validation/test manifest and an independent
   Pakistan field test set. Resolve exact and perceptual duplicates first.
6. Only then run an explicitly approved research training job. Do not expose
   disease predictions in the app until calibration, external evaluation, and
   deployment gates pass.

Until these gates pass, model status remains `MODEL_NOT_TRAINED` and crop
disease diagnosis remains unavailable.
