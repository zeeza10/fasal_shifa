import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:fasal_shifa/data/disease_knowledge_base.dart';
import 'package:fasal_shifa/models/crop_models.dart';
import 'package:fasal_shifa/services/app_state.dart';
import 'package:fasal_shifa/services/diagnosis_pdf_service.dart';
import 'package:fasal_shifa/services/disease_detector_service.dart';
import 'package:fasal_shifa/services/face_image_validation_service.dart';
import 'package:fasal_shifa/services/sync_service.dart';

ScanRecord _validatedRecord(String id, {String? imagePath}) {
  final disease = DiseaseKnowledgeBase.allDiseases.first;
  return ScanRecord(
    id: id,
    crop: disease.crop,
    diseaseId: disease.id,
    confidence: 0.9,
    topCandidates: [
      PredictionCandidate(
        diseaseId: disease.id,
        confidence: 0.9,
      ),
    ],
    timestamp: DateTime.utc(2025),
    imagePath: imagePath,
    sourceLabel: 'Test',
    diagnosisValidated: true,
    modelVersion: 'test-model',
  );
}

class _NoFaceBackend extends FaceImageDetectorBackend {
  @override
  Future<FaceImageValidationResult> detectFile(String imagePath) async =>
      const FaceImageValidationResult(
        status: FaceImageValidationStatus.noFaceDetected,
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FasalShifa Knowledge Base', () {
    test('covers all 5 crops with 4 classes each (20 total)', () {
      expect(DiseaseKnowledgeBase.allDiseases.length, 20);
      for (final crop in CropType.values) {
        final items = DiseaseKnowledgeBase.byCrop(crop);
        expect(items.length, 4, reason: '${crop.name} must have 4 classes');
      }
    });

    test('includes bilingual Lemon citrus advisories', () {
      final lemonDiseases = DiseaseKnowledgeBase.byCrop(CropType.lemon);
      expect(lemonDiseases.map((d) => d.id), [
        'lemon_healthy',
        'lemon_canker',
        'lemon_greening',
        'lemon_black_spot',
      ]);
      expect(lemonDiseases.every((d) => d.nameEn.isNotEmpty), isTrue);
      expect(lemonDiseases.every((d) => d.nameUr.isNotEmpty), isTrue);
    });

    test('model labels match all knowledge-base disease IDs in order',
        () async {
      final labels = (await rootBundle.loadString('assets/models/labels.txt'))
          .trim()
          .split('\n');
      expect(
          labels, DiseaseKnowledgeBase.allDiseases.map((d) => d.id).toList());
    });

    test('every disease has non-empty Urdu and English advisory fields', () {
      for (final d in DiseaseKnowledgeBase.allDiseases) {
        expect(d.nameEn, isNotEmpty);
        expect(d.nameUr, isNotEmpty);
        expect(d.descriptionEn, isNotEmpty);
        expect(d.descriptionUr, isNotEmpty);
        expect(d.symptomsEn, isNotEmpty);
        expect(d.symptomsUr, isNotEmpty);
        expect(d.managementEn, isNotEmpty);
        expect(d.managementUr, isNotEmpty);
        expect(d.pesticideGuidanceEn, isNotEmpty);
        expect(d.pesticideGuidanceUr, isNotEmpty);
        expect(d.safetyPrecautionsEn, isNotEmpty);
        expect(d.safetyPrecautionsUr, isNotEmpty);
      }
    });
  });

  group('DiseaseDetectorService', () {
    test('returns a structured rejection when no image is provided', () async {
      final service = DiseaseDetectorService();
      final output = await service.detect();

      expect(output.status, DetectionStatus.rejected);
      expect(output.rejectionReason, DetectionReason.noImage);
      expect(output.requiresRecapture, isTrue);
      expect(output.hasConfirmedDiagnosis, isFalse);
      expect(
          output.toJson().keys,
          containsAll([
            'status',
            'is_valid_plant',
            'image_quality',
            'plant_detection_confidence',
            'crop_name',
            'crop_confidence',
            'disease_id',
            'disease_name',
            'disease_confidence',
            'top_predictions',
            'rejection_reason',
            'requires_recapture',
            'model_version',
            'inference_time_ms',
          ]));
    });

    test('rejects corrupt and too-small images', () async {
      final service = DiseaseDetectorService();

      final corrupt = await service.detect(
        imageBytes: Uint8List.fromList([1, 2, 3]),
      );
      expect(corrupt.status, DetectionStatus.rejected);
      expect(corrupt.rejectionReason, DetectionReason.invalidImage);

      final smallPhoto = await _createTestPng(width: 100, height: 160);
      final lowResolution = await service.detect(imageBytes: smallPhoto);
      expect(lowResolution.status, DetectionStatus.rejected);
      expect(
        lowResolution.rejectionReason,
        DetectionReason.insufficientResolution,
      );
      expect(lowResolution.imageQuality?.width, 100);
      expect(lowResolution.imageQuality?.height, 160);
    });

    test('rejects dark, overexposed, and blurry images', () async {
      final service = DiseaseDetectorService();
      final darkPhoto = await service.detect(
        imageBytes: await _createTestPng(color: const ui.Color(0xFF080808)),
      );
      final brightPhoto = await service.detect(
        imageBytes: await _createTestPng(color: const ui.Color(0xFFFFFFFF)),
      );
      final blurryPhoto = await service.detect(
        imageBytes: await _createTestPng(color: const ui.Color(0xFF808080)),
      );

      expect(darkPhoto.rejectionReason, DetectionReason.tooDark);
      expect(brightPhoto.rejectionReason, DetectionReason.overexposed);
      expect(blurryPhoto.rejectionReason, DetectionReason.blurry);
    });

    test('never diagnoses when plant and crop models are absent', () async {
      final service = DiseaseDetectorService(
        faceImageValidationService: FaceImageValidationService(
          backend: _NoFaceBackend(),
        ),
      );
      final output = await service.detect(
        imageBytes: await _createTestPng(checkerboard: true),
        imagePath: 'test/no-face.png',
      );

      expect(output.status, DetectionStatus.inconclusive);
      expect(
        output.rejectionReason,
        DetectionReason.plantClassifierUnavailable,
      );
      expect(output.isValidPlant, isNull);
      expect(output.cropName, isNull);
      expect(output.diseaseId, isNull);
      expect(output.diseaseConfidence, isNull);
      expect(output.topPredictions, isEmpty);
      expect(output.modelVersion, isNull);
      expect(output.record, isNull);
      expect(output.imageQuality?.thresholdsValidated, isFalse);
      expect(output.imageQuality?.noiseScore, isNull);
      expect(output.hasConfirmedDiagnosis, isFalse);
    });
  });

  group('Unverified record safeguards', () {
    final advisory = DiseaseKnowledgeBase.allDiseases.first;

    ScanRecord legacyRecord() => ScanRecord(
          id: 'legacy-test',
          crop: advisory.crop,
          diseaseId: advisory.id,
          confidence: 0.99,
          topCandidates: const [],
          timestamp: DateTime.utc(2025, 1, 15),
          sourceLabel: 'Legacy',
        );

    test('legacy records load without being marked as verified', () {
      final record = ScanRecord.fromJson({
        'id': 'legacy-test',
        'crop': 'cotton',
        'diseaseId': advisory.id,
        'confidence': 0.99,
        'timestamp': '2025-01-15T00:00:00.000Z',
      });

      expect(record.diagnosisValidated, isFalse);
      expect(record.modelVersion, isNull);
      expect(record.hasValidModelProvenance, isFalse);
    });

    test('unknown crop IDs are preserved but never accepted as a diagnosis',
        () {
      final record = ScanRecord.fromJson({
        'id': 'unknown-crop',
        'crop': 'rice',
        'diseaseId': advisory.id,
        'confidence': 0.99,
        'timestamp': '2025-01-15T00:00:00.000Z',
        'diagnosisValidated': true,
        'modelVersion': 'legacy-model',
      });

      expect(record.crop, isNull);
      expect(record.unrecognizedCropId, 'rice');
      expect(record.toJson()['crop'], 'rice');
      expect(record.hasValidModelProvenance, isFalse);
    });

    test('unknown disease IDs do not return the Cotton Healthy advisory', () {
      expect(
        () => DiseaseKnowledgeBase.getById('unknown_disease'),
        throwsArgumentError,
      );
      expect(DiseaseKnowledgeBase.tryGetById('unknown_disease'), isNull);
    });

    test('unverified records cannot be added to history or synced', () async {
      final record = legacyRecord();
      final appState = AppState();

      await expectLater(appState.addScanRecord(record), throwsArgumentError);
      expect(appState.history, isEmpty);

      await expectLater(
        SyncService().syncPendingRecords(
          baseUrl: 'http://localhost',
          farmer: null,
          pendingRecords: [record],
          simulateOffline: true,
          authToken: null,
          hasPrivacyConsent: false,
        ),
        throwsArgumentError,
      );
    });

    test('sync does not send data without explicit consent and auth', () async {
      var requestCount = 0;
      final service = SyncService(
        client: MockClient((request) async {
          requestCount++;
          return http.Response('', 200);
        }),
      );
      final result = await service.syncPendingRecords(
        baseUrl: 'https://api.example.com',
        farmer: null,
        pendingRecords: [_validatedRecord('sync-test')],
        simulateOffline: false,
        authToken: 'test-token',
        hasPrivacyConsent: false,
      );

      expect(result.reachedServer, isFalse);
      expect(result.syncedCount, 0);

      final withoutToken = await service.syncPendingRecords(
        baseUrl: 'https://api.example.com',
        farmer: null,
        pendingRecords: [_validatedRecord('sync-test-no-token')],
        simulateOffline: false,
        authToken: null,
        hasPrivacyConsent: true,
      );
      expect(withoutToken.reachedServer, isFalse);
      expect(requestCount, 0);
    });

    test('sync refuses HTTP even with consent and bearer auth', () async {
      var requestCount = 0;
      final service = SyncService(
        client: MockClient((request) async {
          requestCount++;
          return http.Response('', 200);
        }),
      );

      final result = await service.syncPendingRecords(
        baseUrl: 'http://api.example.com',
        farmer: null,
        pendingRecords: [_validatedRecord('sync-test-http')],
        simulateOffline: false,
        authToken: 'test-token',
        hasPrivacyConsent: true,
      );

      expect(result.reachedServer, isFalse);
      expect(requestCount, 0);
    });

    test('sync uses HTTPS and bearer auth when explicitly enabled', () async {
      var requestUrl = '';
      var authorization = '';
      var requestBody = '';
      final service = SyncService(
        client: MockClient((request) async {
          requestUrl = request.url.toString();
          authorization = request.headers['authorization'] ?? '';
          requestBody = request.body;
          return http.Response('', 200);
        }),
      );

      final result = await service.syncPendingRecords(
        baseUrl: 'https://api.example.com/',
        farmer: null,
        pendingRecords: [
          _validatedRecord(
            'sync-test-secure',
            imagePath: r'C:\private\leaf.jpg',
          ),
        ],
        simulateOffline: false,
        authToken: 'test-token',
        hasPrivacyConsent: true,
      );

      expect(result.reachedServer, isTrue);
      expect(requestUrl, 'https://api.example.com/api/v1/detections/sync');
      expect(authorization, 'Bearer test-token');
      final payload = jsonDecode(requestBody) as Map<String, dynamic>;
      final syncedRecord =
          (payload['records'] as List).single as Map<String, dynamic>;
      expect(syncedRecord.containsKey('imagePath'), isFalse);
      expect(requestBody, isNot(contains(r'C:\private\leaf.jpg')));
    });

    test('unverified records cannot generate treatment PDFs', () async {
      await expectLater(
        DiagnosisPdfService().generate(
          record: legacyRecord(),
          disease: advisory,
          isUrdu: true,
          imageBytes: null,
          farmerName: null,
          district: null,
          inferenceMs: 1,
          engineMode: 'legacy',
        ),
        throwsArgumentError,
      );
    });
  });

  test('generates a valid Urdu diagnosis PDF using the existing advisory',
      () async {
    final disease = DiseaseKnowledgeBase.allDiseases.first;
    final record = ScanRecord(
      id: 'pdf-test-report',
      crop: disease.crop,
      diseaseId: disease.id,
      confidence: 0.93,
      topCandidates: [
        PredictionCandidate(
          diseaseId: disease.id,
          confidence: 0.93,
        ),
      ],
      timestamp: DateTime.utc(2025, 1, 15, 10),
      sourceLabel: 'Validated test fixture',
      diagnosisValidated: true,
      modelVersion: 'test-model-v1',
    );

    final bytes = await DiagnosisPdfService().generate(
      record: record,
      disease: disease,
      isUrdu: true,
      imageBytes: null,
      farmerName: 'Test Farmer',
      district: 'Test District',
      inferenceMs: 42,
      engineMode: 'Offline Test',
    );

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}

Future<Uint8List> _createTestPng({
  int width = 256,
  int height = 256,
  ui.Color color = const ui.Color(0xFF808080),
  bool checkerboard = false,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(color, ui.BlendMode.src);

  if (checkerboard) {
    final paint = ui.Paint();
    const squareSize = 8;
    for (var y = 0; y < height; y += squareSize) {
      for (var x = 0; x < width; x += squareSize) {
        paint.color = ((x ~/ squareSize + y ~/ squareSize).isEven)
            ? const ui.Color(0xFF40A040)
            : const ui.Color(0xFF204020);
        canvas.drawRect(
          ui.Rect.fromLTWH(
            x.toDouble(),
            y.toDouble(),
            squareSize.toDouble(),
            squareSize.toDouble(),
          ),
          paint,
        );
      }
    }
  }

  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  if (data == null) throw StateError('Could not encode the test image.');
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}
