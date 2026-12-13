# Dataset Acquisition Log

**Audit date:** 2026-12-13  
**Result:** No image dataset was acquired in this work because no source passed
the legal clearance gate. No archive was extracted, overwritten, moved, or
copied into a training directory.

## Acquisition events in this work

| Date | Dataset | Source/version | Action | Image bytes acquired | Checksums / destination |
|---|---|---|---|---:|---|
| 2026-12-13 | Ten Hugging Face dataset repositories listed in the [authentication audit](./HUGGINGFACE_AUTHENTICATION_AUDIT.md) | Public Hub/API metadata | Metadata and dataset-builder checks only; five direct API dry runs returned one JSON row each | 0 | No image files saved; no dataset checksum or acquisition manifest created |

Hub `dataset_info`, `load_dataset_builder`, and `datasets-server` metadata
requests were not dataset acquisitions. The direct API dry runs did not open
the returned image URLs. No `load_dataset` call was run.

## Pre-existing local archives

These files predate this audit. File timestamps are filesystem metadata and
are not treated as verified download dates.

| Archive | Current location | Size | Original URL / owner | Acquisition date | SHA-256 | Handling / clearance |
|---|---|---:|---|---|---|---|
| `wfd_dataset.zip` | `C:\Users\MICRO\Downloads` | 5,088,134,466 bytes | Unknown; not supplied or found in archive | Unknown | Not computed in this audit | Preserved; blocked for missing source, license, and labels |
| `Cotton_Crop_Dataset.zip` | `C:\Users\MICRO\Downloads` | 250,033,098 bytes | Unknown; not supplied or found in archive | Unknown | Not computed in this audit | Preserved; blocked for missing source/license and unverified labels/splits |
| `Cotton Leaf Image Dataset for Disease Classificati.zip` | `C:\Users\MICRO\Downloads` | 420,747,331 bytes | Unknown; not supplied or found in archive | Unknown | Not computed in this audit | Preserved; blocked for missing source/license and unverified labels/groups |

The existing archive inventory and prior QC evidence are linked in the
[provenance register](./DATASET_PROVENANCE_REGISTER.md) and
[QC report](./DATASET_QC_REPORT.md). A historical `fasal_dataset` image
directory was absent from the repository and from the known prior session
`files` directory during this audit; its old QC manifest is not a replacement
for source files or acquisition records.

## Deferred acquisition layout

No `datasets/raw/`, `datasets/processed/`, or `datasets/manifests/` content was
created because there is no approved dataset to place there. After a source is
cleared, preserve its original archive unchanged, record source URL, owner,
license evidence, version/revision, acquisition timestamp, exact file count,
and SHA-256 before producing a separate processed copy. Never overwrite an
earlier acquisition.
