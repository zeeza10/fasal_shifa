# Field data annotation tools

## Files

- `annotations_template.csv`: blank metadata schema; it contains no image data.
- `../../ml/validate_field_annotations.py`: standard-library-only CSV metadata validator.

## Keep collected data private

Do not commit field photographs, consent forms, signed permissions, farmer identifiers, exact farm coordinates, or private metadata to Git. Keep originals and permission evidence in approved restricted storage. The CSV should contain pseudonymous IDs and broad location fields only.

## 1. Create an annotation file

Copy `annotations_template.csv` to a private working location, then add one row per original image. Do not edit the template itself.

## 2. Run basic checks

From the repository root, with Python 3.11:

```powershell
py -3.11 ml/validate_field_annotations.py "C:\private\fasal_shifa\annotations.csv"
```

## 3. Check files and hashes

If the CSV's `relative_path` values are relative to a private image folder:

```powershell
py -3.11 ml/validate_field_annotations.py "C:\private\fasal_shifa\annotations.csv" --image-root "C:\private\fasal_shifa\working"
```

This checks that each referenced file exists under the specified root and that its SHA-256 matches the CSV. It does not decode images or assess their contents.

## 4. Run the proposed training metadata gate

```powershell
py -3.11 ml/validate_field_annotations.py "C:\private\fasal_shifa\annotations.csv" --image-root "C:\private\fasal_shifa\working" --release-check
```

A successful result means only that the checked CSV fields meet the script's metadata rules. It does not establish ownership, valid consent, legal rights, privacy compliance, agronomist competence, correct diagnosis, absence of near-duplicates, or approval to train. A human release review and the project's formal dataset sign-off are still mandatory.

## Exit codes

- `0`: no metadata errors (warnings may still be printed).
- `1`: one or more validation errors.

The validator uses Python's standard library and requires no additional pip packages.


## 5. Run a technical dataset readiness audit

The audit checks file existence, SHA-256 integrity, duplicate image bytes/IDs, safe paths, image decoding (when Pillow is installed), class image counts, and independent source-group counts. It writes a JSON report to your private working folder:

\`\`\`powershell
py -3.11 ml/audit_dataset_readiness.py --annotations "C:\\private\\fasal_shifa\\annotations.csv" --image-root "C:\\private\\fasal_shifa\\working" --output "C:\\private\\fasal_shifa\\dataset_readiness_report.json"
\`\`\`

The default development thresholds are 100 images and 3 independent groups per class. These are minimum screening thresholds, not evidence of production quality. Install Pillow in the local Python environment if you want image decoding and dimensions checked; without Pillow, those checks are reported as skipped.

A technical pass never grants permission to train. The report always keeps \`human_release_review_required=true\` and \`training_authorized=false\`. Review source rights, consent, privacy, expert labels, source independence, and formal dataset clearance separately. Do not commit the private CSV, image folder, or generated report to GitHub.
