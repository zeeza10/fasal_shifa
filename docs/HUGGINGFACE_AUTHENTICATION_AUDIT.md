# Hugging Face Authentication Audit

**Audit date:** 2026-12-13  
**Scope:** The ten networked dataset extractors and the credentials/network behavior
they use. This audit used repository metadata and dataset-builder metadata only;
it did not fetch image bytes, extract archives, alter labels/splits, or train.

## Summary

- All ten referenced Hub dataset repositories were anonymously accessible and
  reported `private=False` and `gated=False` through the Hub API at audit time.
- Authenticated `HfApi(token=True)` metadata requests also succeeded for all ten.
  The token value and account identity were not logged.
- Python 3.11.9 had `HF_TOKEN` set in its environment. With the IPv4 utility
  installed, `HfApi(token=True).whoami()` succeeded. The environment variable's
  value was never displayed or written to this report.
- The installed `hf auth whoami` command also succeeded with the current
  environment. Independently of `HF_TOKEN`, no cached CLI token was available:
  after removing that variable, `huggingface_hub.get_token()` returned no token,
  Python `HfApi(token=True).whoami()` raised `LocalTokenNotFoundError`, and the
  CLI reported no token. Thus the working credential path is environment-based,
  not a separately cached CLI login.
- `datasets` 5.2.0 and `huggingface_hub` 2.7.0 were installed. `load_dataset`
  accepts the supported `token` parameter. For each of its five extractors,
  metadata-only `load_dataset_builder(..., token=False)` and
  `load_dataset_builder(..., token=True)` both succeeded. Actual `load_dataset`
  calls were not run because they can fetch image data.
- The five direct `datasets-server` requests succeeded without an
  `Authorization` header. Each dry run received a one-row JSON response; no
  referenced image URL was opened and no image bytes were downloaded.
- Authentication success establishes access only. **No dataset is approved for
  training by this audit.** Provenance, licensing, label quality, duplicate
  handling, and group-safe split concerns remain.

## Extractor results

| Extractor | Dataset repository | Visibility | Authentication required | Authentication test result | IPv4 integration | Remaining blockers |
|---|---|---|---|---|---|---|
| [`extract_cotton_dataset.py`](../ml/extract_cotton_dataset.py) | [Project-AgML/cotton_leaf_disease_classification_bangladesh_2](https://huggingface.co/datasets/Project-AgML/cotton_leaf_disease_classification_bangladesh_2) | Public; not gated | No, for current public access | Anonymous and authenticated Hub metadata passed; dataset builder passed with `token=False` and `token=True` | Pass; `tools.hf_ipv4.install()` precedes `datasets` import | Source/rightsholder chain, expert label review, group-safe splits, and broader class coverage remain unresolved. |
| [`extract_sugarcane_dataset.py`](../ml/extract_sugarcane_dataset.py) | [Project-AgML/sugarcane_leaf_disease_classification](https://huggingface.co/datasets/Project-AgML/sugarcane_leaf_disease_classification) | Public; not gated | No, for current public access | Anonymous and authenticated Hub metadata passed; dataset builder passed with `token=False` and `token=True` | Pass; installed before `datasets` import | Rights/provenance chain, expert label review, duplicate/group audit, and limited extracted class coverage remain blockers. |
| [`extract_citrus_dataset.py`](../ml/extract_citrus_dataset.py) | [Project-AgML/citrus_fruit_leaf_disease_classification](https://huggingface.co/datasets/Project-AgML/citrus_fruit_leaf_disease_classification) | Public; not gated | No, for current public access | Anonymous and authenticated Hub metadata passed; dataset builder passed with `token=False` and `token=True` | Pass; installed before `datasets` import | Mixed citrus fruit/leaf scope is not lemon-specific; source rights, label validation, and group splits remain unresolved. |
| [`extract_wheat_rust_dataset.py`](../ml/extract_wheat_rust_dataset.py) | [InriaXagriscienceFM/bread_wheat_yellow_rust_19_wheat_classification](https://huggingface.co/datasets/InriaXagriscienceFM/bread_wheat_yellow_rust_19_wheat_classification) | Public; not gated | No, for current public access | Anonymous and authenticated Hub metadata passed; dataset builder passed with `token=False` and `token=True` | Pass; installed before `datasets` import | Primary-source rights, severity-label mapping, label review, and source-group split evidence are missing. |
| [`extract_wheat_powdery_mildew.py`](../ml/extract_wheat_powdery_mildew.py) | [InriaXagriscienceFM/bread_wheat_wheat_powdery_mildew_detection](https://huggingface.co/datasets/InriaXagriscienceFM/bread_wheat_wheat_powdery_mildew_detection) | Public; not gated | No, for current public access | Anonymous and authenticated Hub metadata passed; dataset builder passed with `token=False` and `token=True` | Pass; installed before `datasets` import | Detection-box labels do not by themselves establish whole-image classification labels; provenance, rights, and group split need review. |
| [`extract_cotton_alternaria.py`](../ml/extract_cotton_alternaria.py) | [Project-AgML/cotton_disease_classification](https://huggingface.co/datasets/Project-AgML/cotton_disease_classification) | Public; not gated | No | Anonymous and authenticated Hub metadata passed; exact `rows` endpoint succeeded without authorization | Pass; installed before `urllib.request` import | Mixed real/synthetic content needs source, rights, and independence review; labels and group IDs are unverified. |
| [`extract_maize_field_dataset.py`](../ml/extract_maize_field_dataset.py) | [InriaXagriscienceFM/maize_corn_corn_leaf_disease_detection](https://huggingface.co/datasets/InriaXagriscienceFM/maize_corn_corn_leaf_disease_detection) | Public; not gated | No | Anonymous and authenticated Hub metadata passed; exact `filter` endpoint succeeded without authorization | Pass; installed before `urllib.request` import | Hub/Mendeley counts differ (12,395 vs. approximately 17,000); image rights, source provenance, and class labels need reconciliation. |
| [`extract_sugarcane_red_rot.py`](../ml/extract_sugarcane_red_rot.py) | [InriaXagriscienceFM/sugarcane_disease_mendeley_classification](https://huggingface.co/datasets/InriaXagriscienceFM/sugarcane_disease_mendeley_classification) | Public; not gated | No | Anonymous and authenticated Hub metadata passed; exact `rows` endpoint succeeded without authorization | Pass; installed before `urllib.request` import | Per-class counts, rights-chain confirmation, label review, duplicate handling, and group IDs remain unresolved. |
| [`extract_wheat_septoria.py`](../ml/extract_wheat_septoria.py) | [InriaXagriscienceFM/bread_wheat_wheat_leaf_ethiopia_stripe_rust_classification](https://huggingface.co/datasets/InriaXagriscienceFM/bread_wheat_wheat_leaf_ethiopia_stripe_rust_classification) | Public; not gated | No | Anonymous and authenticated Hub metadata passed; exact `filter` endpoint succeeded without authorization | Pass; installed before `urllib.request` import | Original source rights, expert label review, source mapping, and group-safe split evidence remain unresolved. |
| [`extract_lemon_healthy.py`](../ml/extract_lemon_healthy.py) | [Project-AgML/lemon_leaf_disease_classification](https://huggingface.co/datasets/Project-AgML/lemon_leaf_disease_classification) | Public; not gated | No | Anonymous and authenticated Hub metadata passed; exact `filter` endpoint succeeded without authorization | Pass; installed before `urllib.request` import | Rights/provenance and source grouping remain unverified; prepared healthy count (290) conflicts with the card's raw count (210), and this extractor only obtains healthy images. |

## Authentication and implementation notes

- Direct REST loaders set a `User-Agent` header only. The unauthenticated
  endpoint dry runs confirm that these public repositories do not require a
  bearer header for the current requests. No token header was added.
- The five `datasets.load_dataset` calls omit `token`, which is appropriate for
  the repositories' verified public/non-gated status. If a future source
  becomes private or gated, use the library's supported `token=True` mechanism
  only after access is authorized; do not embed a token in source.
- The IPv4 patch is process-local, preserves the original resolver, and is
  installed before `datasets` or the direct REST request client is imported in
  the respective extractor.
- No token was created, printed, or copied. No account permissions were changed.

## Validation boundaries

Repository visibility and API access can change. Recheck metadata before any
future download. These results do not validate dataset licenses, ownership,
commercial-use rights, label correctness, duplicate/split leakage, or model
quality. All previously documented dataset-clearance blockers remain in force;
authentication success does not clear a dataset for training.
