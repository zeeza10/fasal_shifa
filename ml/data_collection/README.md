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
