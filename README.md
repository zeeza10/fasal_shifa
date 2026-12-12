# FasalShifa (فصل شفا)

**Offline Crop Information and Urdu Advisory App for Farmers in Pakistan**
*BSCS (B) Session 2023–2027 • Muhammad Huzaifa (Roll No. 059) • Supervisor: Prof. Mr. Luqman Khan*

## App Name & Visual Design
- **Name:** **FasalShifa (فصل شفا)** — *"Crop Healing"* — easy to remember, natural in Urdu & English, and immediately communicates trust and practical value to Pakistani farmers.
- **Color Psychology (Green • Red • Orange • Yellow):**
  - **Green (`#15803D` / `#22C55E`)**: Healthy crops, primary brand identity, verified advice, and agricultural trust.
  - **Yellow (`#FACC15` / `#EAB308`)**: Daily farmer check-in streaks, early caution alerts, and outdoor-readable highlight badges.
  - **Orange (`#F97316` / `#EA580C`)**: High-visibility camera scan CTAs, moderate disease alerts, and interactive controls.
  - **Red (`#DC2626` / `#991B1B`)**: Severe disease alerts (e.g., CLCuD, Wheat Rust, Red Rot, Northern Leaf Blight) and critical pesticide safety warnings.

## Implemented Flutter Modules
- **Urdu (RTL) & English (LTR) Bilingual UI** with instant top-bar switching (`lib/core/l10n/app_strings.dart`)
- **Farmer Registration, Sign In & Offline Guest Mode** (`lib/screens/auth_screen.dart`)
- **Engaging Home Dashboard** with Daily Crop Health Streak, rotating crop tips, five-crop quick cards, and recent scan history (`lib/screens/home_screen.dart`)
- **Leaf Photo Quality Checks** for decoding, minimum resolution, exposure, and sharpness. These provisional checks are not calibrated and do not identify plants, crops, or diseases.
- **Fail-Closed Photo Flow**: disease diagnosis, confirmed results, and treatment PDFs remain disabled because the required validated models are not bundled.
- **Legacy Scan History** remains stored but is marked unverified; unverified entries cannot be synced or exported as treatment reports.
- **Offline Urdu & English Knowledge Base** covering Cotton, Wheat, Sugarcane, Maize, and Lemon/Citrus. Lemon advisories are screening guidance and require local expert confirmation (`lib/data/disease_knowledge_base.dart`)
- **Local Detection History**; network sync is blocked until authenticated HTTPS and explicit privacy consent are implemented (`lib/screens/history_screen.dart`, `lib/services/sync_service.dart`)
- **Offline Disease Library** (`lib/screens/library_screen.dart`)
- **Settings & Offline Simulation Toggle** (`lib/screens/profile_screen.dart`)

## Getting Started (Once Flutter SDK Is Installed)
1. Install the [Flutter SDK for Windows](https://docs.flutter.dev/get-started/install/windows) and ensure `flutter` is added to your system `PATH`.
2. Open this folder (`fasal_shifa`) in VS Code or Android Studio and run:
   ```bash
   flutter create . --platforms=android
   flutter pub get
   flutter test
   flutter run
   ```
   *(Running `flutter create . --platforms=android` generates the native `android/` Gradle wrapper & `AndroidManifest.xml` for your installed Flutter version while keeping all `lib/`, `assets/`, `test/`, and `pubspec.yaml` files intact.)*

## Training the MobileNetV2 `.tflite` Model
Run the dataset QC inventory before training. It inspects ZIPs and prepared
class folders without extracting or relabeling images, records exact and
perceptual duplicate candidates, and writes a machine-readable manifest:
```powershell
py -3.11 ml\dataset_qc.py <archive.zip> --dataset-directory <prepared-root> `
  --manifest ml\reports\dataset_manifest.json `
  --report docs\DATASET_COMPLETION_REPORT.md
```
Unlabeled archives and externally pre-augmented images are excluded from
training counts. pHash matches require manual review; the tool never deletes or
merges images.

1. Prepare one directory per class using the exact names in `ml/train_cnn.py` and `assets/models/labels.txt`. Use only images with documented rights and expert-reviewed labels; do not use the three blocked uploads listed in the [provenance register](docs/DATASET_PROVENANCE_REGISTER.md).
2. Install Python 3.11 dependencies: `tensorflow-cpu`, `pillow`, `numpy`, and `scikit-learn`.
3. Create a JSON split manifest with `schema_version: 1` and a `records` array. Every record must contain `path` (relative to dataset root, using `/`), `class_name`, `group_id` (farm/plant/session), and `split` (`train`, `validation`, or `test`). All images must be listed; source groups cannot cross splits; every class must be present in all three splits; exact duplicate bytes are rejected.
4. Run `py -3.11 -m ml.train_cnn --data <dataset-root> --split-manifest <verified-split.json> --output ml/artifacts`. The script evaluates only the held-out test split and exports to a research-only directory, not `assets/models`.
5. Experimental output is not launch-ready. The model still requires verified source rights, label provenance, independent Pakistan field validation, calibrated rejection behavior, Flutter inference integration, and release QA before any diagnosis can be enabled. Public benchmark accuracy does not establish accuracy on Pakistani farms.

### External dataset eligibility
No external dataset is currently cleared as an alternative for model training:
source, commercial-use rights, redistribution terms, and expert label
provenance have not been independently verified together. Dataset-card license
claims alone are not sufficient. Existing downloaded data must remain outside
release-model training until each source is individually cleared.

Current downloaded/extracted images live outside the repository in session storage. The repository bundles only the disease-label file; it has no plant/non-plant classifier, leaf detector, crop identifier, or trained disease model. The disease-only MobileNetV2 export is not sufficient to re-enable diagnosis. Demo predictions have been removed. Before launch, the full staged model pipeline needs licensed data, expert-verified labels, calibrated rejection thresholds, independent negative-image testing, Pakistan field validation, and release signing.

See the [production readiness report](docs/PRODUCTION_READINESS_REPORT.md),
[dataset completion report](docs/DATASET_COMPLETION_REPORT.md),
[dataset provenance register](docs/DATASET_PROVENANCE_REGISTER.md),
[model status](docs/ML_MODEL_STATUS.md),
[training report](docs/AI_MODEL_TRAINING_REPORT.md),
[evaluation report](docs/MODEL_EVALUATION_REPORT.md),
[AI test results](docs/AI_TEST_RESULTS.md),
[TFLite integration report](docs/TFLITE_INTEGRATION_REPORT.md),
[Android release QA report](docs/ANDROID_RELEASE_QA_REPORT.md),
[deployment checklist](docs/PRODUCTION_DEPLOYMENT_CHECKLIST.md), and
[computer-vision audit](docs/COMPUTER_VISION_AUDIT.md).
