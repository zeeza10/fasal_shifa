# Fasal Shifa — Pakistan Field Image Collection & Annotation Protocol

**Status:** Protocol for prospective, permissioned data collection. It does not approve any existing dataset or authorize model training.  
**Applies to:** Cotton, wheat, sugarcane, maize, lemon/citrus, healthy leaves, and non-plant hard negatives.

## 1. Purpose and non-negotiable rules

Build a traceable, locally representative image dataset that can support plant validation, leaf localization, crop identification, and disease classification.

- Collect only images captured by the project team or supplied under documented permission from the photographer and, where applicable, landowner/institution.
- Obtain informed consent before collecting identifiable people, private property, or personal information. Prefer framing that excludes faces, vehicle plates, house numbers, and other identifiers.
- Record the source, date, permission scope, and allowed uses for every collection session.
- Do not scrape social media, websites, or messaging groups and assume that public visibility grants reuse rights.
- Never infer disease labels from folder names, filenames, or a model prediction. Labels require qualified review.
- Do not place images into training, validation, or test sets until provenance, consent, label review, and group assignment are complete.
- Do not train or publish a model using data marked pending, disputed, rejected, or restricted.

## 2. Collection plan

Collect across multiple districts and farms in Pakistan, including variation in cultivar, growth stage, season, disease severity, camera/device, distance, lighting, background, and image orientation. Record the actual district and farm code; do not invent missing location data.

For each crop/disease class, aim for multiple independent farms and plants rather than many near-identical photos of one leaf. Capture whole-plant/context views, clear leaf close-ups showing symptoms and healthy tissue, multiple leaves/plants where available, early/moderate/severe symptoms when an expert can identify them, healthy examples from the same crop and comparable growth stages, and difficult but valid images with shadows, clutter, soil/background, partial occlusion, and varied phones.

The existing 100-images-per-class value is only a development preflight minimum, not a target or proof of adequacy. Set final sample sizes after a coverage review and independent agronomist input.

## 3. Non-plant and out-of-scope set

Collect a separately consented and licensed negative set to test rejection. Include representative examples of:
- People, hands, faces, clothing, and body parts.
- Animals and insects.
- Vehicles, machinery, tools, buildings, and household objects.
- Food, fruit, packaged goods, soil, rocks, sky, and water.
- Non-leaf plant parts (stems, roots, flowers, seeds) and unrelated vegetation.
- Blurry, dark, overexposed, corrupted, and ambiguous images.

Keep hard negatives distinct from crop/disease classes. A face detector is not a substitute for this dataset or a plant/non-plant classifier. Do not treat every green object as a plant.

## 4. Required metadata record

Maintain one CSV/JSONL row per original image. Required fields:

| Field | Meaning |
|---|---|
| image_id | Stable unique ID; never use a person's name |
| relative_path | Relative path under the controlled dataset root |
| sha256 | SHA-256 of original file bytes |
| photographer_id | Pseudonymous collector ID |
| source_type | project_capture, partner_capture, or licensed_source |
| permission_record_id | Link to signed consent/permission record |
| rights_status | pending, cleared, restricted, or rejected |
| allowed_uses | Explicit scope: research, training, app distribution, commercial use, redistribution |
| capture_date | ISO date where known |
| district | Actual district or unknown |
| farm_id | Pseudonymous farm/session code |
| plant_id | Stable pseudonymous plant code within farm |
| session_id | Collection session code |
| crop | Controlled crop identifier or unknown |
| label | Expert-assigned class or unverified |
| label_status | pending, single_review, expert_consensus, or rejected |
| reviewer_id | Pseudonymous qualified reviewer identifier(s) |
| severity | Expert-defined value or not_assessed |
| growth_stage | Recorded value or unknown |
| device | Device/camera model if known |
| notes | Non-identifying observation; no personal data |

Never commit consent forms, personal contact details, precise private farm coordinates, or raw personal data to a public repository. Store them in access-controlled storage and reference them using permission_record_id.

## 5. Annotation and review

1. A trained annotator assigns crop and symptom candidates; annotators must be allowed to mark uncertain or unknown.
2. A qualified agronomist/plant pathologist independently reviews disease labels against visible symptoms and, where necessary, field context or laboratory confirmation.
3. Resolve disagreements through a second independent expert. If unresolved, retain uncertain and exclude the sample from supervised disease training.
4. Record the reviewer, date, label version, and rationale for any change.
5. Do not label a disease solely from a visual resemblance when multiple diseases or nutrient/environmental stresses can produce similar symptoms.
6. Keep a separate annotation version history; never silently overwrite original labels.

## 6. Group-safe split policy

Use farm_id, plant_id, and session_id to form a stable group_id. All images from the same plant and closely related capture session must remain in one split. Where practical, hold out entire farms or districts for external evaluation.

- Training split: model fitting only.
- Validation split: model selection and development decisions.
- Calibration split: confidence/rejection threshold selection, kept separate from final test.
- Test split: locked, one-time final evaluation.
- External Pakistan field set: separately collected from farms not represented in training/validation and not used for model selection.

Do not randomly split individual images. Run exact-byte and perceptual near-duplicate audits before split approval and manually review cross-class candidates. Record manifest hash, dataset hash, and split counts.

## 7. Quality control and security

- Preserve originals read-only; create derived resized/normalized copies in a separate directory.
- Verify file type by decoding, not filename extension. Reject corrupt files and document exclusions.
- Strip EXIF GPS and unnecessary personal metadata from working copies; retain only approved capture metadata in the controlled register.
- Check exact duplicates, near duplicates, label conflicts, class imbalance, and source leakage.
- Encrypt storage, restrict access, back up evidence, and define a retention/deletion process.
- Do not upload private field images to public GitHub or public dataset hosting.
- Keep an audit trail for every accepted, rejected, relabeled, or removed image.

## 8. Training release gate

A collection is eligible for a training review only when:
- Rights and permission are cleared for the exact intended use.
- Every included image has traceable source and permission evidence.
- Labels have passed the required expert review.
- Group IDs and splits have been independently checked.
- Duplicate/leakage checks have been completed and reviewed.
- Class coverage, hard-negative coverage, and Pakistan field representativeness have been assessed.
- A dataset card records collection method, limitations, geography where appropriate, license, attribution, and intended/prohibited uses.

Passing this gate authorizes a controlled experiment review, not production deployment. Production use still requires held-out evaluation, calibration, TFLite parity, Android device testing, and documented model approval.

## 9. Collection session checklist

- [ ] Collector and farm/session codes assigned.
- [ ] Photographer and landowner/institution permissions recorded.
- [ ] Intended uses explicitly include ML training and app/commercial distribution where required.
- [ ] No unnecessary identifiable people or private information in frame.
- [ ] Crop, plant, farm, and session metadata recorded.
- [ ] Original files preserved and hashed.
- [ ] Expert label review requested; uncertain labels remain uncertain.
- [ ] Rights and label status remain pending until evidence is reviewed.
- [ ] Images are excluded from training until the release gate is approved.

## 10. Current project decision

This protocol creates a path to collect an original Pakistan field dataset while third-party dataset rights are being clarified. It does not change the current status of Sugarcane or any other dataset. Existing unverified archives and public mirrors remain excluded from training until separately cleared.
