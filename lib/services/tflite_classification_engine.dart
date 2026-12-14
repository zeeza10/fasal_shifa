import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'model_input_preprocessor.dart';

class TfliteClassificationCandidate {
  const TfliteClassificationCandidate({
    required this.label,
    required this.confidence,
  });

  final String label;
  final double confidence;
}

class TfliteClassificationResult {
  const TfliteClassificationResult({
    required this.modelVersion,
    required this.candidates,
    required this.accepted,
  });

  final String modelVersion;
  final List<TfliteClassificationCandidate> candidates;
  final bool accepted;

  TfliteClassificationCandidate? get best =>
      candidates.isEmpty ? null : candidates.first;
}

class TfliteClassificationException implements Exception {
  const TfliteClassificationException(this.message);
  final String message;

  @override
  String toString() => 'TfliteClassificationException: $message';
}

/// Metadata-gated inference for crop and disease classifiers.
///
/// This engine deliberately refuses research-only, missing, or uncalibrated
/// artifacts. It shares the app's 224x224 RGB float32 preprocessing contract.
class TfliteClassificationEngine {
  TfliteClassificationEngine({
    required this.modelContractAsset,
    required this.modelSection,
    ModelInputPreprocessor? preprocessor,
    TfliteInterpreterLoader? interpreterLoader,
  })  : _preprocessor = preprocessor ?? ModelInputPreprocessor(),
        _interpreterLoader =
            interpreterLoader ?? ((asset) => Interpreter.fromAsset(asset));

  final String modelContractAsset;
  final String modelSection;
  final ModelInputPreprocessor _preprocessor;
  final TfliteInterpreterLoader _interpreterLoader;

  Interpreter? _interpreter;
  Future<void>? _loading;
  List<String>? _labels;
  String? _modelVersion;
  double? _minimumConfidence;
  bool _disposed = false;

  Future<void> _ensureLoaded() async {
    if (_disposed) {
      throw const TfliteClassificationException('Engine has been disposed.');
    }
    if (_interpreter != null) return;

    // Share one in-flight load between concurrent callers. If loading fails,
    // clear the failed future so a later scan can retry after a transient
    // asset or platform error instead of being permanently stuck.
    final loading = _loading ??= _load();
    try {
      await loading;
    } catch (_) {
      if (identical(_loading, loading)) {
        _loading = null;
      }
      rethrow;
    }
  }

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString(modelContractAsset);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const TfliteClassificationException(
          'Model contract must be a JSON object.',
        );
      }
      if (decoded['deployment_status'] !=
          'validated_for_in_app_screening') {
        throw const TfliteClassificationException(
          'Model contract is not approved for in-app inference.',
        );
      }
      final input = decoded['input'];
      if (input is! Map ||
          input['shape'].toString() != '[1, 224, 224, 3]' ||
          input['dtype'] != 'float32' ||
          input['color_order'] != 'RGB' ||
          input['normalization_formula'] != 'pixel / 127.5 - 1.0') {
        throw const TfliteClassificationException(
          'Model input contract does not match app preprocessing.',
        );
      }
      final section = decoded[modelSection];
      if (section is! Map) {
        throw TfliteClassificationException(
          'Model section "$modelSection" is missing.',
        );
      }
      final asset = section['asset'];
      final version = section['version'];
      final threshold = section['minimum_confidence'];
      if (asset is! String || asset.trim().isEmpty ||
          version is! String || version.trim().isEmpty) {
        throw TfliteClassificationException(
          'Model asset or version is missing for "$modelSection".',
        );
      }
      if (threshold is! num ||
          !threshold.isFinite ||
          threshold <= 0.5 ||
          threshold > 1) {
        throw const TfliteClassificationException(
          'A calibrated minimum_confidence (>0.5 and <=1) is required.',
        );
      }

      final labelsValue = section['output_labels'];
      List<String> labels;
      if (labelsValue is List &&
          labelsValue.isNotEmpty &&
          labelsValue.every((value) => value is String && value.isNotEmpty)) {
        labels = labelsValue.cast<String>();
      } else {
        final labelsAsset = section['labels'];
        if (labelsAsset is! String || labelsAsset.trim().isEmpty) {
          throw TfliteClassificationException(
            'Output labels are missing for "$modelSection".',
          );
        }
        final labelText = await rootBundle.loadString(labelsAsset);
        labels = labelText
            .split(RegExp(r'\r?\n'))
            .map((label) => label.trim())
            .where((label) => label.isNotEmpty)
            .toList(growable: false);
      }
      if (labels.isEmpty || labels.toSet().length != labels.length) {
        throw TfliteClassificationException(
          'Output labels must be non-empty and unique for "$modelSection".',
        );
      }

      final interpreter = await _interpreterLoader(asset);
      try {
        final inputs = interpreter.getInputTensors();
        final outputs = interpreter.getOutputTensors();
        if (inputs.length != 1 || outputs.length != 1) {
          throw const TfliteClassificationException(
            'Expected exactly one input and one output tensor.',
          );
        }
        final inputTensor = inputs.first;
        final outputTensor = outputs.first;
        if (inputTensor.type != TensorType.float32 ||
            inputTensor.shape.toString() != '[1, 224, 224, 3]') {
          throw const TfliteClassificationException(
            'Input tensor must be float32 [1,224,224,3].',
          );
        }
        if (outputTensor.type != TensorType.float32 ||
            outputTensor.shape.toString() != '[1, ${labels.length}]') {
          throw TfliteClassificationException(
            'Output tensor must be float32 [1,${labels.length}].',
          );
        }
      } catch (_) {
        interpreter.close();
        rethrow;
      }

      if (_disposed) {
        interpreter.close();
        throw const TfliteClassificationException('Engine was disposed.');
      }
      _labels = labels;
      _modelVersion = version;
      _minimumConfidence = threshold.toDouble();
      _interpreter = interpreter;
    } on TfliteClassificationException {
      rethrow;
    } on FlutterError catch (error) {
      throw TfliteClassificationException(
        'Model contract or asset is unavailable: ${error.message}',
      );
    } on FormatException catch (error) {
      throw TfliteClassificationException(
        'Model contract is invalid: ${error.message}',
      );
    } on Exception catch (error) {
      throw TfliteClassificationException('Could not load model: $error');
    }
  }

  Future<TfliteClassificationResult> classify(
    Uint8List imageBytes, {
    int topK = 3,
  }) async {
    if (imageBytes.isEmpty) {
      throw const TfliteClassificationException('Image bytes are empty.');
    }
    if (topK < 1) {
      throw ArgumentError.value(topK, 'topK', 'Must be at least 1.');
    }
    await _ensureLoaded();
    final interpreter = _interpreter!;
    final labels = _labels!;
    try {
      final input = await _preprocessor.preprocess(imageBytes);
      final inputBytes = input.buffer.asUint8List(
        input.offsetInBytes,
        input.lengthInBytes,
      );
      interpreter.getInputTensor(0).data = inputBytes;
      interpreter.invoke();

      final outputBytes = interpreter.getOutputTensor(0).data;
      if (outputBytes.lengthInBytes != labels.length * 4) {
        throw const TfliteClassificationException(
          'Model output byte length does not match its labels.',
        );
      }
      final output = ByteData.sublistView(outputBytes);
      final candidates = <TfliteClassificationCandidate>[];
      var total = 0.0;
      for (var index = 0; index < labels.length; index++) {
        final score = output.getFloat32(index * 4, Endian.little);
        if (!score.isFinite || score < 0 || score > 1) {
          throw const TfliteClassificationException(
            'Model returned an invalid probability.',
          );
        }
        total += score;
        candidates.add(TfliteClassificationCandidate(
          label: labels[index],
          confidence: score,
        ));
      }
      if ((total - 1).abs() > 0.02) {
        throw const TfliteClassificationException(
          'Model outputs are not a normalized probability distribution.',
        );
      }
      candidates.sort((a, b) => b.confidence.compareTo(a.confidence));
      final ranked = List<TfliteClassificationCandidate>.unmodifiable(
        candidates.take(topK),
      );
      return TfliteClassificationResult(
        modelVersion: _modelVersion!,
        candidates: ranked,
        accepted: ranked.first.confidence >= _minimumConfidence!,
      );
    } on TfliteClassificationException {
      rethrow;
    } on Exception catch (error) {
      throw TfliteClassificationException('Inference failed: $error');
    }
  }

  void dispose() {
    _disposed = true;
    _interpreter?.close();
    _interpreter = null;
  }
}

typedef TfliteInterpreterLoader = Future<Interpreter> Function(String assetPath);
