import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../models/crop_models.dart';
import 'face_image_validation_service.dart';
import 'plant_validation_service.dart';

enum DetectionStatus { rejected, inconclusive, diagnosed }

enum DetectionReason {
  noImage,
  invalidImage,
  insufficientResolution,
  tooDark,
  overexposed,
  blurry,
  plantClassifierUnavailable,
  leafDetectorUnavailable,
  cropIdentifierUnavailable,
  diseaseClassifierUnavailable,
  pipelineNotValidated,
  faceDetected,
  faceDetectorUnavailable,
  nonPlantImage,
  leafNotFound,
  unsupportedCrop,
  cropUncertain,
  lowConfidence,
  unknownDisease,
  modelVersionMismatch,
}

class ImageQualityMetrics {
  final int width;
  final int height;
  final double? meanLuminance;
  final double? laplacianVariance;
  final double? noiseScore;
  final bool resolutionSufficient;
  final bool thresholdsValidated;
  final bool fullAssessmentAvailable;

  const ImageQualityMetrics({
    required this.width,
    required this.height,
    required this.meanLuminance,
    required this.laplacianVariance,
    required this.noiseScore,
    required this.resolutionSufficient,
    required this.thresholdsValidated,
    required this.fullAssessmentAvailable,
  });

  Map<String, Object?> toJson() => {
        'width': width,
        'height': height,
        'mean_luminance': meanLuminance,
        'laplacian_variance': laplacianVariance,
        'noise_score': noiseScore,
        'resolution_sufficient': resolutionSufficient,
        'thresholds_validated': thresholdsValidated,
        'full_assessment_available': fullAssessmentAvailable,
      };
}

class DetectionResponse {
  final DetectionStatus status;
  final bool? isValidPlant;
  final ImageQualityMetrics? imageQuality;
  final double? plantDetectionConfidence;
  final String? cropName;
  final double? cropConfidence;
  final String? diseaseId;
  final String? diseaseName;
  final double? diseaseConfidence;
  final List<PredictionCandidate> topPredictions;
  final DetectionReason? rejectionReason;
  final bool requiresRecapture;
  final String? modelVersion;
  final int inferenceTimeMs;
  final ScanRecord? record;

  DetectionResponse({
    required this.status,
    required this.isValidPlant,
    required this.imageQuality,
    required this.plantDetectionConfidence,
    required this.cropName,
    required this.cropConfidence,
    required this.diseaseId,
    required this.diseaseName,
    required this.diseaseConfidence,
    required List<PredictionCandidate> topPredictions,
    required this.rejectionReason,
    required this.requiresRecapture,
    required this.modelVersion,
    required this.inferenceTimeMs,
    required this.record,
  }) : topPredictions = List.unmodifiable(topPredictions);

  bool get hasConfirmedDiagnosis =>
      status == DetectionStatus.diagnosed &&
      isValidPlant == true &&
      _isProbability(plantDetectionConfidence) &&
      cropName != null &&
      _isProbability(cropConfidence) &&
      diseaseId != null &&
      diseaseName != null &&
      _isProbability(diseaseConfidence) &&
      modelVersion?.trim().isNotEmpty == true &&
      record?.hasValidModelProvenance == true &&
      record?.modelVersion == modelVersion &&
      record?.diseaseId == diseaseId &&
      record?.crop?.name == cropName &&
      record?.confidence == diseaseConfidence;

  bool _isProbability(double? value) =>
      value != null && value.isFinite && value >= 0 && value <= 1;

  Map<String, Object?> toJson() => {
        'status': status.name,
        'is_valid_plant': isValidPlant,
        'image_quality': imageQuality?.toJson(),
        'plant_detection_confidence': plantDetectionConfidence,
        'crop_name': cropName,
        'crop_confidence': cropConfidence,
        'disease_id': diseaseId,
        'disease_name': diseaseName,
        'disease_confidence': diseaseConfidence,
        'top_predictions': topPredictions
            .map((candidate) => {
                  'disease_id': candidate.diseaseId,
                  'confidence': candidate.confidence,
                })
            .toList(),
        'rejection_reason': rejectionReason?.name,
        'requires_recapture': requiresRecapture,
        'model_version': modelVersion,
        'inference_time_ms': inferenceTimeMs,
      };
}

class _ImageInspection {
  final ImageQualityMetrics? quality;
  final DetectionReason? reason;

  const _ImageInspection({this.quality, this.reason});
}

/// Validates technical image properties and gates inference on required models.
///
/// The current app has no plant, leaf-localization, crop-identification, or
/// disease model assets. Therefore this service cannot produce a diagnosis.
class DiseaseDetectorService {
  static const int minimumSourceDimension = 224;
  static const int sampleSize = 64;

  static const String plantClassifierAsset =
      'assets/models/plant_nonplant_classifier.tflite';
  static const String leafDetectorAsset =
      'assets/models/plant_leaf_detector.tflite';
  static const String cropIdentifierAsset =
      'assets/models/crop_identifier.tflite';
  static const String diseaseClassifierAsset =
      'assets/models/crop_disease_model.tflite';

  static const double _minimumMeanLuminance = 18;
  static const double _maximumMeanLuminance = 242;
  static const double _minimumSharpnessVariance = 3;

  DiseaseDetectorService({
    PlantValidationService? plantValidationService,
    FaceImageValidationService? faceImageValidationService,
  })  : _plantValidationService =
            plantValidationService ?? PlantValidationService(),
        _faceImageValidationService =
            faceImageValidationService ?? FaceImageValidationService();

  final PlantValidationService _plantValidationService;
  final FaceImageValidationService _faceImageValidationService;

  void dispose() {
    _plantValidationService.dispose();
    unawaited(_faceImageValidationService.dispose());
  }

  Future<DetectionResponse> detect({
    Uint8List? imageBytes,
    String? imagePath,
  }) async {
    final stopwatch = Stopwatch()..start();
    if (imageBytes == null || imageBytes.isEmpty) {
      return _response(
        status: DetectionStatus.rejected,
        reason: DetectionReason.noImage,
        requiresRecapture: true,
        stopwatch: stopwatch,
      );
    }

    final inspection = await _inspectImage(imageBytes);
    if (inspection.reason != null) {
      return _response(
        status: DetectionStatus.rejected,
        reason: inspection.reason!,
        imageQuality: inspection.quality,
        requiresRecapture: true,
        stopwatch: stopwatch,
      );
    }

    if (imagePath == null || imagePath.trim().isEmpty) {
      return _response(
        status: DetectionStatus.inconclusive,
        reason: DetectionReason.faceDetectorUnavailable,
        requiresRecapture: false,
        stopwatch: stopwatch,
        imageQuality: inspection.quality,
      );
    }

    final faceResult =
        await _faceImageValidationService.validateFile(imagePath);
    if (faceResult.status == FaceImageValidationStatus.faceDetected) {
      return _response(
        status: DetectionStatus.rejected,
        reason: DetectionReason.faceDetected,
        requiresRecapture: true,
        stopwatch: stopwatch,
        imageQuality: inspection.quality,
        isValidPlant: false,
      );
    }
    if (faceResult.status != FaceImageValidationStatus.noFaceDetected) {
      return _response(
        status: DetectionStatus.inconclusive,
        reason: DetectionReason.faceDetectorUnavailable,
        requiresRecapture: false,
        stopwatch: stopwatch,
        imageQuality: inspection.quality,
      );
    }

    final plantResult = await _plantValidationService.validate(imageBytes);
    if (plantResult.status == PlantValidationStatus.nonPlant) {
      return _response(
        status: DetectionStatus.rejected,
        reason: DetectionReason.nonPlantImage,
        requiresRecapture: true,
        stopwatch: stopwatch,
        imageQuality: inspection.quality,
        isValidPlant: false,
        plantDetectionConfidence: plantResult.confidence,
      );
    }
    if (plantResult.status != PlantValidationStatus.plant) {
      return _response(
        status: DetectionStatus.inconclusive,
        reason: _plantValidationReason(plantResult),
        requiresRecapture: false,
        stopwatch: stopwatch,
        imageQuality: inspection.quality,
      );
    }

    final Set<String> assets;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      assets = manifest.listAssets().toSet();
    } on Exception {
      return _response(
        status: DetectionStatus.inconclusive,
        reason: DetectionReason.pipelineNotValidated,
        imageQuality: inspection.quality,
        requiresRecapture: false,
        stopwatch: stopwatch,
        isValidPlant: true,
        plantDetectionConfidence: plantResult.confidence,
      );
    }

    final missingModelReason = _firstMissingModelReason(assets);
    return _response(
      status: DetectionStatus.inconclusive,
      reason: missingModelReason ?? DetectionReason.pipelineNotValidated,
      imageQuality: inspection.quality,
      requiresRecapture: false,
      stopwatch: stopwatch,
      isValidPlant: true,
      plantDetectionConfidence: plantResult.confidence,
    );
  }

  DetectionReason _plantValidationReason(PlantValidationResult result) {
    switch (result.issue) {
      case PlantValidationIssue.modelMissing:
      case PlantValidationIssue.modelLoadFailed:
        return DetectionReason.plantClassifierUnavailable;
      case PlantValidationIssue.modelVersionMismatch:
        return DetectionReason.modelVersionMismatch;
      case PlantValidationIssue.lowConfidence:
        return DetectionReason.lowConfidence;
      case PlantValidationIssue.modelInferenceFailed:
      case PlantValidationIssue.invalidModelOutput:
      case null:
        return DetectionReason.pipelineNotValidated;
    }
  }

  Future<_ImageInspection> _inspectImage(Uint8List bytes) async {
    ui.Codec? codec;
    ui.Image? image;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      image = frame.image;
      final width = image.width;
      final height = image.height;

      if (width < minimumSourceDimension || height < minimumSourceDimension) {
        return _ImageInspection(
          quality: ImageQualityMetrics(
            width: width,
            height: height,
            meanLuminance: null,
            laplacianVariance: null,
            noiseScore: null,
            resolutionSufficient: false,
            thresholdsValidated: false,
            fullAssessmentAvailable: false,
          ),
          reason: DetectionReason.insufficientResolution,
        );
      }

      final imageData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (imageData == null) {
        return const _ImageInspection(reason: DetectionReason.invalidImage);
      }

      final rgba = imageData.buffer.asUint8List(
        imageData.offsetInBytes,
        imageData.lengthInBytes,
      );
      final luminance = _sampleLuminance(rgba, width, height);
      final meanLuminance =
          luminance.reduce((sum, value) => sum + value) / luminance.length;
      final sharpnessVariance = _laplacianVariance(luminance);
      final quality = ImageQualityMetrics(
        width: width,
        height: height,
        meanLuminance: meanLuminance,
        laplacianVariance: sharpnessVariance,
        noiseScore: null,
        resolutionSufficient: true,
        thresholdsValidated: false,
        fullAssessmentAvailable: false,
      );

      if (meanLuminance < _minimumMeanLuminance) {
        return _ImageInspection(
          quality: quality,
          reason: DetectionReason.tooDark,
        );
      }
      if (meanLuminance > _maximumMeanLuminance) {
        return _ImageInspection(
          quality: quality,
          reason: DetectionReason.overexposed,
        );
      }
      if (sharpnessVariance < _minimumSharpnessVariance) {
        return _ImageInspection(
          quality: quality,
          reason: DetectionReason.blurry,
        );
      }
      return _ImageInspection(quality: quality);
    } on Exception {
      return const _ImageInspection(reason: DetectionReason.invalidImage);
    } finally {
      image?.dispose();
      codec?.dispose();
    }
  }

  List<double> _sampleLuminance(Uint8List rgba, int width, int height) {
    final samples = List<double>.filled(sampleSize * sampleSize, 0);
    for (var y = 0; y < sampleSize; y++) {
      final sourceY =
          (y * height / sampleSize).floor().clamp(0, height - 1).toInt();
      for (var x = 0; x < sampleSize; x++) {
        final sourceX =
            (x * width / sampleSize).floor().clamp(0, width - 1).toInt();
        final offset = (sourceY * width + sourceX) * 4;
        samples[y * sampleSize + x] = 0.2126 * rgba[offset] +
            0.7152 * rgba[offset + 1] +
            0.0722 * rgba[offset + 2];
      }
    }
    return samples;
  }

  double _laplacianVariance(List<double> luminance) {
    var sum = 0.0;
    var sumOfSquares = 0.0;
    var count = 0;
    for (var y = 1; y < sampleSize - 1; y++) {
      for (var x = 1; x < sampleSize - 1; x++) {
        final index = y * sampleSize + x;
        final laplacian = 4 * luminance[index] -
            luminance[index - 1] -
            luminance[index + 1] -
            luminance[index - sampleSize] -
            luminance[index + sampleSize];
        sum += laplacian;
        sumOfSquares += laplacian * laplacian;
        count++;
      }
    }
    final mean = sum / count;
    return (sumOfSquares / count - mean * mean)
        .clamp(0, double.infinity)
        .toDouble();
  }

  DetectionReason? _firstMissingModelReason(Set<String> assets) {
    if (!assets.contains(plantClassifierAsset)) {
      return DetectionReason.plantClassifierUnavailable;
    }
    if (!assets.contains(leafDetectorAsset)) {
      return DetectionReason.leafDetectorUnavailable;
    }
    if (!assets.contains(cropIdentifierAsset)) {
      return DetectionReason.cropIdentifierUnavailable;
    }
    if (!assets.contains(diseaseClassifierAsset)) {
      return DetectionReason.diseaseClassifierUnavailable;
    }
    return null;
  }

  DetectionResponse _response({
    required DetectionStatus status,
    required DetectionReason reason,
    required bool requiresRecapture,
    required Stopwatch stopwatch,
    ImageQualityMetrics? imageQuality,
    bool? isValidPlant,
    double? plantDetectionConfidence,
  }) {
    stopwatch.stop();
    return DetectionResponse(
      status: status,
      isValidPlant: isValidPlant,
      imageQuality: imageQuality,
      plantDetectionConfidence: plantDetectionConfidence,
      cropName: null,
      cropConfidence: null,
      diseaseId: null,
      diseaseName: null,
      diseaseConfidence: null,
      topPredictions: const [],
      rejectionReason: reason,
      requiresRecapture: requiresRecapture,
      modelVersion: null,
      inferenceTimeMs: stopwatch.elapsedMilliseconds,
      record: null,
    );
  }
}
