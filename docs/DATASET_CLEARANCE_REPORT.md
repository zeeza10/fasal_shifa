# Dataset Clearance Report

**Audit date:** 2026-12-13  
**Decision:** No existing local dataset is fully cleared for model training or
deployment. Some public records declare licenses that permit commercial reuse,
but a license declaration alone does not establish that the depositor had
rights to every image or that labels and splits are trustworthy.

See the [licensing and clearance master report](./DATASET_LICENSING_AND_CLEARANCE_MASTER_REPORT.md)
for license-term coverage, statuses, and the expanded crop/candidate register.

No dataset images were downloaded, extracted, relabeled, or used for training
during this audit. Remote checks were limited to public metadata, license
records, and dataset descriptions.

## Local inventory

The three supplied archives are in `C:\Users\MICRO\Downloads`:

| Archive | Size | Original URL / owner | License and commercial use | Labels and counts | Quality, duplicates, and split status | Clearance |
| --- | ---: | --- | --- | --- | --- | --- |
| `wfd_dataset.zip` | 5,088,134,466 bytes | URL and owner not provided or found in archive | No license found; commercial use unknown | 2,414 JPEG files; no class labels or label map | QC recorded these as unlabeled; dimensions, hashes, and split/group status were not established | **Blocked:** unlabeled and no provenance |
| `Cotton_Crop_Dataset.zip` | 250,033,098 bytes | URL and owner not provided or found in archive | No license found; commercial use unknown | `Fusarium` 39; `Healthy cotton leaf` 501; `Healthy cotton plant` 498; `Mealybug` 30; `american bollworm` 38; `diseased cotton leaf` 357; `diseased cotton plant` 918; `red anti` 3; `thrips` 14 | Folder labels only; 22 exact-duplicate groups, including 2 cross-class groups; 3 exact-duplicate groups cross the supplied train/validation/test splits; no source-group IDs | **Blocked:** unknown rights, unverified labels, and detected split leakage |
| `Cotton Leaf Image Dataset for Disease Classificati.zip` | 420,747,331 bytes | URL and owner not provided or found in archive | No license found; commercial use unknown | Original folders: `Alternaria Leaf Spot` 173; `Bacterial Blight` 218; `Fusarium Wilt` 337; `Healthy Leaf` 333; `Verticillium Wilt` 312. Augmented folders: 987, 1,027, 957, 1,015, and 977 respectively | Original labels are folder names only; 222 exact-duplicate groups and 25 cross-class groups in the indexed contents; no split/group metadata; augmented images are not original independent samples | **Blocked:** unknown rights, label verification, and leakage; exclude pre-augmented copies from any future split |

The archive sizes match the existing QC manifest. The QC run indexed 39,723
records across the archives and the historical `fasal_dataset` directory:
32,346 decoded, 7,377 excluded as unlabeled or pre-augmented, 6,448 exact
duplicate groups, 32 cross-class duplicate groups, and 3 cross-split exact
duplicate groups. It reported 2,441 perceptual-hash candidate pairs requiring
manual review. These are integrity findings, not proof of ownership or label
correctness.

The repository currently has no extracted `fasal_dataset` image directory;
`assets/data` is empty. The historical prepared-folder counts below come from
`ml/reports/dataset_manifest.json` and
[`DATASET_COMPLETION_REPORT.md`](./DATASET_COMPLETION_REPORT.md), not from
images currently present in the workspace. Its 28,575 records have unassigned
splits and no source-group IDs; 22,024 distinct exact hashes were indexed and
5 cross-class duplicate groups were reported.

## Historical prepared-folder class inventory

These are script-assigned folder labels and exact-unique counts from the
historical QC report. They are **not verified ground-truth counts**. The
source mapping is incomplete in several places; see the linked source records
below.

| Prepared folder label | Files | Exact unique | Source/label concern |
| --- | ---: | ---: | --- |
| `cotton_alternaria_leaf_spot` | 25 | 19 | Script points to Project-AgML cotton disease data that explicitly mixes real and synthetic imagery; original image rights and labels require review. |
| `cotton_bacterial_blight` | 250 | 250 | Counts match the Bangladesh raw card, but the prepared files have no per-image source/license manifest. |
| `cotton_healthy` | 257 | 257 | Same source-mapping limitation. |
| `cotton_leaf_curl_disease` | 431 | 431 | Same source-mapping limitation. |
| `lemon_black_spot` | 190 | 190 | Counts match the citrus card, not a lemon-specific source; folder name overstates crop identity. |
| `lemon_canker` | 241 | 241 | Same citrus-to-lemon label mismatch. |
| `lemon_greening` | 220 | 220 | Same citrus-to-lemon label mismatch. |
| `lemon_healthy` | 290 | 290 | The referenced lemon raw card lists 210 healthy images; the prepared count of 290 is not reconciled to that source. |
| `maize_common_rust` | 100 | 100 | Created by a numeric-label Parquet extractor without a source URL or authoritative label map. |
| `maize_gray_leaf_spot` | 2,395 | 2,379 | Extractor points to the Mendeley-backed maize card, but no per-image provenance is preserved. |
| `maize_healthy` | 1,859 | 1,859 | Source mapping and sample overlap are not established. |
| `maize_northern_leaf_blight` | 100 | 100 | Numeric-label extractor source is unspecified; Mendeley card's class is `Corn Leaf Blight`, not specifically `Northern Leaf Blight`. |
| `sugarcane_healthy` | 430 | 430 | Matches the Project-AgML card count; no source-group metadata. |
| `sugarcane_red_rot` | 197 | 132 | Mendeley source contains 303 images total; the prepared red-rot subset has 65 duplicate copies beyond exact-unique images. |
| `sugarcane_rust` | 314 | 284 | Matches Project-AgML `BrownRust` count; duplicates require review. |
| `sugarcane_smut` | 316 | 316 | Matches Project-AgML count; labels and image rights still require review. |
| `wheat_healthy` | 2,705 | 2,216 | Source mapping is not recorded per image; duplicates are present. |
| `wheat_powdery_mildew` | 442 | 435 | Source annotations are bounding boxes, not an independently reviewed whole-image diagnosis. |
| `wheat_rust` | 17,716 | 11,783 | Script maps several severity labels into one class; source-group and leakage status are unknown. |
| `wheat_septoria_leaf_blotch` | 97 | 97 | Script references an Ethiopia wheat dataset; original source/license and independent label review are not documented in the prepared manifest. |

## Hugging Face references found in project scripts

The following links were identified in extraction scripts. Public dataset-card
metadata was reviewed without fetching image data. A `CC BY 4.0` card or
repository declaration permits commercial reuse under the license terms if
the licensor had authority to grant those rights; it is not an independent
chain-of-title audit.

| Reference and declared owner | Card/source classes and documented counts | Declared license / commercial use | Label and leakage findings | Eligibility |
| --- | --- | --- | --- | --- |
| [Project-AgML cotton Bangladesh 2](https://huggingface.co/datasets/Project-AgML/cotton_leaf_disease_classification_bangladesh_2), uploader `Project-AgML` | Raw 2,137: Bacterial Blight 250; Curl Virus 431; Healthy Leaf 257; Herbicide Growth Damage 280; Leaf Hopper Jassids 225; Leaf Redding 578; Leaf Variegation 116. Augmented config: 7,000, 1,000 per class. | Card declares CC BY 4.0; commercial use allowed with attribution if rights are valid. | Card provides class names/counts; independent expert-label validation and group-safe splits were not found. Project's prepared counts only use 3 of 7 classes. | **Not cleared for this project:** image-level rights/source and group IDs not verified. |
| [Project-AgML cotton disease classification](https://huggingface.co/datasets/Project-AgML/cotton_disease_classification), uploader `Project-AgML` | 132 total; `Alternaria`, `Bacterial Blight`, `Cercospora`, `Grey Mildew`, `Healthy`; per-class counts not given in reviewed metadata. | Card declares CC BY 4.0; commercial use allowed with attribution if rights are valid. | Card describes a mix of real and synthetic images; no source grouping or per-image provenance established. | **Blocked** pending source and synthetic-image audit; do not treat as 132 independent field photographs. |
| [Project-AgML citrus fruit/leaf disease](https://huggingface.co/datasets/Project-AgML/citrus_fruit_leaf_disease_classification), uploader `Project-AgML` | 759 total: black_spot 190; canker 241; greening 220; healthy 80; melanose 13; scab 15. | Card declares CC BY 4.0; commercial use allowed with attribution if rights are valid. | Card calls it citrus fruit/leaf data; source task and image domains need audit. Not lemon-specific. | **Blocked** for lemon training and pending source/rights review. |
| [Project-AgML lemon leaf disease](https://huggingface.co/datasets/Project-AgML/lemon_leaf_disease_classification), uploader `Project-AgML` | Raw 1,354: Anthracnose 100; Bacterial Blight 105; Citrus Canker 178; Curl Virus 115; Deficiency Leaf 193; Dry Leaf 186; Healthy Leaf 210; Sooty Mould 153; Spider Mites 114. Augmented config: 9,000, 1,000 per class. | Card declares CC BY 4.0; commercial use allowed with attribution if rights are valid. | Raw counts are documented; augmented images must not be split as independent samples. No verified source groups or independent expert review found. | **Not cleared.** Also does not explain the prepared folder's 290 healthy images. |
| [Project-AgML sugarcane leaf disease](https://huggingface.co/datasets/Project-AgML/sugarcane_leaf_disease_classification), uploader `Project-AgML` | 6,748 total: Banded Chlorosis 471; Brown Spot 1,722; BrownRust 314; Dried 343; Grassy shoot 346; Healthy 430; Pokkah Boeng 297; Sett Rot 652; Smut 316; Viral Disease 663; Yellow Leaf 1,194 (derived from the published total and other ten class counts; verify against the source files). | Card declares CC BY 4.0; commercial use allowed with attribution if rights are valid. | No independent expert review, image-level source manifest, or group-safe split documented. | **Not cleared** pending source/license-chain and label review. |
| [InriaXagriscienceFM maize Mendeley mirror](https://huggingface.co/datasets/InriaXagriscienceFM/maize_corn_corn_leaf_disease_detection), original [Mendeley DOI](https://data.mendeley.com/datasets/hmkd6nbngr/1) | HF mirror: 12,395, five classes: Common Rust, Corn Leaf Blight, Gray Leaf Spot, Healthy, Insects damage; per-class counts not in the reviewed card. Mendeley abstract says approximately 17,000, so counts differ. | DataCite record lists CC BY 4.0; commercial use is permitted by that license if the depositor had rights. | Mendeley description says images came from field observations and public image repositories and were manually reviewed; per-image sources/rights and agronomist review are not supplied. | **Blocked** pending reconciliation of 12,395 vs approximately 17,000, image-level provenance, and class verification. |
| [InriaXagriscienceFM sugarcane Mendeley mirror](https://huggingface.co/datasets/InriaXagriscienceFM/sugarcane_disease_mendeley_classification), original [Mendeley DOI](https://data.mendeley.com/datasets/69s3nh72rr/1) | 303 total: Normal leaf, Red rot, White leaf; per-class counts not in the card. Prepared Red rot subset: 197 files, 132 exact-unique. | DataCite record lists CC BY 4.0; commercial use is permitted by that license if the depositor had rights. | Original record says field images from Maharashtra and manual clarity review; disease-label expertise and group identifiers are not documented. | **License declared; not training-ready** because per-class counts, labels, group split, and duplicate handling need review. |
| [InriaXagriscienceFM Wheat Yellow Rust 19](https://huggingface.co/datasets/InriaXagriscienceFM/bread_wheat_yellow_rust_19_wheat_classification) | 20,421 total; current HF API metadata lists labels `0`, `MR`, `MRMS`, `MS`, `R`, `S`; per-label counts not in the reviewed metadata. | HF metadata declares CC0-1.0; original source license/owner not independently verified. | Extractor maps `0` to healthy and all other labels to `wheat_rust`; the meaning and correctness of this mapping needs confirmation from the primary source. No source-group IDs in prepared data. | **Blocked** pending primary-source rights and label mapping. |
| [InriaXagriscienceFM Ethiopia wheat disease](https://huggingface.co/datasets/InriaXagriscienceFM/bread_wheat_wheat_leaf_ethiopia_stripe_rust_classification) | 407 total; `Healthy`, `septoria`, `stripe_rust`; per-class counts not in the reviewed card. Prepared Septoria subset: 97. | HF metadata and extraction script declare CC BY 4.0; primary-source rights not independently confirmed. | Original dataset/source authors, label review, exact split, and group IDs are not established by the prepared manifest. | **Blocked** pending primary-source review. |
| [Wheat Powdery Mildew Image Dataset](https://zenodo.org/records/13137587), [Zenodo API record](https://zenodo.org/api/records/13137587) | 445 images, one powdery-mildew bounding-box category, 2,033 boxes; per-split counts were not in the reviewed record. | Zenodo record explicitly lists CC BY 4.0; commercial use allowed with attribution if authors control the rights. Creators are Eray Önler and Nagehan Desen Köycü, Tekirdağ Namık Kemal University. | Record describes mobile-phone wheat-leaf images and train/validation/test folders, but no plant/farm group identifiers or cross-split duplicate audit. The existing extractor converts detections into whole-image labels. | **License record verified; not classifier-ready** until image labels, source-group splits, and duplicates are reviewed. |

## License and clearance decisions

- **Fully training-cleared datasets:** none. No dataset currently meets the
  combined rights, provenance, label, duplicate, group-split, and field-
  evaluation requirements.
- **Explicit source-record licenses found:** CC BY 4.0 for the two Mendeley
  records and the Zenodo wheat powdery-mildew record above. This establishes
  what those records declare, not an independent legal opinion or a review of
  all third-party image rights.
- **Declared but not source-cleared:** the listed Project-AgML/Hugging Face
  cards, the PlantVillage HF card, and the Ethiopia/Yellow-Rust HF cards.
- **Unknown and blocked:** all three supplied ZIP archives and the historical
  `fasal_dataset` folder contents.
- **Commercial-use interpretation:** CC BY 4.0 and CC BY 2.0 permit commercial
  use with attribution when validly applied. CC BY-SA 3.0 also permits
  commercial use but adds ShareAlike obligations; seek legal review before
  using PlantVillage-trained artifacts in a proprietary product. A license
  grant does not clear privacy, publicity, or other third-party rights.

## Sources

- [Project dataset inventory](./DATASET_COMPLETION_REPORT.md)
- [Original archive provenance register](./DATASET_PROVENANCE_REGISTER.md)
- [Creative Commons Attribution 4.0 deed](https://creativecommons.org/licenses/by/4.0/)
- [Creative Commons Attribution-ShareAlike 3.0 deed](https://creativecommons.org/licenses/by-sa/3.0/)
- [DataCite maize DOI metadata](https://api.datacite.org/dois/10.17632/hmkd6nbngr.1)
- [DataCite sugarcane DOI metadata](https://api.datacite.org/dois/10.17632/69s3nh72rr.1)
