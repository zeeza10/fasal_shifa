# Pakistan Field Data Collection Workflow

**Status:** Operational procedure for collecting and reviewing original field images. This document does not grant rights to any image and does not authorize model training by itself.

## 1. Prepare a collection session

1. Select one crop and a target district/tehsil. Record the collection session using a pseudonymous `session_id`; do not put a farmer's name, phone number, CNIC, or exact home/farm address in the annotation CSV.
2. Agree the target classes with a qualified agronomist or plant pathologist before collecting. Keep the class list versioned. Include `unknown_or_uncertain` and `not_applicable`; do not force a disease label when evidence is weak.
3. Prepare a separate set of non-plant and difficult negative examples (people, animals, soil, tools, sky, packaging, unrelated leaves, and blurry/obstructed images). These are for testing image validation, not disease classes.
4. Give the owner/photographer a clear explanation of intended use. Obtain documented permission before capture or transfer. Permission must explicitly cover the intended research, model-training, app demonstration, and/or commercial use. If commercial use is not granted, mark it false.

## 2. Capture original images

- Photograph the actual plant in the field. Do not use web images, screenshots, images forwarded from social media, or images from another dataset unless separately cleared and recorded.
- Capture a useful overview and close-up of the affected plant/leaf. Take multiple angles only when they add information; avoid making many near-identical shots.
- Include healthy examples for the same crop, growth stage, and region where possible.
- Keep the original file unchanged in a restricted raw folder. Make a separate working copy for resizing, cropping, or EXIF removal.
- Avoid faces, vehicle plates, documents, house numbers, and other identifying content. Do not publish precise GPS coordinates. If a photo unintentionally contains personal information, quarantine it for privacy review rather than silently editing the original.
- Record capture date, district/tehsil at an appropriately broad level, crop, plant part, growth stage, device, and pseudonymous session/plant/group identifiers.

## 3. Assign provenance and rights

1. Give every image a stable unique `image_id` (for example `FSH-2026-000001`). Never reuse an ID.
2. Calculate SHA-256 from the original bytes and record it in `sha256`. A changed file gets a new hash and a traceable derivative record.
3. Record the actual source and a permission/consent reference. Keep signed forms or permission evidence in a restricted location separate from the CSV.
4. Use `rights_status=pending_review` until a responsible reviewer has checked the permission and its scope. Only mark `cleared` when evidence covers every intended use. Do not infer rights from a website, dataset card, or a contributor's upload alone.
5. Never put names, phone numbers, email addresses, CNICs, signatures, or exact farm coordinates in the CSV. Use pseudonymous IDs and restricted consent records.

## 4. Label and review

- A qualified agronomist/plant pathologist assigns crop, plant part, disease/condition, severity, and growth stage where identifiable.
- Use the controlled vocabulary agreed for the project. Record `unknown_or_uncertain` when the image cannot support a confident diagnosis.
- Record reviewer pseudonym/role and review date. High-impact or uncertain labels should receive a second independent review. Resolve disagreements through an adjudication record; preserve the original opinions.
- A disease label is not a treatment recommendation. Treatment content requires its own authoritative review.

## 5. Quality control and leakage prevention

- Verify each file decodes, has a supported image format, and is not corrupt or blank.
- Check exact SHA-256 duplicates and run perceptual/near-duplicate review. Keep related images from the same plant, farm, capture session, or burst in one split group.
- Do not split images randomly when related photos can cross train/validation/test boundaries. Split by the strongest available grouping key (farm/plant/session) and record the split-manifest version separately.
- Keep a geographically or temporally independent field holdout where feasible. Do not tune thresholds on the final holdout.
- Do not silently delete cross-class duplicates or ambiguous images. Quarantine them for expert review and record the decision.

## 6. Dataset release gate

A dataset may enter a training manifest only when all of the following are true:

- source and chain of custody are recorded;
- rights are reviewed and explicitly cleared for the intended use;
- privacy review is complete;
- image integrity and duplicate checks are complete;
- labels are reviewed by qualified personnel;
- group identifiers and split assignments prevent leakage;
- excluded/quarantined records are documented;
- a dataset version, annotation schema version, and reviewer sign-off are recorded.

A CSV row marked `cleared` is necessary but not sufficient: the underlying permission evidence must be checked. Dataset clearance is use-specific. Research permission does not automatically mean commercial permission.

## 7. Suggested folder layout

```text
ml/data_collection/
  README.md
  annotations_template.csv
  raw_restricted/       # original images; do not commit to Git
  working/              # controlled copies for QC/annotation
  quarantine/           # restricted; unresolved rights/privacy/label cases
  manifests/            # versioned CSV/JSON manifests; no personal data
  consent_records/      # restricted and stored outside public Git
```

Do not commit photographs, consent forms, private metadata, tokens, or personal information to this repository. The template is a blank schema only.

## 8. Controlled values used by the template

- `source_type`: `original_field_capture`, `owner_supplied_original`, `other`.
- `rights_status`: `pending_review`, `cleared`, `rejected`, `unknown`.
- `allowed_use_research`, `allowed_use_training`, `allowed_use_app_demo`, `allowed_use_commercial`: `true`, `false`, or `unknown`.
- `consent_status`: `not_requested`, `pending`, `granted`, `refused`, `not_applicable`.
- `label_status`: `unreviewed`, `expert_reviewed`, `second_review_required`, `adjudicated`, `uncertain`, `rejected`.
- `image_kind`: `plant_leaf`, `whole_plant`, `other_plant_part`, `non_plant`, `uncertain`.
- `split_group_id`: stable pseudonymous group key; all related images must share it. Actual split assignment belongs in a versioned split manifest, not inferred from this template.
- Use ISO dates (`YYYY-MM-DD`) and lowercase `true/false/unknown` values. Leave a field empty only when it genuinely does not apply; explain why in `notes` or `exclusion_reason`.
