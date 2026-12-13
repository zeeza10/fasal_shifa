# Dataset Training Approval Report

**Decision date:** 2026-12-13  
**Result:** **NO DATASET APPROVED — TRAINING MUST NOT START**

## Gate results

| Required gate | Result | Evidence / blocker |
|---|---|---|
| Exact source and rights holder documented | Fail for all current candidates | Three local archives lack source URLs/owners; several HF mirrors lack underlying source attribution; historic prepared-folder mappings are incomplete. |
| Permission for academic training documented for covered content | Fail | Some cards/records declare permissive licenses, but coverage and authority for included third-party photographs, labels, annotations, and metadata are not independently established. |
| Commercial-use status documented | Fail as a project-wide clearance | Standard CC BY/CC0 licenses can permit commercial reuse when validly applied; source rights and asset coverage remain unresolved. CC BY-SA model/app consequences also need legal review. |
| Authoritative class mapping and expert label review | Fail | Folder labels, card labels, numeric labels, mixed synthetic data, severity mappings, and detection boxes require review. |
| Complete source/image manifest | Fail | No complete file-to-source/rightsholder/license/attribution manifest exists for local or prepared images. |
| Decode/quality and duplicate review | Fail for training | Historical QC exists, but 2,441 perceptual candidates require review and no approved dataset has passed a full QC gate. |
| Group-disjoint train/validation/test manifests | Fail | Historical prepared data has no splits/groups; the supplied cotton archive contains three exact-duplicate groups crossing supplied splits. |
| Class-size and study-design justification | Fail | The existing `min_images=100` is only a preflight, not a sample-size or quality justification; several classes are below it and labels/counts may be unreliable. |

## Dataset decisions

The authoritative dataset-by-dataset status is in the
[licensing and clearance master report](./DATASET_LICENSING_AND_CLEARANCE_MASTER_REPORT.md).
In summary:

- Local ZIP archives: `BLOCKED_NO_LICENSE`.
- Historical prepared `fasal_dataset`: `BLOCKED_UNVERIFIED_PROVENANCE`.
- Project-AgML, InriaXagriscienceFM, Mendeley, and Zenodo candidates: generally
  `PENDING_LEGAL_REVIEW`; their license declarations do not resolve original
  image rights or technical data quality.
- PlantVillage, PlantDoc, Open Images, and iNaturalist candidates:
  `PENDING_LEGAL_REVIEW` pending content-level rights and task-specific
  validation.
- Rice: `BLOCKED_UNVERIFIED_PROVENANCE`; no source candidate was found, and
  rice is not currently supported in the application.

No dataset meets `APPROVED_FOR_TRAINING` or `APPROVED_WITH_CONDITIONS`. The
decision is not an approval to use any subset of a dataset.

## Reopening the gate

For any proposed source, supply primary-publisher evidence of the rights
holder and intended-use grant; verify image-level or source-batch coverage for
images, labels, annotations, and metadata; document attribution and
ShareAlike/restrictions; verify original class definitions with a qualified
crop reviewer; and create a source/group manifest with duplicate-reviewed,
group-disjoint splits. After those checks, repeat QC and seek a new written
training approval report. Do not use any of the current datasets meanwhile.
