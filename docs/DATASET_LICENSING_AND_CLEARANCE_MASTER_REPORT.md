# Dataset Licensing and Clearance Master Report

**Audit date:** 2026-12-16  
**Project crops audited:** Cotton, wheat, sugarcane, maize, rice, lemon/citrus  
**Decision:** **No dataset is approved for training.** No archive or image dataset
was downloaded during this audit. Public metadata and license/source documents
were reviewed only. This is an evidence audit, not legal advice.

## Clearance outcomes

| Status | Meaning in this report |
|---|---|
| `APPROVED_FOR_TRAINING` | Intended training use and required rights are documented; technical gates are also passed. |
| `APPROVED_WITH_CONDITIONS` | Legal permission is established, with explicit non-legal conditions remaining before use. |
| `PENDING_LEGAL_REVIEW` | A license is claimed or recorded, but rights-holder authority, content coverage, or another legal question is unresolved. |
| `BLOCKED_NO_LICENSE` | No applicable license or permission was found. |
| `BLOCKED_UNVERIFIED_PROVENANCE` | Source, ownership, or authoritative origin cannot be established. |
| `REJECTED` | Evidence shows the source is unsuitable or prohibited for the proposed use. |

No source meets either approval status. A public URL, accessible Hugging Face
repository, dataset-card license field, or source-record license is not by
itself proof that the submitter controlled the rights to every included image.

## Sugarcane source reconciliation and independent duplicate-audit evidence

The public records are inconsistent and should not be treated as interchangeable:

- Mendeley DOI `10.17632/9twjtv92vk.1` describes 7,134 images and 12 classes.
- Mendeley DOI `10.17632/355y629ynj.1` describes 6,748 images and lists 11 class archives; its class list aligns with the Hugging Face 6,748/11 presentation.
- The 2024 Data in Brief article (DOI `10.1016/j.dib.2024.110268`) reports 6,748 images in nine disease categories plus healthy and dried leaves.
- The Hugging Face card reports 6,748/11 but cites DOI `9twjtv92vk.1`, the record reporting 7,134/12.

A 2026 Letter to the Editor (Data in Brief 67, 113069; DOI `10.1016/j.dib.2026.113069`) reports an independent audit of the 6,748-image release: 1,051 exact-duplicate groups involving 2,104 images; 202 identical-pHash repeat groups involving 458 images; and 582 near-duplicate groups involving 1,929 images at cosine similarity >=0.990. The letter reports 4,348 images after exact- and near-duplicate representative selection, and mean macro-F1 values of 0.9774 for ordinary random splitting versus 0.9645 for duplicate-aware group splitting. These are published third-party findings, not results reproduced by this project. Near-duplicate thresholds are method-dependent; candidate pairs and cross-class cases require manual review. Do not subtract these totals from our local 6,748 count as though independently verified.

**Required next evidence:** obtain both Mendeley archives/manifests and the HF parquet/file list; compute per-file SHA-256 and decoded-pixel hashes; compare filenames, class mappings, and hashes across releases; inspect the 2026 letter's supplementary notebook/output if available; and request clarification from the dataset contributors on which DOI is authoritative and which files the CC BY grant covers. Keep the source `PENDING_LEGAL_REVIEW` until reconciled.


### Project-run Hugging Face metadata audit (2026-12-16)

The project ran `ml/audit_sugarcane_sources.py` against the public Hugging Face Hub tree API and Dataset Viewer metadata endpoints. The run retrieved four repository files: `.gitattributes`, `README.md`, and two Parquet shards (`data/train-00000-of-00002.parquet`, 455,725,903 bytes; `data/train-00001-of-00002.parquet`, 334,499,707 bytes). The two Parquet shard LFS object identifiers are recorded in the generated local `huggingface.json` manifest; they are whole-shard hashes, not per-image checksums.

The Dataset Viewer independently reports one configuration (`default`), one split (`train`), 6,748 rows, two columns (`image`, `label`), 790,225,610 bytes of Parquet/original files, and 790,204,927 bytes of in-memory data. Aggregate statistics report zero null image values, zero null/unlabelled labels, and 11 unique labels. Label frequencies are: Banded Chlorosis 471; Brown Spot 1,722; BrownRust 314; Dried 343; Grassy shoot 346; Healthy 430; Pokkah Boeng 297; Sett Rot 652; Smut 316; Viral Disease 663; Yellow Leaf 1,194. The image-width statistic is 768 for min, max, mean, and median (standard deviation 0); this is width only, not a verified height or full resolution. The Dataset Viewer documentation defines image statistics as image-width distribution.

This confirms the current Hugging Face mirror's published row and label counts, but not image correctness, uniqueness, source identity, label validity, or rights-holder authority. The mirror exposes only a `train` split; the project must create a duplicate-aware grouped train/validation/test manifest only after rights clearance and image-level QC. The two Mendeley API inventory calls still returned HTTP 401 Unauthorized, so no Mendeley-to-Hugging-Face file comparison was performed. Mendeley's documented OAI-PMH endpoint is an unauthenticated route for public-record metadata harvesting; it may help reconcile record metadata, but does not guarantee per-file manifests or checksums. Keep Sugarcane at **`PENDING_LEGAL_REVIEW`**; no image bytes were downloaded and no training was run.

### Project-run DataCite metadata audit (2026-12-16)

The project ran the updated `ml/probe_mendeley_oai.py` with Python 3.11. Public DataCite API metadata was retrieved for both DOI records. The returned metadata reports:

| Field | DOI `10.17632/355y629ynj.1` | DOI `10.17632/9twjtv92vk.1` |
|---|---|---|
| Title | Sugarcane Leaf Dataset | Sugarcane Leaf Image Dataset |
| Publisher / year | Mendeley / 2023 | Mendeley / 2023 |
| Creator entry shown in the user's extraction | Kailas PATIL | Yogesh Suryawanshi |
| Abstract count | 6,748 images / 11 classes | 7,134 images / 12 classes |
| `IsVersionOf` identifier | `10.17632/355y629ynj` | `10.17632/9twjtv92vk` |
| DataCite rights entry | CC BY 4.0 | CC BY 4.0 |

The project then inspected the complete saved DataCite JSON structure. For DOI `10.17632/355y629ynj.1`, the `creators` array contains one entry, `Kailas PATIL`; `raw_attributes.contributors` contains four entries: Kailas PATIL, prawit chumchu, Yogesh Suryawanshi, and Sandip Thite (each typed `Other`). For DOI `10.17632/9twjtv92vk.1`, the `creators` array contains one entry, `Yogesh Suryawanshi`; `raw_attributes.contributors` contains the same four names, each typed `Other`. Thus the saved DataCite JSON distinguishes one registered Creator from four Contributor entries for each record. This metadata distinction does not establish who owns the photographs, who collected each image, who has authority to license them, or whether every contributor has equal rights. Preserve the roles exactly as recorded; do not infer or reassign authorship.

The DataCite abstracts confirm the previously observed 6,748/11 versus 7,134/12 discrepancy. The 6,748/11 count aligns with the Hugging Face Dataset Viewer row/label totals, but count alignment does not prove that the mirror's image bytes originated from DOI `355y629ynj.1`. The two records have different base DOI identifiers in their `IsVersionOf` relations; the metadata does not establish that one is a later version of the other.

Both DataCite records declare CC BY 4.0. This confirms the license field recorded in the registry metadata, not that the depositor controlled the rights to every image or that the grant covers every image, label, and mirror file. No archives, Parquet shards, or image bytes were downloaded; no per-image hashes or image-level source mapping were compared. The OAI-PMH Identify and ListMetadataFormats probes returned HTTP 200 and valid XML, advertising `oai_dc`, `datacite`, and `oai_datacite`; they did not identify DOI-specific OAI identifiers or provide file inventories.

**Required next evidence:** compare the recorded DataCite Creator/Contributor roles with both current Mendeley landing-page contributor lists; obtain written contributor/publisher clarification identifying the authoritative 6,748-image release, explaining the 6,748/11 versus 7,134/12 discrepancy, confirming which exact images/files and associated labels are covered by CC BY 4.0, and identifying the rights holder or authorized licensor for the photographs. Only after rights clarification, obtain authorized file manifests and compare per-image SHA-256 and decoded-pixel hashes.

Keep Sugarcane at **`PENDING_LEGAL_REVIEW`**. No dataset image acquisition, extraction, training, evaluation, or TFLite export was performed as part of this metadata audit.

## License interpretation used

These are the standard license permissions, conditional on the license being
validly applied to the specific material. They do not establish that a given
dataset's images, labels, annotations, or metadata are all covered.

| License / declaration | Academic and research use | Commercial use | Modification and redistribution | Attribution / ShareAlike / other terms |
|---|---|---|---|---|
| [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | Permitted | Permitted | Share and adapt for any purpose, including commercial, under the terms | Credit creator/parties, link the license, indicate changes, and do not imply endorsement or add restrictions. No ShareAlike term. Other privacy, publicity, moral, or third-party rights may still apply. |
| [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) | Permitted | Permitted | Share and adapt, including commercially, under the terms | Attribution and license link; indicate changes when required by the license. No ShareAlike term. |
| [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) | Permitted | Permitted | Share and adapt, including commercially | Attribution and license link; adapted material must use the same or a compatible license. No additional restrictions. Legal review is required before deciding whether a trained model or app artifact is an adaptation. |
| [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | Permitted | Permitted | Copy, modify, and redistribute, including commercially | No copyright attribution condition under CC0, though scholarly citation remains appropriate. CC0 does not waive privacy, publicity, trademark, or other third-party rights and provides no warranty. |
| No license / unclear or mixed rights | Not established | Not established | Not established | Do not copy, train, redistribute, or publish results until the rights holder grants documented permission. |
| Per-image or per-observation licenses | Depends on the specific item | Depends on the specific item | Depends on the specific item | Record and review the exact license, rights holder, attribution, and restrictions for each asset. Exclude incompatible or unlicensed items. |

## Dataset-by-dataset register

`Card declaration` means the repository metadata declares a license; it is not
an independent chain-of-title finding. `Source record` means the identified
publisher/registry record publishes that license declaration. Neither resolves
whether third-party content inside a package was lawfully relicensed.

| Crop / source | Owner, publisher, and source URL | Published labels / counts and label evidence | License, intended-use permissions, and coverage | Decision and specific blocker |
|---|---|---|---|---|
| Wheat: `wfd_dataset.zip` | Local file in `C:\Users\MICRO\Downloads`; original URL and owner not provided or found in archive. | 2,414 JPEG files; no class labels or label map found. | No license; academic, research, commercial, modification, redistribution, attribution, and ShareAlike terms are all unknown. No evidence that images, labels, or metadata are licensed. | **`BLOCKED_NO_LICENSE`** — no source, no labels, and no permission. |
| Cotton: `Cotton_Crop_Dataset.zip` | Local file in `C:\Users\MICRO\Downloads`; original URL and owner not provided or found in archive. | Folder labels: Fusarium 39; Healthy cotton leaf 501; Healthy cotton plant 498; Mealybug 30; american bollworm 38; diseased cotton leaf 357; diseased cotton plant 918; red anti 3; thrips 14. Folder labels are not expert-verified. | No license or source statement found. All reuse permissions and rights coverage are unknown. | **`BLOCKED_NO_LICENSE`** — unknown ownership/license, unverified labels, and prior cross-split duplicates. |
| Cotton: `Cotton Leaf Image Dataset for Disease Classificati.zip` | Local file in `C:\Users\MICRO\Downloads`; original URL and owner not provided or found in archive. | Original folders: Alternaria Leaf Spot 173; Bacterial Blight 218; Fusarium Wilt 337; Healthy Leaf 333; Verticillium Wilt 312. Additional augmented folders total 4,963 files; augmentation is not independent source data. | No license or source statement found. Academic/commercial use and the rights to original and augmented images are unknown. | **`BLOCKED_NO_LICENSE`** — no provenance/license; folder labels are not independently validated; exclude augmented copies from any future split. |
| Historical prepared `fasal_dataset` | Historical QC manifest only; no image directory is currently in the repository or the known prior session `files` directory. Per-image source mapping is incomplete. | 28,575 historical records across 20 prepared labels; exact counts are in [the class distribution report](./DATASET_CLASS_DISTRIBUTION_REPORT.md). These are assigned folder labels, not verified ground truth. | No complete per-image license/source manifest. Content-level permissions cannot be determined. | **`BLOCKED_UNVERIFIED_PROVENANCE`** — missing files, source mapping, rights, reviewed labels, and split/group assignments. |
| Cotton: [Project-AgML Bangladesh 2](https://huggingface.co/datasets/Project-AgML/cotton_leaf_disease_classification_bangladesh_2) | Hugging Face uploader `Project-AgML`; underlying photographers/source contributors and original source URLs were not established in the reviewed card/API metadata. | Raw config: 2,137 across Bacterial Blight 250, Curl Virus 431, Healthy Leaf 257, Herbicide Growth Damage 280, Leaf Hopper Jassids 225, Leaf Redding 578, Leaf Variegation 116. Augmented config: 7,000; not 7,000 independent images. Card provides class names/counts, not independent expert validation. | Hugging Face card metadata declares `CC BY 4.0`; under that license academic and commercial reuse, modification, and redistribution are permitted with attribution if the licensor had authority. The card does not establish that each image, label, and metadata element is covered by an authorized grant. No ShareAlike term in CC BY 4.0. | **`PENDING_LEGAL_REVIEW`** — obtain source/rights-holder evidence and a per-image or source-level rights statement; audit labels and groups. |
| Cotton: [Project-AgML cotton disease classification](https://huggingface.co/datasets/Project-AgML/cotton_disease_classification) | Hugging Face uploader `Project-AgML`; original source/photographer chain not identified. | 132 total; Alternaria, Bacterial Blight, Cercospora, Grey Mildew, Healthy; per-class counts unavailable in reviewed metadata. Card says real and synthetic imagery are mixed. | Card metadata declares `CC BY 4.0`; its normal permissions apply only if validly granted. Image-level rights, synthetic-image provenance, labels, and metadata coverage are unverified. | **`PENDING_LEGAL_REVIEW`** — obtain original-source rights and distinguish synthetic derivatives from independent photographs; verify class labels. |
| Sugarcane: [Project-AgML sugarcane leaf disease](https://huggingface.co/datasets/Project-AgML/sugarcane_leaf_disease_classification) | Two Mendeley records by the same contributors must be distinguished: [DOI 10.17632/9twjtv92vk.1](https://data.mendeley.com/datasets/9twjtv92vk/1) reports 7,134 images and 12 classes; [DOI 10.17632/355y629ynj.1](https://data.mendeley.com/datasets/355y629ynj/1) reports 6,748 images and 11 class archives, matching the Hugging Face count/class-list. The 2024 Data in Brief article (DOI 10.1016/j.dib.2024.110268) also reports 6,748 images. The Hugging Face card cites the 7,134/12 record while reporting 6,748/11. Contributors listed on the records: Sandip Thite, Yogesh Suryawanshi, Kailas Patil, and Prawit Chumchu. | 6,748 across Banded Chlorosis 471, Brown Spot 1,722, BrownRust 314, Dried 343, Grassy shoot 346, Healthy 430, Pokkah Boeng 297, Sett Rot 652, Smut 316, Viral Disease 663, Yellow Leaf 1,194. The separate Mendeley 9twj record lists 7,134/12; Mendeley 355y and the 2024 article report 6,748/11. The HF card citation/count mismatch remains unresolved until file-level hashes and class mapping are compared. | Mendeley records declare `CC BY 4.0`; the 2024 article is open access under CC BY. This is source-level evidence, but the exact relationship between the records, mirror files, and image rights still requires confirmation. CC BY permits commercial reuse and adaptation when validly applied, subject to attribution and other applicable rights. | **`PENDING_LEGAL_REVIEW`** — reconcile the two DOI records, confirm which exact files are covered by the CC BY grant, inspect class mapping/source groups, and complete label review before training. |
| Citrus: [Project-AgML citrus fruit/leaf disease](https://huggingface.co/datasets/Project-AgML/citrus_fruit_leaf_disease_classification) | Hugging Face uploader `Project-AgML`; underlying image sources not established. | 759: black_spot 190, canker 241, greening 220, healthy 80, melanose 13, scab 15. Card metadata includes `plant_part` values fruit and leaf; this is not lemon-only leaf data. | Card metadata declares `CC BY 4.0`; rights to each original image and the exact scope over image/label/metadata content remain unverified. | **`PENDING_LEGAL_REVIEW`** — resolve image-level rights and task/crop suitability; do not relabel as lemon. |
| Lemon/citrus: [Project-AgML lemon leaf disease](https://huggingface.co/datasets/Project-AgML/lemon_leaf_disease_classification) | Hugging Face uploader `Project-AgML`; original image-source chain not established. | Raw config: 1,354 across nine labels; Healthy Leaf 210. Augmented config: 9,000 and not independent observations. Historical prepared folder contains 290 healthy files, which is not reconciled to the raw card count. | Card metadata declares `CC BY 4.0`; no independent image-rights chain or confirmation that all content components are covered. | **`PENDING_LEGAL_REVIEW`** — resolve source rights, count mismatch, label review, and capture groups. |
| Maize: [Mendeley Data DOI 10.17632/hmkd6nbngr.1](https://data.mendeley.com/datasets/hmkd6nbngr/1) and [HF mirror](https://huggingface.co/datasets/InriaXagriscienceFM/maize_corn_corn_leaf_disease_detection) | Mendeley Data record lists Md Shajedur Rahman / Daffodil International University; HF mirror uploader is `InriaXagriscienceFM`. The record says images came from field observations and public repositories. | Mendeley record says approximately 17,000 across Common Rust, Corn Leaf Blight, Gray Leaf Spot, Healthy, Insect Damage and manually reviewed labels. HF metadata has 12,395 records; per-class counts and image-source mapping are not published in the reviewed metadata. | DataCite source record declares `CC BY 4.0`; HF metadata also declares `CC BY 4.0`. CC BY permits academic/commercial adaptation and redistribution with attribution if valid. Mixed public-repository images have no item-level rights manifest; coverage of labels/annotations/metadata is not separately itemized. | **`PENDING_LEGAL_REVIEW`** — reconcile 17,000 vs 12,395; identify underlying image sources and rights; validate the original class mapping (including Corn Leaf Blight vs prepared Northern Leaf Blight). |
| Sugarcane: [Mendeley Data DOI 10.17632/69s3nh72rr.1](https://data.mendeley.com/datasets/69s3nh72rr/1) and [HF mirror](https://huggingface.co/datasets/InriaXagriscienceFM/sugarcane_disease_mendeley_classification) | Mendeley authors Dattaraj Jadhav and Kedar Kolase; institutional contributor Vishwakarma Institute of Information Technology; HF mirror uploader `InriaXagriscienceFM`. Record says field images from Maharashtra. | 303 total; Normal leaf, Red rot, White leaf. Per-class counts not published in reviewed metadata. Source record says manual clarity review, not independent expert diagnosis. Historical Red rot subset: 197 files, 132 exact-unique. | DataCite source record and HF metadata declare `CC BY 4.0`. Commercial and research use/modification/redistribution are permitted under CC BY if the authors controlled all included rights; image/label/metadata coverage has not been independently checked. | **`PENDING_LEGAL_REVIEW`** — confirm image rights and diagnostic review; obtain per-class counts and source groups; resolve duplicates. |
| Wheat: [Wheat Yellow Rust 19 HF dataset](https://huggingface.co/datasets/InriaXagriscienceFM/bread_wheat_yellow_rust_19_wheat_classification) | HF uploader `InriaXagriscienceFM`; original dataset creator/source publisher not established in reviewed metadata. | 20,421; exact card labels are `0`, `MR`, `MRMS`, `MS`, `R`, `S`; per-label counts not given. Existing extractor maps `0` to healthy and all others to rust; the meaning and correctness of this mapping require the original source. | HF card metadata declares `CC0-1.0`, which generally permits commercial copying, adaptation, and redistribution without copyright attribution if validly applied. The card does not establish original rights-holder authority or address third-party/privacy rights. | **`PENDING_LEGAL_REVIEW`** — identify original source/rights holder and validate all six labels and the extractor mapping before any use. |
| Wheat: [Wheat powdery mildew HF dataset](https://huggingface.co/datasets/InriaXagriscienceFM/bread_wheat_wheat_powdery_mildew_detection), with [Zenodo source record 10.5281/zenodo.13137587](https://zenodo.org/records/13137587) | Zenodo creators Eray Önler and Nagehan Desen Köycü, Tekirdağ Namık Kemal University; HF mirror uploader `InriaXagriscienceFM`. The relationship between every HF file and the Zenodo release must still be verified. | Zenodo describes 445 mobile-phone images and YOLO disease bounding boxes, 2,033 boxes; train/validation/test folders are described, but no group-level split evidence. HF metadata lists 445 examples with boxes and one `class_0` category. | Zenodo record explicitly declares `CC BY 4.0`; HF metadata declares `CC BY 4.0`. This permits academic/commercial copying, modification, and redistribution with attribution if the creators had rights. Record does not establish independent rights to every image; label files/metadata coverage and source-to-mirror identity need verification. | **`PENDING_LEGAL_REVIEW`** — verify mirror identity and image rights; detection annotations are not automatically whole-image disease-classification labels; audit groups/splits. |
| Wheat: [Ethiopia wheat disease HF dataset](https://huggingface.co/datasets/InriaXagriscienceFM/bread_wheat_wheat_leaf_ethiopia_stripe_rust_classification) | HF uploader `InriaXagriscienceFM`; primary source authors and source URLs not established in reviewed metadata. | 407: Healthy, septoria, stripe_rust; per-class counts not in reviewed metadata. Historical prepared Septoria subset has 97 files. | HF metadata declares `CC BY 4.0`; original source/rights chain and coverage of images, labels, and metadata are not independently verified. | **`PENDING_LEGAL_REVIEW`** — find original publisher and rights evidence; review labels and group assignments. |
| Generic positive/negative candidate: [Open Images V7](https://storage.googleapis.com/openimages/web/factsfigures_v7.html) | Google LLC licenses annotations; photographs originate from Flickr contributors. | Large multi-label image corpus with human-verified positive and negative image-level labels. Missing/unmentioned labels are unknown, not negatives. This is not a crop-disease diagnosis dataset. | Official documentation says annotations are `CC BY 4.0`; images are listed as `CC BY 2.0`, but Google explicitly says it makes no representation or warranty for each image and requires per-image license verification. Both licenses permit commercial use/adaptation/redistribution with attribution if valid. | **`PENDING_LEGAL_REVIEW`** — no images downloaded; require per-image license/source/attribution, label selection, and group/duplicate audit. |
| Generic positive plant candidate: [PlantVillage repository](https://github.com/spMohanty/PlantVillage-Dataset) / [HF dataset card](https://huggingface.co/datasets/mohanty/PlantVillage) | Dataset paper authors Sharada P. Mohanty, David P. Hughes, and Marcel Salathé; repository/card publisher is associated with the authors' PlantVillage project. | Repository reports 54,306 controlled-condition leaf images, 14 species, 26 diseases. HF card split counts are 43,596 train + 10,709 test = 54,305, one fewer than the stated total; current HF viewer also exposes a different converted-row count. Includes maize and citrus but is not a non-plant negative set. | Tracked HF `README_HF.md` declares `CC BY-SA 3.0`; root repository listing has no separate `LICENSE` file. That license permits academic/commercial use and adaptation/redistribution with attribution and ShareAlike for adapted material. The upstream paper/repository does not establish item-level rights to all original photographs; model/app ShareAlike implications need legal review. | **`PENDING_LEGAL_REVIEW`** — resolve content rights and count/revision discrepancies; not representative of Pakistan field conditions and not a plant/non-plant dataset. |
| Generic field-style candidate: [PlantDoc](https://github.com/pratikkayal/PlantDoc-Dataset) | Authors: Davinder Singh, Naman Jain, Pranjali Jain, Pratik Kayal, Sudhakar Kumawat, and Nipun Batra. | Repository says 2,598 items, 13 species, up to 17 disease classes, around 300 annotation hours; images are described as internet-scraped. Per-class counts and independent agronomist review were not established here. | Repository `LICENSE.txt` is `CC BY 4.0`; it allows academic/commercial use, modification, and redistribution with attribution if authors had authority. No ShareAlike term. The license file does not establish rights for each scraped third-party image, labels, or metadata. | **`PENDING_LEGAL_REVIEW`** — obtain image-level source and license evidence; verify label reliability and group leakage. |
| Generic observation candidate: [iNaturalist](https://www.inaturalist.org/) | User-submitted observations; each photograph has its own contributor/rightsholder. | Not a fixed dataset; observation taxonomy is not an expert crop-disease label. | No dataset-wide license verified. Item-level license and any restrictions would have to be checked per observation. The official terms page was not accessible to this audit client; no license conclusion is inferred from that failure. | **`PENDING_LEGAL_REVIEW`** — no images selected or downloaded; require per-image license/attribution and label/source review. |
| Rice | No rice dataset, rice extractor, or rice source URL was found in the repository, archive inventory, or provenance register. The existing computer-vision audit says rice is not supported by the app. | No classes, counts, or source labels to assess. | No license or owner evidence available. | **`BLOCKED_UNVERIFIED_PROVENANCE`** — no candidate identified; product scope and a documented source/license must be established before considering rice. |

## Local quality and leakage evidence (not clearance)

The existing archive QC report indexed 39,723 records across the three ZIP
archives and a historical `fasal_dataset` directory: 32,346 decoded, 7,377
excluded as unlabeled or pre-augmented, 6,448 exact-duplicate groups, 32
cross-class exact-duplicate groups, 3 cross-split exact-duplicate groups, and
2,441 perceptual-hash candidate pairs needing manual review. Its manifest
records `license status: not_verified`. These results do not prove source,
ownership, correct disease labels, or fitness for training. See
[dataset QC](./DATASET_QC_REPORT.md) and [leakage audit](./DATA_LEAKAGE_AUDIT.md).

## Decision and required evidence to reopen clearance

1. **Do not acquire, extract, or train on any source listed above.** No dataset
   currently has a complete, verified rights and source chain for the proposed
   academic work and any future commercial deployment.
2. For the three local archives, provide the original download URLs, publisher/
   rights-holder identity, exact license or written permission covering images
   and labels, and authoritative label definitions.
3. For Hugging Face mirrors, provide the original publisher/source and a
   rights statement that covers each included image and associated labels/
   annotations/metadata. Reconcile card versions and counts; do not treat the
   card uploader as the original image owner without evidence.
4. For Mendeley/Zenodo sources, preserve the current source-record license and
   attribution, then obtain confirmation that the depositor controls the
   included images and that no third-party terms override the dataset license.
5. For PlantVillage, PlantDoc, Open Images, and iNaturalist, complete the
   item-level rights/attribution and ShareAlike/restriction analysis before
   acquisition. Seek legal advice for PlantVillage's CC BY-SA implications.
6. For rice, first establish whether rice is part of the application scope,
   then identify a primary-source dataset and its license; none is currently
   present in this project inventory.
7. After legal clearance only, confirm labels with a qualified crop reviewer,
   record source/farm/plant/session groups, resolve duplicate candidates, and
   create an approved split manifest. Only then can technical training
   approval be considered.

## Primary evidence

- [CC BY 4.0 deed and legal code](https://creativecommons.org/licenses/by/4.0/)
- [CC BY 2.0 deed and legal code](https://creativecommons.org/licenses/by/2.0/)
- [CC BY-SA 3.0 deed and legal code](https://creativecommons.org/licenses/by-sa/3.0/)
- [CC0 1.0 deed and legal code](https://creativecommons.org/publicdomain/zero/1.0/)
- [DataCite maize DOI record](https://api.datacite.org/dois/10.17632/hmkd6nbngr.1)
- [DataCite sugarcane DOI record](https://api.datacite.org/dois/10.17632/69s3nh72rr.1)
- [Zenodo wheat powdery mildew record and files metadata](https://zenodo.org/api/records/13137587)
- [PlantVillage tracked HF README and license declaration](https://raw.githubusercontent.com/spMohanty/PlantVillage-Dataset/master/README_HF.md)
- [PlantVillage paper](https://doi.org/10.3389/fpls.2016.01419)
- [PlantDoc publisher README](https://raw.githubusercontent.com/pratikkayal/PlantDoc-Dataset/master/README.md) and [CC BY 4.0 license file](https://raw.githubusercontent.com/pratikkayal/PlantDoc-Dataset/master/LICENSE.txt)
- [Open Images V7 licensing and facts](https://storage.googleapis.com/openimages/web/factsfigures_v7.html)
- Per-repository Hugging Face cards are linked in the register above; their
  `license` metadata was read through the Hub API on the audit date without
  fetching dataset image files.
- The project-local archive inventory and prior QC are in
  [DATASET_PROVENANCE_REGISTER.md](./DATASET_PROVENANCE_REGISTER.md) and
  [DATASET_COMPLETION_REPORT.md](./DATASET_COMPLETION_REPORT.md).
