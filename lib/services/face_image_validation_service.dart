import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

enum FaceImageValidationStatus { faceDetected, noFaceDetected, unavailable }

enum FaceImageValidationIssue { invalidImagePath, pluginUnavailable }

class FaceImageValidationResult {
  const FaceImageValidationResult({
    required this.status,
    this.faceCount = 0,
    this.issue,
  });

  const FaceImageValidationResult.unavailable(FaceImageValidationIssue issue)
      : this(
          status: FaceImageValidationStatus.unavailable,
          issue: issue,
        );

  final FaceImageValidationStatus status;
  final int faceCount;
  final FaceImageValidationIssue? issue;
}

abstract class FaceImageDetectorBackend {
  Future<FaceImageValidationResult> detectFile(String imagePath);

  Future<void> dispose() async {}
}

class MlKitFaceImageDetectorBackend implements FaceImageDetectorBackend {
  MlKitFaceImageDetectorBackend();

  FaceDetector? _detector;
  bool _disposed = false;

  @override
  Future<FaceImageValidationResult> detectFile(String imagePath) async {
    if (_disposed) {
      return const FaceImageValidationResult.unavailable(
        FaceImageValidationIssue.pluginUnavailable,
      );
    }
    if (imagePath.trim().isEmpty) {
      return const FaceImageValidationResult.unavailable(
        FaceImageValidationIssue.invalidImagePath,
      );
    }

    try {
      final detector = _detector ??= FaceDetector(
        options: FaceDetectorOptions(
          enableClassification: false,
          enableLandmarks: false,
          enableContours: false,
          enableTracking: false,
          performanceMode: FaceDetectorMode.accurate,
          minFaceSize: 0.05,
        ),
      );
      final faces =
          await detector.processImage(InputImage.fromFilePath(imagePath));
      return FaceImageValidationResult(
        status: faces.isEmpty
            ? FaceImageValidationStatus.noFaceDetected
            : FaceImageValidationStatus.faceDetected,
        faceCount: faces.length,
      );
    } on PlatformException catch (error, stackTrace) {
      _reportFailure(error, stackTrace);
      return const FaceImageValidationResult.unavailable(
        FaceImageValidationIssue.pluginUnavailable,
      );
    } on MissingPluginException catch (error, stackTrace) {
      _reportFailure(error, stackTrace);
      return const FaceImageValidationResult.unavailable(
        FaceImageValidationIssue.pluginUnavailable,
      );
    }
  }

  void _reportFailure(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'FasalShifa ML Kit face validation',
      ),
    );
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _detector?.close();
    _detector = null;
  }
}

class FaceImageValidationService {
  FaceImageValidationService({FaceImageDetectorBackend? backend})
      : _backend = backend ?? MlKitFaceImageDetectorBackend();

  final FaceImageDetectorBackend _backend;

  Future<FaceImageValidationResult> validateFile(String imagePath) =>
      _backend.detectFile(imagePath);

  Future<void> dispose() => _backend.dispose();
}
