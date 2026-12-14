# Sugarcane Dataset Clearance Review

**Review date:** 2026-12-14  
**Candidate:** Sugarcane Leaf Dataset, Mendeley Data V1, DOI 10.17632/355y629ynj.1  
**Hugging Face mirror under review:** Project-AgML/sugarcane_leaf_disease_classification  
**Decision:** PENDING_LEGAL_REVIEW — do not train or bundle this dataset yet.  
**Scope:** Public-source evidence review only. No image archive was downloaded in this review.

## 1. Executive decision

This is the strongest currently identified Sugarcane candidate for the first Fasal Shifa crop model. Its primary Mendeley record identifies four contributors, declares CC BY 4.0, and reports 6,748 sugarcane leaf images. The associated 2024 Data in Brief article describes field collection in Kendur, Pune district, Maharashtra, and says the disease categories were checked with the Botany Department of Rashtrapita Mahatma Gandhi Arts and Science College in Nagbhid, Chandrapur.

However, clearance is not complete. The Hugging Face card cites a different Mendeley DOI whose own record describes 7,134 images and 12 classes, not this 6,748-image/11-class release. A July 2026 published audit also found substantial exact and near-duplicate content in the 6,748-image dataset. The CC BY 4.0 declaration is useful permission evidence, but this review has not obtained a direct rights-holder confirmation that all included photographs and associated material were within the contributors' authority to license.

**No training approval is granted by this report.**

## 2. Primary source and identity reconciliation

| Evidence | What it establishes | What remains unresolved |
|---|---|---|
| [Mendeley Data V1, DOI 10.17632/355y629ynj.1](https://data.mendeley.com/datasets/355y629ynj/1) | Title “Sugarcane Leaf Dataset”; published 8 July 2023; contributors Sandip Thite, Yogesh Suryawanshi, Kailas Patil, and Prawit Chumchu; 6,748 images; CC BY 4.0; class-specific ZIP files are listed. | The public record does not itself provide a signed rights-holder statement or item-level image provenance. |
| [2024 Data in Brief article, DOI 10.1016/j.dib.2024.110268](https://doi.org/10.1016/j.dib.2024.110268) | Describes the 6,748-image dataset, fieldwork at Kendur, Shirur, Pune, Maharashtra, and disease-category confirmation by the Botany Department at Rashtrapita Mahatma Gandhi Arts and Science College. | It does not supply a per-image photographer/source manifest or a separate explicit statement resolving third-party rights in every image. |
| [Hugging Face Project-AgML card](https://huggingface.co/datasets/Project-AgML/sugarcane_leaf_disease_classification) | Declares CC BY 4.0 and shows 6,748 rows and the 11 labels/counts below. | Its citation points to DOI 10.17632/9twjtv92vk.1, which is a different Mendeley record. The mirror-to-primary-file identity and conversion history must be verified before treating it as the same release. |
| [Different Mendeley record, DOI 10.17632/9twjtv92vk.1](https://data.mendeley.com/datasets/9twjtv92vk/1) | This record is titled “Sugarcane Leaf Image Dataset”; it describes 7,134 images and 12 classes, and also declares CC BY 4.0. | It is not the 6,748-image, 11-class V1 record. Do not silently treat the two records as interchangeable. |
| [Indian Biological Images Archive study record](https://ibdc.dbt.gov.in/ibia/study_details_print/PPS_1000000023/) | Registers 6,748 sugarcane leaf images and identifies the research study and investigators; its annotation description says images were sent for category confirmation to the Botany Department. | The archive record labels access as Open Access, but the reviewed record does not independently settle all downstream copyright/licensing questions. |

### Identity conclusion

For this project, the intended 6,748-image candidate should be referenced to Mendeley DOI 10.17632/355y629ynj.1 and the 2024 article DOI 10.1016/j.dib.2024.110268. The Hugging Face mirror's citation mismatch is a provenance issue that must be reconciled with the dataset publisher/uploader. Do not use the 7,134-image DOI as evidence for the 6,748-image archive.

## 3. Published labels and class counts

The Mendeley record and 2024 article describe 11 categories: nine disease categories, healthy leaves, and dried leaves. The Hugging Face card reports:

| Original label in HF card | Images |
|---|---:|
| Banded Chlorosis | 471 |
| Brown Spot | 1,722 |
| BrownRust | 314 |
| Dried | 343 |
| Grassy shoot | 346 |
| Healthy | 430 |
| Pokkah Boeng | 297 |
| Sett Rot | 652 |
| Smut | 316 |
| Viral Disease | 663 |
| Yellow Leaf | 1,194 |
| **Total** | **6,748** |

These are publisher/card counts, not a fresh count from downloaded image files. Preserve original labels exactly in the provenance manifest. Any normalized label or treatment mapping must be a separate reviewed field. In particular, do not silently rename Viral Disease to Mosaic or BrownRust to Brown Rust in the source manifest.

The 2024 article reports that field images were collected at one farm in Kendur, Shirur, Pune district, Maharashtra, and that the Botany Department at Rashtrapita Mahatma Gandhi Arts and Science College confirmed disease categories. This is useful label-provenance evidence, but it is not a substitute for Fasal Shifa's own agronomist review or validation on Pakistani field images.

## 4. License and use interpretation

The primary Mendeley V1 record declares **CC BY 4.0**. If validly applied by a party authorized to license the material, CC BY 4.0 permits copying, adaptation, and commercial as well as non-commercial use subject to its conditions, including appropriate attribution, a license link, indication of changes, and no implied endorsement.

Required attribution should identify the dataset title, named contributors, Mendeley Data V1, DOI 10.17632/355y629ynj.1, CC BY 4.0, and changes made. Preserve a copy of the source record and license evidence with the dataset manifest.

This review does not infer that a license declaration alone proves the uploader or every contributor had authority over every included photograph, annotation, or third-party component. Obtain written confirmation from the corresponding dataset author/publisher that the CC BY 4.0 grant covers the complete image package and associated labels, and clarify whether any third-party images or restrictions are present.

## 5. Newly identified duplicate and leakage evidence

A letter published in Data in Brief on 10 July 2026 audited the same 6,748-image dataset and reported:

- All 6,748 images were readable; no corrupt images were found.
- 1,051 exact-duplicate groups involved 2,104 images; after retaining one representative per exact group, 5,695 images remained.
- 202 identical pHash groups involved 458 images; these were flagged for attention, not automatically removed.
- Deep-feature similarity at cosine similarity >= 0.990 found 1,968 pairs and 582 near-duplicate groups involving 1,929 images.
- Keeping one representative from each near-duplicate group left 4,348 images.
- Seven high-similarity pairs at the 0.990 threshold crossed class labels and require manual inspection.
- In the random-split leakage analysis, 71 identical-pHash groups crossed split boundaries and involved 178 images.
- The letter reports mean macro F1 0.9774 for a random split without duplicate control and 0.9645 for a duplicate-aware group split in its comparison.

Source: [Letter to the Editor, Data in Brief 67 (2026), DOI 10.1016/j.dib.2026.113069](https://doi.org/10.1016/j.dib.2026.113069).

These findings make duplicate-aware review mandatory. They do not prove that every flagged near-duplicate is an erroneous label. We must reproduce the exact-hash audit on the exact source revision, manually adjudicate cross-class candidates, and group repeated/near-identical content so no related images leak across train, validation, and test. Do not simply delete every perceptual or deep-feature match without review.

## 6. Clearance gates and current status

| Gate | Status | Required evidence/action |
|---|---|---|
| Primary source identified | PARTIAL_PASS | Primary Mendeley V1 record and 2024 article identified. |
| Source identity and mirror match | FAIL_PENDING | Resolve why the HF card cites the 7,134-image/12-class DOI while showing 6,748 images/11 classes. Obtain mirror conversion/revision mapping. |
| License declaration found | PASS_WITH_CONDITION | Mendeley V1 record declares CC BY 4.0. Archive the record and legal code/deed. |
| Rights-holder authority and content coverage | PENDING_LEGAL_REVIEW | Obtain written confirmation that the contributors had authority to license all photographs and that the grant covers images, labels, and metadata. Identify any third-party material. |
| Original class definitions | PARTIAL_PASS | Paper and card publish 11 categories. Preserve exact source labels; obtain class-definition/diagnostic guidance for ambiguous labels. |
| Label quality | PARTIAL_PASS | Paper reports Botany Department category confirmation. Fasal Shifa agronomist review and cross-class duplicate adjudication remain outstanding. |
| Exact duplicate and near-duplicate audit | FAIL_PENDING | Reproduce published duplicate findings against the exact archive; resolve cross-class candidates; create reviewed clusters. |
| Group-disjoint split | FAIL_PENDING | Build source/plant/capture groups and a duplicate-aware split manifest. The dataset's one-farm collection context limits independent group evidence. |
| Pakistan field representativeness | FAIL_PENDING | Collect a separate, permissioned Pakistan field test set; do not use it for training or threshold tuning. |
| Training approval | NOT_APPROVED | All required legal and technical gates must pass and a new approval report must be signed off. |

## 7. Required next actions

1. Contact the corresponding author/dataset publisher through the official Mendeley/2024 article contacts. Request written confirmation of rights authority, CC BY 4.0 coverage, third-party content, and the exact source revision used by the Hugging Face mirror.
2. Resolve the DOI mismatch: 355y629ynj.1 is the 6,748-image/11-category record; 9twjtv92vk.1 is a separate 7,134-image/12-category record. Record the correct immutable source URL and file revision for every acquired file.
3. Only after the license and identity review, acquire the primary Mendeley V1 archive (not an unverified mirror) into a quarantined research location. Preserve original ZIPs unchanged and record download date, URL, file names, sizes, and SHA-256 hashes.
4. Reproduce exact-byte and exact-pixel duplicate detection; run pHash and deep-feature similarity review. Manually adjudicate cross-class candidates and document decisions. Keep all related images in the same split group.
5. Verify every original class against the paper's class definitions and have a qualified crop specialist review uncertain labels. Keep source labels unchanged and store reviewed labels separately.
6. Create and validate a group-disjoint train/validation/test manifest. Do not rely on random image-level splitting. Retain a separate Pakistan field test set collected with documented permissions.
7. Publish a new APPROVED_FOR_TRAINING decision only after the rights, label, duplicate, group, and split gates pass. Until then, do not train, export, or bundle a Sugarcane model.

## 8. Primary references

- Mendeley Data V1 (6,748 images): https://data.mendeley.com/datasets/355y629ynj/1
- Original Data in Brief article: https://doi.org/10.1016/j.dib.2024.110268
- Hugging Face mirror/card: https://huggingface.co/datasets/Project-AgML/sugarcane_leaf_disease_classification
- Different Mendeley record cited by the HF card (7,134 images): https://data.mendeley.com/datasets/9twjtv92vk/1
- Indian Biological Images Archive study: https://ibdc.dbt.gov.in/ibia/study_details_print/PPS_1000000023/
- 2026 duplicate/leakage audit letter: https://doi.org/10.1016/j.dib.2026.113069
- Creative Commons Attribution 4.0 deed: https://creativecommons.org/licenses/by/4.0/
- Creative Commons Attribution 4.0 legal code: https://creativecommons.org/licenses/by/4.0/legalcode
