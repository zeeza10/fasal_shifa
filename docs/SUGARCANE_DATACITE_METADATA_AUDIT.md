# Sugarcane DataCite Metadata Audit

**Audit date:** 2026-12-16  
**Audit type:** Public metadata only; no dataset files or image bytes retrieved.  
**Scope:** Mendeley Data DOI `10.17632/355y629ynj.1` and `10.17632/9twjtv92vk.1`.  
**Decision:** Both records remain `PENDING_LEGAL_REVIEW`; neither is approved for training.

## Method and reproducibility

The project updated and ran `ml/probe_mendeley_oai.py` on Windows with Python 3.11. The script made unauthenticated DataCite REST API requests for the two exact DOI identifiers and saved the full JSON responses locally:

- `ml/reports/sugarcane_source_manifests/oai_probe/355y629ynj_1_datacite.json`
- `ml/reports/sugarcane_source_manifests/oai_probe/9twjtv92vk_1_datacite.json`

The same run also confirmed successful HTTP 200 responses and valid XML for Mendeley OAI-PMH `Identify` and `ListMetadataFormats`. The endpoint advertised `oai_dc`, `datacite`, and `oai_datacite` metadata formats. These two OAI verbs do not identify either DOI's OAI item identifier and do not provide file inventories.

## DataCite results observed in the project run

| Field | DOI `10.17632/355y629ynj.1` | DOI `10.17632/9twjtv92vk.1` |
|---|---|---|
| Title | Sugarcane Leaf Dataset | Sugarcane Leaf Image Dataset |
| Publisher | Mendeley | Mendeley |
| Publication year | 2023 | 2023 |
| Creator entry shown in the returned JSON | Kailas PATIL | Yogesh Suryawanshi |
| Abstract image count | 6,748 | 7,134 |
| Abstract class count | Nine disease categories, plus dried and healthy leaves (11 total) | 10 disease categories, plus healthy and dried leaves (12 total) |
| Related identifier | `IsVersionOf` DOI `10.17632/355y629ynj` | `IsVersionOf` DOI `10.17632/9twjtv92vk` |
| Landing page | https://data.mendeley.com/datasets/355y629ynj/1 | https://data.mendeley.com/datasets/9twjtv92vk/1 |
| DataCite rights entry | CC BY 4.0 | CC BY 4.0 |

The creator values above describe the creator entry/entries present in the DataCite JSON returned by the user's extraction command. They must not be treated as a complete contributor roster without checking the full JSON array and the Mendeley landing-page contributor metadata. Earlier Mendeley record review listed four contributors (Sandip Thite, Yogesh Suryawanshi, Kailas Patil, and Prawit Chumchu), so this is a metadata consistency question to preserve, not a basis to remove or reassign authorship.

## Interpretation

1. The DataCite abstracts independently reproduce the central count discrepancy: 6,748 images/11 classes for DOI `355y629ynj.1`, versus 7,134 images/12 classes for DOI `9twjtv92vk.1`.
2. The 6,748/11 description is consistent with the current Hugging Face mirror's Dataset Viewer metadata (6,748 rows and 11 labels). This count alignment does **not** prove that the mirror's individual image bytes came from DOI `355y629ynj.1`.
3. Both DataCite records declare CC BY 4.0. This is evidence that the registry metadata records that license for each DOI. It does not independently establish that the depositor owned or controlled every photograph, that the license covers every image and label, or that the Hugging Face mirror preserved the exact licensed release.
4. The two DOI records have different base DOI identifiers in their `IsVersionOf` relations. The metadata does not establish that one is a later version of the other.
5. DataCite creator metadata shown by the extraction is not consistent with treating the four names previously listed on the Mendeley pages as a confirmed, identical creator list for both DOI records. Preserve the full raw JSON and obtain publisher/contributor clarification rather than infer authorship.

## What this audit does not establish

- No Mendeley archive or Hugging Face Parquet shard was downloaded.
- No image bytes, filenames inside archives, per-image hashes, decoded-pixel hashes, or image-level provenance were compared.
- No DOI-specific OAI-PMH record identifier was discovered; no repository-wide OAI harvest was run.
- No creator identity, copyright ownership, authority to sublicense, or third-party rights were independently verified.
- No disease label was independently validated by an agronomist.
- No model training, evaluation, or TFLite export was performed.

## Required next evidence

1. Compare the complete DataCite JSON creator arrays with the contributor lists displayed on both Mendeley landing pages and record any discrepancy verbatim.
2. Obtain a written clarification from Mendeley record contributors/publisher identifying the authoritative release for the 6,748-image Hugging Face mirror, explaining the 6,748/11 versus 7,134/12 difference, and confirming which files and content components are covered by the CC BY 4.0 grant.
3. Discover the DOI-specific OAI-PMH identifier through a narrowly scoped, documented method before requesting a record; do not guess the identifier or perform an unbounded repository harvest.
4. Only after rights clarification, obtain authorized file manifests and perform per-image SHA-256 and decoded-pixel comparison across the exact releases and mirror.
5. Preserve attribution and license notices, review third-party content rights, and obtain qualified label review before preparing a grouped split.

## Current disposition

**Sugarcane remains `PENDING_LEGAL_REVIEW`. Do not download dataset images, extract archives, train a model, or mark the model contract as validated on the basis of this metadata audit.** Metadata access and a CC BY 4.0 registry field are not a substitute for source identity and rights-holder authority.

## Primary records

- [DataCite API: DOI 10.17632/355y629ynj.1](https://api.datacite.org/dois/10.17632/355y629ynj.1)
- [DataCite API: DOI 10.17632/9twjtv92vk.1](https://api.datacite.org/dois/10.17632/9twjtv92vk.1)
- [Mendeley Data: DOI 10.17632/355y629ynj.1](https://data.mendeley.com/datasets/355y629ynj/1)
- [Mendeley Data: DOI 10.17632/9twjtv92vk.1](https://data.mendeley.com/datasets/9twjtv92vk/1)
- [Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/)
