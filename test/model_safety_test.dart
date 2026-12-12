import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:fasal_shifa/data/disease_knowledge_base.dart';
import 'package:fasal_shifa/models/crop_models.dart';
import 'package:fasal_shifa/services/app_state.dart';
import 'package:fasal_shifa/services/disease_detector_service.dart';
import 'package:fasal_shifa/services/face_image_validation_service.dart';
import 'package:fasal_shifa/services/model_capability_registry.dart';
import 'package:fasal_shifa/services/model_input_preprocessor.dart';
import 'package:fasal_shifa/services/plant_validation_service.dart';

class _FixedPlantBackend extends PlantClassifierBackend {
  _FixedPlantBackend(this.result);

  final PlantValidationResult result;

  @override
  Future<PlantValidationResult> classify(Uint8List imageBytes) async => result;
}

class _FixedFaceBackend extends FaceImageDetectorBackend {
  _FixedFaceBackend(this.result);

  final FaceImageValidationResult result;

  @override
  Future<FaceImageValidationResult> detectFile(String imagePath) async => result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Plant validation fail-closed interface', () {
    test('missing model is unavailable, not a plant classification', () async {
      final result = await PlantValidationService().validate(
        Uint8List.fromList([1]),
      );

      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.modelMissing);
    });

    test('model version mismatch cannot be accepted as plant', () async {
      final service = PlantValidationService(
        backend: _FixedPlantBackend(
          const PlantValidationResult(
            status: PlantValidationStatus.plant,
            confidence: 0.97,
            modelVersion: 'plant-v1',
          ),
        ),
        expectedModelVersion: 'plant-v2',
      );

      final result = await service.validate(Uint8List.fromList([1]));
      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.modelVersionMismatch);
    });

    test('invalid prediction confidence is inconclusive', () async {
      final service = PlantValidationService(
        backend: _FixedPlantBackend(
          const PlantValidationResult(
            status: PlantValidationStatus.plant,
            confidence: 1.4,
            modelVersion: 'plant-v1',
          ),
        ),
      );

      final result = await service.validate(Uint8List.fromList([1]));
      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.invalidModelOutput);
    });

    test('TFLite asset loading failure remains explicitly unavailable',
        () async {
      final backend = TflitePlantClassifierBackend(
        modelVersion: 'plant-v1',
        nonPlantThreshold: 0.9,
        plantThreshold: 0.9,
        interpreterLoader: (_) async {
          throw const TfliteModelLoadException('asset missing');
        },
      );
      final service = PlantValidationService(backend: backend);

      final result = await service.validate(Uint8List.fromList([1]));
      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.modelLoadFailed);
      service.dispose();
    });

    test('non-plant model output rejects through the shared detector path',
        () async {
      final detector = DiseaseDetectorService(
        faceImageValidationService: FaceImageValidationService(
          backend: _FixedFaceBackend(
            const FaceImageValidationResult(
              status: FaceImageValidationStatus.noFaceDetected,
            ),
          ),
        ),
        plantValidationService: PlantValidationService(
          backend: _FixedPlantBackend(
            const PlantValidationResult(
              status: PlantValidationStatus.nonPlant,
              confidence: 0.98,
              modelVersion: 'plant-v1',
            ),
          ),
          expectedModelVersion: 'plant-v1',
        ),
      );
      addTearDown(detector.dispose);

      final result = await detector.detect(
        imageBytes: await _createCheckerboardPng(),
        imagePath: 'test/selected.png',
      );

      expect(result.status, DetectionStatus.rejected);
      expect(result.rejectionReason, DetectionReason.nonPlantImage);
      expect(result.isValidPlant, isFalse);
      expect(result.diseaseId, isNull);
      expect(result.hasConfirmedDiagnosis, isFalse);
    });

    test('face detection rejects before plant classification', () async {
      final detector = DiseaseDetectorService(
        faceImageValidationService: FaceImageValidationService(
          backend: _FixedFaceBackend(
            const FaceImageValidationResult(
              status: FaceImageValidationStatus.faceDetected,
              faceCount: 1,
            ),
          ),
        ),
      );
      addTearDown(detector.dispose);

      final result = await detector.detect(
        imageBytes: await _createCheckerboardPng(),
        imagePath: 'test/face.jpg',
      );

      expect(result.status, DetectionStatus.rejected);
      expect(result.rejectionReason, DetectionReason.faceDetected);
      expect(result.isValidPlant, isFalse);
      expect(result.diseaseId, isNull);
    });

    test('face-free image is not accepted without plant classifier', () async {
      final detector = DiseaseDetectorService(
        faceImageValidationService: FaceImageValidationService(
          backend: _FixedFaceBackend(
            const FaceImageValidationResult(
              status: FaceImageValidationStatus.noFaceDetected,
            ),
          ),
        ),
      );
      addTearDown(detector.dispose);

      final result = await detector.detect(
        imageBytes: await _createCheckerboardPng(),
        imagePath: 'test/no-face.png',
      );

      expect(result.status, DetectionStatus.inconclusive);
      expect(result.rejectionReason, DetectionReason.plantClassifierUnavailable);
      expect(result.isValidPlant, isNull);
    });

    test('default detector works offline and never claims plant presence',
        () async {
      final detector = DiseaseDetectorService();
      addTearDown(detector.dispose);

      final result = await detector.detect(
        imageBytes: await _createCheckerboardPng(),
      );

      expect(result.status, DetectionStatus.inconclusive);
      expect(
        result.rejectionReason,
        DetectionReason.faceDetectorUnavailable,
      );
      expect(result.isValidPlant, isNull);
      expect(result.diseaseId, isNull);
    });
  });

  group('Model input contract', () {
    test('RGBA conversion produces RGB float values in [-1, 1]', () {
      final rgba = Uint8List(ModelInputPreprocessor.width *
          ModelInputPreprocessor.height *
          4);
      for (var index = 0; index < rgba.length; index += 4) {
        rgba[index] = 0;
        rgba[index + 1] = 127;
        rgba[index + 2] = 255;
        rgba[index + 3] = 255;
      }

      final input = ModelInputPreprocessor.normalizeRgba(rgba);
      expect(
        input.length,
        ModelInputPreprocessor.width *
            ModelInputPreprocessor.height *
            ModelInputPreprocessor.channels,
      );
      expect(input[0], -1);
      expect(input[1], closeTo(127 / 127.5 - 1, 0.00001));
      expect(input[2], 1);
      expect(input.every((value) => value >= -1 && value <= 1), isTrue);
    });
  });

  group('Disease model capability registry', () {
    test('all current disease classes remain non-operational', () {
      expect(ModelCapabilityRegistry.all, hasLength(20));
      expect(
        ModelCapabilityRegistry.all.any((capability) => capability.canDiagnose),
        isFalse,
      );
      expect(
        ModelCapabilityRegistry.forDiseaseId('cotton_alternaria_leaf_spot')
            .status,
        ModelCapabilityStatus.datasetIncomplete,
      );
      expect(
        ModelCapabilityRegistry.forDiseaseId('cotton_healthy').status,
        ModelCapabilityStatus.modelNotTrained,
      );
      expect(
        ModelCapabilityRegistry.canDiagnoseCrop(CropType.lemon),
        isFalse,
      );
    });

    test('unsupported crops and unknown predictions are disabled', () {
      expect(ModelCapabilityRegistry.supportsCropId('lemon'), isTrue);
      expect(ModelCapabilityRegistry.supportsCropId('rice'), isFalse);
      expect(
        ModelCapabilityRegistry.forDiseaseId('rice_blast').status,
        ModelCapabilityStatus.disabled,
      );
      expect(
        ModelCapabilityRegistry.allowsModelVersion(
          'cotton_healthy',
          'unrecognized-model',
        ),
        isFalse,
      );
      expect(
        DiseaseKnowledgeBase.tryGetById('unknown-class'),
        isNull,
      );
    });

    test('unregistered model predictions cannot be saved as diagnoses',
        () async {
      final disease = DiseaseKnowledgeBase.allDiseases.first;
      final appState = AppState();
      final record = ScanRecord(
        id: 'unregistered-model',
        crop: disease.crop,
        diseaseId: disease.id,
        confidence: 0.99,
        topCandidates: [
          PredictionCandidate(
            diseaseId: disease.id,
            confidence: 0.99,
          ),
        ],
        timestamp: DateTime.utc(2025),
        sourceLabel: 'Test',
        diagnosisValidated: true,
        modelVersion: 'unregistered-model-v1',
      );

      await expectLater(appState.addScanRecord(record), throwsArgumentError);
      expect(appState.history, isEmpty);
      appState.dispose();
    });
  });
}

Future<Uint8List> _createCheckerboardPng() async {
  const width = 256;
  const height = 256;
  const squareSize = 8;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final paint = ui.Paint();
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
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  if (data == null) throw StateError('Could not encode the test image.');
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}
