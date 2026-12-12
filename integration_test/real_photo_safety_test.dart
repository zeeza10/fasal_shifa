import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fasal_shifa/services/disease_detector_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Android ML Kit rejects real face photos and honors EXIF rotation',
      (tester) async {
    const imagePaths = [
      '/data/user/0/com.fasalshifa.fasal_shifa/cache/fasal_shifa_face_test.jpg',
      '/data/user/0/com.fasalshifa.fasal_shifa/cache/fasal_shifa_face_test_2.jpg',
      '/data/user/0/com.fasalshifa.fasal_shifa/cache/fasal_shifa_face_test_3.jpg',
      '/data/user/0/com.fasalshifa.fasal_shifa/cache/fasal_shifa_face_orientation_6.jpg',
      '/data/user/0/com.fasalshifa.fasal_shifa/cache/fasal_shifa_face_orientation_8.jpg',
    ];
    final detector = DiseaseDetectorService();
    addTearDown(detector.dispose);

    for (final imagePath in imagePaths) {
      final imageFile = File(imagePath);
      expect(
        imageFile.existsSync(),
        isTrue,
        reason: 'Push all face-photo fixtures to the emulator app cache first.',
      );
      final result = await detector.detect(
        imageBytes: await imageFile.readAsBytes(),
        imagePath: imagePath,
      );

      expect(result.status, DetectionStatus.rejected, reason: imagePath);
      expect(
        result.rejectionReason,
        DetectionReason.faceDetected,
        reason: imagePath,
      );
      expect(result.isValidPlant, isFalse, reason: imagePath);
      expect(result.diseaseId, isNull, reason: imagePath);
      expect(result.hasConfirmedDiagnosis, isFalse, reason: imagePath);
      expect(result.imageQuality?.resolutionSufficient, isTrue,
          reason: imagePath);
    }
  });
}
