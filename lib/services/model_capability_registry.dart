import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';

enum ModelCapabilityStatus {
  modelReady,
  datasetIncomplete,
  modelNotTrained,
  validationPending,
  disabled,
}

extension ModelCapabilityStatusCode on ModelCapabilityStatus {
  String get code => switch (this) {
        ModelCapabilityStatus.modelReady => 'MODEL_READY',
        ModelCapabilityStatus.datasetIncomplete => 'DATASET_INCOMPLETE',
        ModelCapabilityStatus.modelNotTrained => 'MODEL_NOT_TRAINED',
        ModelCapabilityStatus.validationPending => 'VALIDATION_PENDING',
        ModelCapabilityStatus.disabled => 'DISABLED',
      };
}

class DiseaseModelCapability {
  const DiseaseModelCapability({
    required this.diseaseId,
    required this.crop,
    required this.status,
    required this.availableUniqueImages,
    required this.blockers,
    this.modelVersion,
  });

  final String diseaseId;
  final CropType? crop;
  final ModelCapabilityStatus status;
  final int availableUniqueImages;
  final List<String> blockers;
  final String? modelVersion;

  bool get canDiagnose =>
      status == ModelCapabilityStatus.modelReady &&
      modelVersion?.trim().isNotEmpty == true;
}

class ModelCapabilityRegistry {
  ModelCapabilityRegistry._();

  static const int minimumTrainingImagesPerClass = 100;

  static const Map<String, int> _preparedUniqueImageCounts = {
    'cotton_alternaria_leaf_spot': 19,
    'cotton_bacterial_blight': 250,
    'cotton_healthy': 257,
    'cotton_leaf_curl_disease': 431,
    'wheat_healthy': 2216,
    'wheat_rust': 11783,
    'wheat_powdery_mildew': 435,
    'wheat_septoria_leaf_blotch': 97,
    'sugarcane_healthy': 430,
    'sugarcane_red_rot': 132,
    'sugarcane_smut': 316,
    'sugarcane_rust': 284,
    'maize_healthy': 1859,
    'maize_common_rust': 100,
    'maize_gray_leaf_spot': 2379,
    'maize_northern_leaf_blight': 100,
    'lemon_healthy': 290,
    'lemon_canker': 241,
    'lemon_greening': 220,
    'lemon_black_spot': 190,
  };

  static const Map<String, String> _modelVersions = {};
  static const Set<String> _validatedModelIds = {};

  static List<DiseaseModelCapability> get all => List.unmodifiable(
        DiseaseKnowledgeBase.allDiseases.map(
          (disease) => forDiseaseId(disease.id),
        ),
      );

  static DiseaseModelCapability forDiseaseId(String diseaseId) {
    final disease = DiseaseKnowledgeBase.tryGetById(diseaseId);
    if (disease == null) {
      return DiseaseModelCapability(
        diseaseId: diseaseId,
        crop: null,
        status: ModelCapabilityStatus.disabled,
        availableUniqueImages: 0,
        blockers: const ['unsupportedDiseaseId'],
      );
    }

    final imageCount = _preparedUniqueImageCounts[diseaseId] ?? 0;
    final modelVersion = _modelVersions[diseaseId];
    final hasModel = modelVersion?.trim().isNotEmpty == true;
    final validated = _validatedModelIds.contains(diseaseId);
    final status = imageCount < minimumTrainingImagesPerClass
        ? ModelCapabilityStatus.datasetIncomplete
        : !hasModel
            ? ModelCapabilityStatus.modelNotTrained
            : !validated
                ? ModelCapabilityStatus.validationPending
                : ModelCapabilityStatus.modelReady;
    final blockers = <String>[
      if (imageCount < minimumTrainingImagesPerClass)
        'fewerThanMinimumUniqueImages',
      if (!hasModel) 'productionModelNotAvailable',
      if (!validated) 'independentFieldValidationPending',
      'sourceRightsAndLabelProvenanceUnverified',
      'groupedPakistanFieldEvaluationUnavailable',
    ];

    return DiseaseModelCapability(
      diseaseId: diseaseId,
      crop: disease.crop,
      status: status,
      availableUniqueImages: imageCount,
      blockers: List.unmodifiable(blockers),
      modelVersion: modelVersion,
    );
  }

  static List<DiseaseModelCapability> forCrop(CropType crop) =>
      List.unmodifiable(
        DiseaseKnowledgeBase.byCrop(crop).map(
          (disease) => forDiseaseId(disease.id),
        ),
      );

  static bool canDiagnoseCrop(CropType crop) =>
      forCrop(crop).any((capability) => capability.canDiagnose);

  static bool supportsCropId(String cropId) =>
      CropType.values.any((crop) => crop.id == cropId);

  static bool allowsModelVersion(String diseaseId, String? modelVersion) {
    final capability = forDiseaseId(diseaseId);
    return capability.canDiagnose &&
        modelVersion?.trim().isNotEmpty == true &&
        capability.modelVersion == modelVersion;
  }
}
