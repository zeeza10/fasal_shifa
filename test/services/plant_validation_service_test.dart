import 'dart:typed_data';

import 'package:fasal_shifa/services/plant_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePlantClassifierBackend extends PlantClassifierBackend {
  _FakePlantClassifierBackend(this.result);

  final PlantValidationResult result;
  bool disposed = false;

  @override
  Future<PlantValidationResult> classify(Uint8List imageBytes) async => result;

  @override
  void dispose() {
    disposed = true;
  }
}

void main() {
  final image = Uint8List.fromList([1, 2, 3]);

  group('PlantValidationService', () {
    test('returns a valid plant result with confidence and model version', () async {
      final backend = _FakePlantClassifierBackend(
        const PlantValidationResult(
          status: PlantValidationStatus.plant,
          confidence: 0.97,
          modelVersion: 'plant-v1',
        ),
      );
      final service = PlantValidationService(backend: backend);

      final result = await service.validate(image);

      expect(result.status, PlantValidationStatus.plant);
      expect(result.confidence, 0.97);
      expect(result.modelVersion, 'plant-v1');
    });

    test('fails closed when confidence is missing', () async {
      final service = PlantValidationService(
        backend: _FakePlantClassifierBackend(
          const PlantValidationResult(
            status: PlantValidationStatus.plant,
            modelVersion: 'plant-v1',
          ),
        ),
      );

      final result = await service.validate(image);

      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.invalidModelOutput);
    });

    test('fails closed when confidence is outside probability range', () async {
      final service = PlantValidationService(
        backend: _FakePlantClassifierBackend(
          const PlantValidationResult(
            status: PlantValidationStatus.plant,
            confidence: 1.2,
            modelVersion: 'plant-v1',
          ),
        ),
      );

      final result = await service.validate(image);

      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.invalidModelOutput);
    });

    test('fails closed when model version is missing', () async {
      final service = PlantValidationService(
        backend: _FakePlantClassifierBackend(
          const PlantValidationResult(
            status: PlantValidationStatus.plant,
            confidence: 0.9,
          ),
        ),
      );

      final result = await service.validate(image);

      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.invalidModelOutput);
    });

    test('rejects a model version that differs from the expected version', () async {
      final service = PlantValidationService(
        backend: _FakePlantClassifierBackend(
          const PlantValidationResult(
            status: PlantValidationStatus.plant,
            confidence: 0.9,
            modelVersion: 'plant-v1',
          ),
        ),
        expectedModelVersion: 'plant-v2',
      );

      final result = await service.validate(image);

      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.modelVersionMismatch);
    });

    test('preserves inconclusive low-confidence results', () async {
      final service = PlantValidationService(
        backend: _FakePlantClassifierBackend(
          const PlantValidationResult(
            status: PlantValidationStatus.inconclusive,
            confidence: 0.54,
            modelVersion: 'plant-v1',
            issue: PlantValidationIssue.lowConfidence,
          ),
        ),
      );

      final result = await service.validate(image);

      expect(result.status, PlantValidationStatus.inconclusive);
      expect(result.issue, PlantValidationIssue.lowConfidence);
    });

    test('preserves unavailable model status without inventing a prediction', () async {
      final service = PlantValidationService(
        backend: const MissingPlantClassifierBackend(),
      );

      final result = await service.validate(image);

      expect(result.status, PlantValidationStatus.unavailable);
      expect(result.issue, PlantValidationIssue.modelMissing);
    });

    test('disposes its classifier backend', () {
      final backend = _FakePlantClassifierBackend(
        const PlantValidationResult.unavailable(
          PlantValidationIssue.modelMissing,
        ),
      );
      final service = PlantValidationService(backend: backend);

      service.dispose();

      expect(backend.disposed, isTrue);
    });
  });
}
