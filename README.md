# FasalShifa (فصل شفا)

**AI-Based Crop Disease Detection and Urdu Treatment Advisory System for Farmers in Pakistan**  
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
- **Engaging Home Dashboard** with Daily Crop Health Streak, rotating crop tips, 4-crop quick cards, and recent scan history (`lib/screens/home_screen.dart`)
- **Leaf Scan & Offline AI Detection** with Camera/Gallery (`image_picker`), photo tips, and Demo Sample presets for all 16 classes (`lib/screens/scan_screen.dart`)
- **AI Result & Confidence Breakdown** with top-3 class probabilities and severity indicator (`lib/screens/result_screen.dart`)
- **Offline Expert-Verified Urdu & English Knowledge Base** covering all 16 classes across Cotton, Wheat, Sugarcane, and Maize (`lib/data/disease_knowledge_base.dart`)
- **Detection History & FastAPI Sync Queue** (`lib/screens/history_screen.dart`, `lib/services/sync_service.dart`)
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

## Connecting Your Trained MobileNetV2 / MobileNetV3 `.tflite` Model
1. Export your TensorFlow/Keras model to `crop_disease_model.tflite` and place it in `assets/models/`.
2. Add `tflite_flutter` to `pubspec.yaml`.
3. Swap the `_analyzeLeafPixels` implementation in `lib/services/disease_detector_service.dart` with `Interpreter.fromAsset(modelAssetPath)` using `labels.txt` (already aligned with all 16 classes).
