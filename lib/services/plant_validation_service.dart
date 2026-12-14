import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'model_input_preprocessor.dart';

enum PlantValidationStatus { plant, nonPlant, inconclusive, unavailable }

enum PlantValidationIssue {
  modelMissing,
  modelLoadFailed,
  modelInferenceFailed,
  modelVersionMismatch,
  invalidModelOutput,
  lowConfidence,
}

class PlantValidationResult {
  const PlantValidationResult({
    required this.status,
    this.confidence,
    this.modelVersion,
    this.issue,
  });

  const PlantValidationResult.unavailable(PlantValidationIssue issue)
      : this(status: PlantValidationStatus.unavailable, issue: issue);

  final PlantValidationStatus status;
  final double? confidence;
  final String? modelVersion;
  final PlantValidationIssue? issue;
}

class TfliteModelLoadException implements Exception {
  const TfliteModelLoadException(this.message);

  final String message;

  @override
  String toString() => 'TfliteModelLoadException: $message';
}

class TfliteModelMissingException extends TfliteModelLoadException {
  const TfliteModelMissingException(super.message);
}

class TfliteModelInferenceException implements Exception {
  const TfliteModelInferenceException(this.message);

  final String message;

  @override
  String toString() => 'TfliteModelInferenceException: $message';
}

abstract class PlantClassifierBackend {
  const PlantClassifierBackend();

  Future<PlantValidationResult> classify(Uint8List imageBytes);

  void dispose() {}
}

class MissingPlantClassifierBackend extends PlantClassifierBackend {
  const MissingPlantClassifierBackend();

  @override
  Future<PlantValidationResult> classify(Uint8List imageBytes) async =>
      const PlantValidationResult.unavailable(
        PlantValidationIssue.modelMissing,
      );
}

class PlantValidationService {
  PlantValidationService({
    PlantClassifierBackend? backend,
    this.expectedModelVersion,
  }) : _backend = backend ?? MetadataDrivenPlantClassifierBackend();

  final PlantClassifierBackend _backend;
  final String? expectedModelVersion;

  Future<PlantValidationResult> validate(Uint8List imageBytes) async {
    late final PlantValidationResult result;
    try {
      result = await _backend.classify(imageBytes);
    } on TfliteModelMissingException {
      return const PlantValidationResult.unavailable(
        PlantValidationIssue.modelMissing,
      );
    } on TfliteModelLoadException {
      return const PlantValidationResult.unavailable(
        PlantValidationIssue.modelLoadFailed,
      );
    } on TfliteModelInferenceException {
      return const PlantValidationResult.unavailable(
        PlantValidationIssue.modelInferenceFailed,
      );
    }

    if (result.status == PlantValidationStatus.unavailable) return result;
    final confidence = result.confidence;
    final version = result.modelVersion?.trim();
    if (confidence == null ||
        !confidence.isFinite ||
        confidence < 0 ||
        confidence > 1 ||
        version == null ||
        version.isEmpty) {
      return const PlantValidationResult.unavailable(
        PlantValidationIssue.invalidModelOutput,
      );
    }
    if (expectedModelVersion != null && version != expectedModelVersion) {
      return const PlantValidationResult.unavailable(
        PlantValidationIssue.modelVersionMismatch,
      );
    }
    return result;
  }

  void dispose() => _backend.dispose();
}

typedef TfliteInterpreterLoader = Future<Interpreter> Function(
  String assetPath,
);

class TflitePlantClassifierBackend extends PlantClassifierBackend {
  TflitePlantClassifierBackend({
    required this.modelVersion,
    required this.nonPlantThreshold,
    required this.plantThreshold,
    TfliteInterpreterLoader? interpreterLoader,
    ModelInputPreprocessor? preprocessor,
  })  : _interpreterLoader = interpreterLoader ??
            ((assetPath) => Interpreter.fromAsset(assetPath)),
        _preprocessor = preprocessor ?? ModelInputPreprocessor() {
    if (modelVersion.trim().isEmpty) {
      throw ArgumentError.value(modelVersion, 'modelVersion');
    }
    if (!_isThreshold(nonPlantThreshold) || !_isThreshold(plantThreshold)) {
      throw ArgumentError(
          'Decision thresholds must be finite values >0.5 and <=1.');
    }
  }

  static const String modelAsset =
      'assets/models/plant_nonplant_classifier.tflite';
  static const List<int> inputShape = [1, 224, 224, 3];
  static const List<int> outputShape = [1, 2];

  final String modelVersion;
  final double nonPlantThreshold;
  final double plantThreshold;
  final TfliteInterpreterLoader _interpreterLoader;
  final ModelInputPreprocessor _preprocessor;
  Interpreter? _interpreter;
  Future<Interpreter>? _loading;
  bool _disposed = false;

  static bool _isThreshold(double value) =>
      value.isFinite && value > 0.5 && value <= 1;

  Future<Interpreter> _getInterpreter() async {
    if (_disposed) {
      throw const TfliteModelLoadException('Backend has been disposed.');
    }
    final interpreter = _interpreter;
    if (interpreter != null) {
      return interpreter;
    }

    // Share one initialization attempt between concurrent callers, but allow
    // a later scan to retry if a transient model/platform load failure occurs.
    final loading = _loading ??= _loadInterpreter();
    try {
      return await loading;
    } catch (_) {
      if (identical(_loading, loading)) {
        _loading = null;
      }
      rethrow;
    }
  }

  Future<Interpreter> _loadInterpreter() async {
    late final Interpreter interpreter;
    try {
      interpreter = await _interpreterLoader(modelAsset);
    } on FlutterError catch (error) {
      throw TfliteModelLoadException(error.message);
    } on ArgumentError catch (error) {
      throw TfliteModelLoadException(
          error.message?.toString() ?? 'Invalid model.');
    } on StateError catch (error) {
      throw TfliteModelLoadException(error.message);
    } on Exception catch (error) {
      throw TfliteModelLoadException('Could not load model: $error');
    }

    if (_disposed) {
      interpreter.close();
      throw const TfliteModelLoadException('Backend has been disposed.');
    }
    try {
      _validateTensorContract(interpreter);
    } on TfliteModelLoadException {
      interpreter.close();
      rethrow;
    } on ArgumentError catch (error) {
      interpreter.close();
      throw TfliteModelLoadException(
        'Could not inspect model tensors: ${error.message}',
      );
    } on StateError catch (error) {
      interpreter.close();
      throw TfliteModelLoadException(
        'Could not inspect model tensors: ${error.message}',
      );
    } on Exception catch (error) {
      interpreter.close();
      throw TfliteModelLoadException(
        'Could not inspect model tensors: $error',
      );
    }
    _interpreter = interpreter;
    return interpreter;
  }

  void _validateTensorContract(Interpreter interpreter) {
    if (interpreter.getInputTensors().length != 1 ||
        interpreter.getOutputTensors().length != 1) {
      throw const TfliteModelLoadException(
        'Expected one input tensor and one output tensor.',
      );
    }
    final input = interpreter.getInputTensor(0);
    final output = interpreter.getOutputTensor(0);
    if (!_sameShape(input.shape, inputShape) ||
        input.type != TensorType.float32) {
      throw const TfliteModelLoadException(
        'Plant model input must be float32 [1,224,224,3].',
      );
    }
    if (!_sameShape(output.shape, outputShape) ||
        output.type != TensorType.float32) {
      throw const TfliteModelLoadException(
        'Plant model output must be float32 [1,2].',
      );
    }
  }

  bool _sameShape(List<int> actual, List<int> expected) {
    if (actual.length != expected.length) return false;
    for (var index = 0; index < actual.length; index++) {
      if (actual[index] != expected[index]) return false;
    }
    return true;
  }

  @override
  Future<PlantValidationResult> classify(Uint8List imageBytes) async {
    final interpreter = await _getInterpreter();
    try {
      final input = await _preprocessor.preprocess(imageBytes);
      final inputBytes = input.buffer.asUint8List(
        input.offsetInBytes,
        input.lengthInBytes,
      );
      interpreter.getInputTensor(0).data = inputBytes;
      interpreter.invoke();

      final outputBytes = interpreter.getOutputTensor(0).data;
      final outputView = ByteData.sublistView(outputBytes);
      final notPlantScore = outputView.getFloat32(0, Endian.little);
      final plantScore = outputView.getFloat32(4, Endian.little);
      if (!_isProbability(notPlantScore) || !_isProbability(plantScore)) {
        throw const TfliteModelInferenceException(
          'Plant model returned an invalid probability.',
        );
      }
      if ((notPlantScore + plantScore - 1).abs() > 0.02) {
        throw const TfliteModelInferenceException(
          'Plant model outputs are not a normalized probability pair.',
        );
      }

      if (notPlantScore >= nonPlantThreshold) {
        return PlantValidationResult(
          status: PlantValidationStatus.nonPlant,
          confidence: notPlantScore,
          modelVersion: modelVersion,
        );
      }
      if (plantScore >= plantThreshold) {
        return PlantValidationResult(
          status: PlantValidationStatus.plant,
          confidence: plantScore,
          modelVersion: modelVersion,
        );
      }
      return PlantValidationResult(
        status: PlantValidationStatus.inconclusive,
        confidence: plantScore,
        modelVersion: modelVersion,
        issue: PlantValidationIssue.lowConfidence,
      );
    } on TfliteModelInferenceException {
      rethrow;
    } on FormatException catch (error) {
      throw TfliteModelInferenceException(error.message);
    } on ArgumentError catch (error) {
      throw TfliteModelInferenceException(
        error.message?.toString() ?? 'Invalid model input.',
      );
    } on StateError catch (error) {
      throw TfliteModelInferenceException(error.message);
    } on Exception catch (error) {
      throw TfliteModelInferenceException('Model inference failed: $error');
    }
  }

  bool _isProbability(double value) =>
      value.isFinite && value >= 0 && value <= 1;

  @override
  void dispose() {
    _disposed = true;
    _interpreter?.close();
    _interpreter = null;
  }
}


/// Loads a plant/non-plant model only when its sidecar metadata explicitly
/// marks it as validated for application screening. Training artifacts remain
/// unavailable to the app until their metadata is reviewed and promoted.
class MetadataDrivenPlantClassifierBackend extends PlantClassifierBackend {
  MetadataDrivenPlantClassifierBackend({
    this.metadataAsset = 'assets/models/model_contract.json',
    TfliteInterpreterLoader? interpreterLoader,
    ModelInputPreprocessor? preprocessor,
  })  : _interpreterLoader = interpreterLoader,
        _preprocessor = preprocessor;

  final String metadataAsset;
  final TfliteInterpreterLoader? _interpreterLoader;
  final ModelInputPreprocessor? _preprocessor;

  TflitePlantClassifierBackend? _delegate;
  Future<TflitePlantClassifierBackend>? _loading;
  bool _disposed = false;

  Future<TflitePlantClassifierBackend> _load() async {
    if (_disposed) {
      throw const TfliteModelLoadException('Backend has been disposed.');
    }
    try {
      final raw = await rootBundle.loadString(metadataAsset);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const TfliteModelLoadException(
          'Plant model metadata must be a JSON object.',
        );
      }

      final plantClassifier = decoded['plant_classifier'];
      final deploymentStatus = decoded['deployment_status'];
      if (deploymentStatus == 'not_available') {
        throw const TfliteModelMissingException(
          'No approved plant model is available in this build.',
        );
      }
      final modelVersion = plantClassifier is Map
          ? plantClassifier['version']
          : null;
      final labels = plantClassifier is Map
          ? plantClassifier['output_labels']
          : null;
      final input = decoded['input'];
      final thresholds = plantClassifier is Map
          ? plantClassifier['decision_thresholds']
          : null;

      if (modelVersion is! String || modelVersion.trim().isEmpty) {
        throw const TfliteModelLoadException(
          'Plant model metadata has no model_version.',
        );
      }
      if (deploymentStatus != 'validated_for_in_app_screening') {
        throw const TfliteModelLoadException(
          'Plant model is not approved for in-app screening.',
        );
      }
      if (labels is! List ||
          labels.length != 2 ||
          labels[0] != 'non_plant' ||
          labels[1] != 'plant') {
        throw const TfliteModelLoadException(
          'Plant model labels must be [non_plant, plant].',
        );
      }
      if (input is! Map ||
          input['shape'].toString() != '[1, 224, 224, 3]' ||
          input['dtype'] != 'float32' ||
          input['normalization'] != 'pixel / 127.5 - 1.0') {
        throw const TfliteModelLoadException(
          'Plant model input metadata does not match the app contract.',
        );
      }
      if (thresholds is! Map ||
          thresholds['non_plant'] is! num ||
          thresholds['plant'] is! num) {
        throw const TfliteModelLoadException(
          'Calibrated plant decision thresholds are missing.',
        );
      }

      return TflitePlantClassifierBackend(
        modelVersion: modelVersion,
        nonPlantThreshold: (thresholds['non_plant'] as num).toDouble(),
        plantThreshold: (thresholds['plant'] as num).toDouble(),
        interpreterLoader: _interpreterLoader,
        preprocessor: _preprocessor,
      );
    } on TfliteModelLoadException {
      rethrow;
    } on FlutterError catch (error) {
      throw TfliteModelMissingException(
        'Plant model metadata is unavailable: ${error.message}',
      );
    } on FormatException catch (error) {
      throw TfliteModelLoadException(
        'Plant model metadata is invalid JSON: ${error.message}',
      );
    } on Exception catch (error) {
      throw TfliteModelLoadException(
        'Could not load plant model metadata: $error',
      );
    }
  }

  Future<TflitePlantClassifierBackend> _getDelegate() async {
    if (_disposed) {
      throw const TfliteModelLoadException('Backend has been disposed.');
    }
    final existing = _delegate;
    if (existing != null) return existing;

    // Metadata failures must not poison the cached Future permanently. This
    // keeps retry behavior consistent with the underlying TFLite backend.
    final loading = _loading ??= _load().then((delegate) {
      if (_disposed) {
        delegate.dispose();
        throw const TfliteModelLoadException('Backend has been disposed.');
      }
      _delegate = delegate;
      return delegate;
    });
    try {
      return await loading;
    } catch (_) {
      if (identical(_loading, loading)) {
        _loading = null;
      }
      rethrow;
    }
  }

  @override
  Future<PlantValidationResult> classify(Uint8List imageBytes) async {
    final delegate = await _getDelegate();
    return delegate.classify(imageBytes);
  }

  @override
  void dispose() {
    _disposed = true;
    _delegate?.dispose();
    _delegate = null;
  }
}
