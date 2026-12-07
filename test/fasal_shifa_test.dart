import 'package:flutter_test/flutter_test.dart';
import 'package:fasal_shifa/data/disease_knowledge_base.dart';
import 'package:fasal_shifa/models/crop_models.dart';
import 'package:fasal_shifa/services/disease_detector_service.dart';

void main() {
  group('FasalShifa Knowledge Base', () {
    test('covers all 4 crops with 4 classes each (16 total)', () {
      expect(DiseaseKnowledgeBase.allDiseases.length, 16);
      for (final crop in CropType.values) {
        final items = DiseaseKnowledgeBase.byCrop(crop);
        expect(items.length, 4, reason: '${crop.name} must have 4 classes');
      }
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
    test('returns valid top candidates for demo preset offline', () async {
      final service = DiseaseDetectorService();
      final output = await service.detect(
        crop: CropType.wheat,
        demoDiseaseId: 'wheat_rust',
        sourceLabel: 'Demo Sample',
      );

      expect(output.record.crop, CropType.wheat);
      expect(output.record.diseaseId, 'wheat_rust');
      expect(output.record.confidence, greaterThan(0.85));
      expect(output.record.topCandidates.length, 3);
      expect(output.record.synced, isFalse);
    });
  });
}
