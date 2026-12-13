import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fasal_shifa/main.dart';
import 'package:fasal_shifa/core/l10n/app_strings.dart';
import 'package:fasal_shifa/screens/auth_screen.dart';
import 'package:fasal_shifa/screens/scan_screen.dart';
import 'package:fasal_shifa/screens/splash_screen.dart';
import 'package:fasal_shifa/services/app_state.dart';
import 'package:fasal_shifa/services/disease_detector_service.dart';

class _FixedImagePicker extends ImagePicker {
  _FixedImagePicker(this.image);

  final XFile image;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async =>
      image;
}

class _WaitingDiseaseDetector extends DiseaseDetectorService {
  final Completer<DetectionResponse> result = Completer<DetectionResponse>();

  @override
  Future<DetectionResponse> detect({
    Uint8List? imageBytes,
    String? imagePath,
  }) =>
      result.future;

  @override
  void dispose() {}
}

void main() {
  test('face and plant validation messages are distinct and bilingual', () {
    const english = AppStrings(isUrdu: false);
    const urdu = AppStrings(isUrdu: true);

    expect(
      english.faceRejectedMessage,
      'A human face was detected. Please upload a plant or leaf photograph.',
    );
    expect(
      urdu.faceRejectedMessage,
      'تصویر میں انسانی چہرہ موجود ہے۔ براہِ کرم پودے یا پتے کی تصویر منتخب کریں۔',
    );
    expect(english.plantValidationUnavailableMessage,
        contains('not been confirmed as a plant'));
    expect(
      english.plantValidationUnavailableMessage,
      isNot(english.faceRejectedMessage),
    );
    expect(
        urdu.plantValidationUnavailableMessage, contains('پودا ثابت نہیں ہوا'));
  });

  testWidgets('FasalShifaApp supports Urdu and English localization', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    addTearDown(appState.dispose);
    await tester.pumpWidget(FasalShifaApp(appState: appState));
    expect(find.byType(SplashScreen), findsOneWidget);

    await appState.init();
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await appState.setLanguage(isUrdu: false);
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scan screen offers front and rear camera choices', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    addTearDown(appState.dispose);
    await appState.init();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanScreen(appState: appState),
        ),
      ),
    );
    final strings = AppStrings(isUrdu: appState.isUrdu);
    final cameraButton = find.text(strings.cameraBtn);
    for (var scroll = 0;
        scroll < 8 && cameraButton.evaluate().isEmpty;
        scroll++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
    }
    expect(cameraButton, findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(cameraButton);
    await tester.pumpAndSettle();

    expect(find.text(strings.frontCameraLabel), findsOneWidget);
    expect(find.text(strings.rearCameraLabel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scan screen does not offer a working diagnosis without models',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    addTearDown(appState.dispose);
    await appState.init();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanScreen(appState: appState),
        ),
      ),
    );
    final strings = AppStrings(isUrdu: appState.isUrdu);
    final capabilityNotice = find.text(strings.scanCapabilityNotice);
    for (var scroll = 0;
        scroll < 8 && capabilityNotice.evaluate().isEmpty;
        scroll++) {
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    expect(capabilityNotice, findsOneWidget);
    final diagnosisButton = find.text(strings.diagnosisUnavailableLabel);
    for (var scroll = 0;
        scroll < 8 && diagnosisButton.evaluate().isEmpty;
        scroll++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
    }

    expect(diagnosisButton, findsOneWidget);
    final button = find.ancestor(
      of: diagnosisButton,
      matching: find.byType(ElevatedButton),
    );
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('validates a picked image before preview or diagnosis progress',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    addTearDown(appState.dispose);
    await appState.init();

    final detector = _WaitingDiseaseDetector();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScanScreen(
            appState: appState,
            imagePicker: _FixedImagePicker(
              XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'leaf.jpg'),
            ),
            detector: detector,
          ),
        ),
      ),
    );

    final strings = AppStrings(isUrdu: appState.isUrdu);
    final galleryButton = find.text(strings.galleryBtn);
    for (var scroll = 0;
        scroll < 8 && galleryButton.evaluate().isEmpty;
        scroll++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
    }
    expect(galleryButton, findsOneWidget);
    await tester.tap(galleryButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(strings.imageValidationInProgress), findsNWidgets(2));
    expect(find.text(strings.diagnosisInProgressMessage), findsNothing);
    expect(find.byType(Image), findsNothing);
    final diagnosisButton = find.byType(ElevatedButton).last;
    expect(tester.widget<ElevatedButton>(diagnosisButton).onPressed, isNull);

    detector.result.complete(
      DetectionResponse(
        status: DetectionStatus.rejected,
        isValidPlant: false,
        imageQuality: null,
        plantDetectionConfidence: null,
        cropName: null,
        cropConfidence: null,
        diseaseId: null,
        diseaseName: null,
        diseaseConfidence: null,
        topPredictions: const [],
        rejectionReason: DetectionReason.faceDetected,
        requiresRecapture: true,
        modelVersion: null,
        inferenceTimeMs: 1,
        record: null,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(strings.faceRejectedMessage), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    final diagnosisUnavailable = find.text(strings.diagnosisUnavailableLabel);
    for (var scroll = 0;
        scroll < 8 && diagnosisUnavailable.evaluate().isEmpty;
        scroll++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
    }
    expect(diagnosisUnavailable, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
