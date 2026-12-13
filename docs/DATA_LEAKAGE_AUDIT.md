# Dataset Duplicate and Leakage Audit

**Audit date:** 2026-12-13  
**Clearance status:** No dataset is approved for training.  
**New leakage run:** None; no cleared data was available.

The evidence below comes from the existing
[dataset manifest](./DATASET_COMPLETION_REPORT.md) and is not a substitute for
a source-group audit. In particular, exact hashes do not identify the same
plant, photographer, farm, capture session, or augmented source.

## Existing manifest findings

| Finding | Recorded result | Interpretation |
|---|---:|---|
| Exact-duplicate groups across indexed content | 6,448 | Repeated byte-identical images exist. |
| Duplicate files beyond unique copies | 6,798 | Do not count as independent samples. |
| Cross-class exact-duplicate groups | 32 | Labels conflict or the same image was assigned to multiple classes; adjudication required. |
| Cross-split exact-duplicate groups | 3 | Supplied split assignment leaks exact duplicates. |
| Cross-source exact-duplicate groups | 0 | Source mappings are incomplete; this does not prove no shared source images. |
| Perceptual-hash candidate pairs | 2,441 | Manual review required; no automatic deletion/merge was done. |
| Historical prepared directory distinct exact hashes | 22,024 of 28,575 records | 5 cross-class groups; no assigned splits or source groups. |

## Per-source split/group status

| Source | Existing split evidence | Leakage/group result |
|---|---|---|
| `Cotton_Crop_Dataset.zip` | Folder names include train, val, and test | Three exact-duplicate groups cross those supplied splits; two cross-class groups; no plant/farm/session group IDs. Supplied split labels are not treated as validated. |
| Cotton leaf disease archive | Original and augmented nested archives; no trustworthy train/validation/test map | 222 exact duplicate groups and 25 cross-class groups in indexed contents; augmented derivatives cannot be safely assigned independently without lineage. |
| `wfd_dataset.zip` | No split or class metadata | 2,414 unlabeled files; source groups and leakage cannot be evaluated. |
| Historical `fasal_dataset` | No assigned split in QC manifest | 28,575 records; source-to-file mapping incomplete; no group IDs. |
| Hugging Face/Mendeley/Zenodo references | Cards or source records describe some split structures, but project did not download images | No project-level cross-split hash check, source-group check, or identity mapping was performed. |

## Gate

No train/validation/test manifest was created or accepted. Before a future
training run, hash all legally cleared original images across sources, review
the 2,441 perceptual candidates, group by verified plant/farm/source/capture
session, keep augmentations with their source group, then produce and validate
group-disjoint splits. The supplied split folders must not be used until their
cross-split duplicates and provenance are resolved.
