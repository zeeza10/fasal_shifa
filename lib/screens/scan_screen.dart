import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';
import '../services/disease_detector_service.dart';
import '../services/model_capability_registry.dart';
import '../widgets/brand_header.dart';
import '../widgets/crop_selector_grid.dart';
import 'result_screen.dart';

enum _ScanLeafState {
  noImage,
  validating,
  plantValidated,
  faceRejected,
  nonPlantRejected,
  poorQuality,
  validationUnavailable,
  uncertain,
  diagnosisInProgress,
}

class ScanScreen extends StatefulWidget {
  final AppState appState;
  final CropType? initialCrop;
  final ImagePicker? imagePicker;
  final DiseaseDetectorService? detector;

  const ScanScreen({
    super.key,
    required this.appState,
    this.initialCrop,
    this.imagePicker,
    this.detector,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final ImagePicker _picker = widget.imagePicker ?? ImagePicker();
  late final DiseaseDetectorService _detector =
      widget.detector ?? DiseaseDetectorService();

  late CropType _selectedCrop;
  Uint8List? _imageBytes;
  String? _imagePath;
  DetectionReason? _scanReason;
  _ScanLeafState _scanState = _ScanLeafState.noImage;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _selectedCrop = widget.initialCrop ?? CropType.cotton;
  }

  @override
  void dispose() {
    _detector.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ScanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCrop != null &&
        widget.initialCrop != oldWidget.initialCrop) {
      _selectedCrop = widget.initialCrop!;
      _imageBytes = null;
      _imagePath = null;
      _scanReason = null;
      _scanState = _ScanLeafState.noImage;
    }
  }

  Future<void> _chooseCamera() async {
    final camera = await showModalBottomSheet<CameraDevice>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final strings = AppStrings(isUrdu: widget.appState.isUrdu);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    strings.cameraChoiceTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_rear_outlined),
                  title: Text(strings.rearCameraLabel),
                  onTap: () => Navigator.pop(context, CameraDevice.rear),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_front_outlined),
                  title: Text(strings.frontCameraLabel),
                  onTap: () => Navigator.pop(context, CameraDevice.front),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (camera == null || !mounted) return;
    await _pickImage(ImageSource.camera, preferredCameraDevice: camera);
  }

  Future<void> _pickImage(
    ImageSource source, {
    CameraDevice preferredCameraDevice = CameraDevice.rear,
  }) async {
    if (_busy) return;
    try {
      final file = await _picker.pickImage(
        source: source,
        preferredCameraDevice: preferredCameraDevice,
        maxWidth: 1024,
        imageQuality: 90,
      );
      if (file == null) return;
      if (!mounted) return;
      setState(() {
        _busy = true;
        _imageBytes = null;
        _imagePath = null;
        _scanReason = null;
        _scanState = _ScanLeafState.validating;
      });
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final validation = await _detector.detect(
        imageBytes: bytes,
        imagePath: file.path,
      );
      if (!mounted) return;
      setState(() {
        _scanReason = validation.rejectionReason;
        if (validation.rejectionReason == DetectionReason.faceDetected) {
          _imageBytes = null;
          _imagePath = null;
          _scanState = _ScanLeafState.faceRejected;
        } else if (validation.status == DetectionStatus.rejected) {
          _imageBytes = null;
          _imagePath = null;
          _scanState = _isPhotoQualityFailure(validation.rejectionReason)
              ? _ScanLeafState.poorQuality
              : _ScanLeafState.nonPlantRejected;
        } else if (validation.isValidPlant == true) {
          _imageBytes = bytes;
          _imagePath = file.path;
          _scanState = _ScanLeafState.plantValidated;
        } else {
          _imageBytes = null;
          _imagePath = null;
          _scanState = validation.rejectionReason == DetectionReason.lowConfidence
              ? _ScanLeafState.uncertain
              : _ScanLeafState.validationUnavailable;
        }
      });
    } on PlatformException catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'FasalShifa image picker',
        ),
      );
      if (!mounted) return;
      setState(() {
        _imageBytes = null;
        _imagePath = null;
        _scanReason = null;
        _scanState = _ScanLeafState.noImage;
      });
      _showDetectionError(
        AppStrings(isUrdu: widget.appState.isUrdu).imagePickerUnavailableMessage,
      );
    } on FileSystemException catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'FasalShifa image picker',
        ),
      );
      if (!mounted) return;
      setState(() {
        _imageBytes = null;
        _imagePath = null;
        _scanReason = DetectionReason.invalidImage;
        _scanState = _ScanLeafState.poorQuality;
      });
      _showDetectionError(
        AppStrings(isUrdu: widget.appState.isUrdu).imageReadFailedMessage,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runDiagnosis() async {
    if (_busy ||
        _imageBytes == null ||
        _imagePath == null ||
        _scanState != _ScanLeafState.plantValidated ||
        !ModelCapabilityRegistry.canDiagnoseCrop(_selectedCrop)) {
      return;
    }
    setState(() {
      _busy = true;
      _scanState = _ScanLeafState.diagnosisInProgress;
    });

    final strings = AppStrings(isUrdu: widget.appState.isUrdu);
    try {
      final output = await _detector.detect(
        imageBytes: _imageBytes,
        imagePath: _imagePath,
      );
      if (!output.hasConfirmedDiagnosis || output.record == null) {
        if (mounted) {
          setState(() {
            _scanReason = output.rejectionReason;
            _scanState = output.rejectionReason == DetectionReason.lowConfidence ||
                    output.rejectionReason == DetectionReason.cropUncertain
                ? _ScanLeafState.uncertain
                : _ScanLeafState.validationUnavailable;
          });
        }
        _showDetectionError(
          strings.detectionReasonMessage(
            output.rejectionReason?.name ?? 'pipelineNotValidated',
          ),
        );
        return;
      }

      final record = output.record!;
      await widget.appState.addScanRecord(record);

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(
            appState: widget.appState,
            record: record,
            inferenceMs: output.inferenceTimeMs,
            engineMode: record.modelVersion!,
            previewBytes: _imageBytes,
          ),
        ),
      );
    } on ArgumentError catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'FasalShifa diagnosis gate',
        ),
      );
      if (mounted) {
        setState(() => _scanState = _ScanLeafState.validationUnavailable);
        _showDetectionError(strings.modelUnavailableMessage);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _isPhotoQualityFailure(DetectionReason? reason) => {
        DetectionReason.invalidImage,
        DetectionReason.insufficientResolution,
        DetectionReason.tooDark,
        DetectionReason.overexposed,
        DetectionReason.blurry,
      }.contains(reason);

  String _scanStatusMessage(AppStrings strings) {
    switch (_scanState) {
      case _ScanLeafState.noImage:
        return strings.noImageSelected;
      case _ScanLeafState.validating:
        return strings.imageValidationInProgress;
      case _ScanLeafState.plantValidated:
        return strings.validPlantImageMessage;
      case _ScanLeafState.faceRejected:
        return strings.faceRejectedMessage;
      case _ScanLeafState.nonPlantRejected:
        return strings.detectionReasonMessage(
          _scanReason?.name ?? DetectionReason.nonPlantImage.name,
        );
      case _ScanLeafState.poorQuality:
        return strings.detectionReasonMessage(
          _scanReason?.name ?? DetectionReason.invalidImage.name,
        );
      case _ScanLeafState.validationUnavailable:
        return strings.detectionReasonMessage(
          _scanReason?.name ?? DetectionReason.plantClassifierUnavailable.name,
        );
      case _ScanLeafState.uncertain:
        return strings.uncertainDiagnosisMessage;
      case _ScanLeafState.diagnosisInProgress:
        return strings.diagnosisInProgressMessage;
    }
  }

  void _showDetectionError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.harvestOrange,
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);
    final canDiagnoseSelectedCrop =
        ModelCapabilityRegistry.canDiagnoseCrop(_selectedCrop);
    final canStartDiagnosis = canDiagnoseSelectedCrop &&
        _scanState == _ScanLeafState.plantValidated &&
        !_busy;

    return Column(
      children: [
        BrandHeader(appState: widget.appState, titleOverride: s.navScan),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Text(
                s.step1SelectCrop,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              CropSelectorGrid(
                selectedCrop: _selectedCrop,
                isUrdu: isUrdu,
                onSelect: (crop) {
                  setState(() {
                    _selectedCrop = crop;
                    _imageBytes = null;
                    _imagePath = null;
                    _scanReason = null;
                    _scanState = _ScanLeafState.noImage;
                  });
                },
              ),
              if (!canDiagnoseSelectedCrop) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.softYellow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.amberGold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.darkAmber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.scanCapabilityNotice,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                s.step2CaptureLeaf,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),

              // Image Preview or Helpful Framing Box
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primaryGreen.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _imageBytes != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(_imageBytes!, fit: BoxFit.cover),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                icon: const Icon(Icons.close,
                                    color: Colors.white),
                                onPressed: () => setState(() {
                                  _imageBytes = null;
                                  _imagePath = null;
                                  _scanReason = null;
                                  _scanState = _ScanLeafState.noImage;
                                }),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: AppColors.softYellow,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.center_focus_strong_rounded,
                                  size: 36,
                                  color: AppColors.harvestOrange,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _scanState == _ScanLeafState.validating
                                    ? s.imageValidationInProgress
                                    : s.capturePhotoPrompt,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepForest,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _scanState == _ScanLeafState.faceRejected ||
                          _scanState == _ScanLeafState.nonPlantRejected ||
                          _scanState == _ScanLeafState.poorQuality
                      ? AppColors.softRed
                      : AppColors.softYellow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _scanState == _ScanLeafState.faceRejected ||
                            _scanState == _ScanLeafState.nonPlantRejected ||
                            _scanState == _ScanLeafState.poorQuality
                        ? AppColors.alertRed.withValues(alpha: 0.5)
                        : AppColors.amberGold.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  _scanStatusMessage(s),
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _busy ? null : _chooseCamera,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.harvestOrange,
                      ),
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: Text(s.cameraBtn),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                      ),
                      icon: const Icon(Icons.photo_library_rounded),
                      label: Text(s.galleryBtn),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tips banner (Yellow highlight)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softYellow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.amberGold.withValues(alpha: 0.6)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb_rounded,
                            color: AppColors.darkAmber, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          s.photoTipsTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkAmber,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.photoTipsBody,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Disease diagnosis remains unavailable until validated models exist.
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: canStartDiagnosis ? _runDiagnosis : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.sunYellow,
                          ),
                        )
                      : Icon(
                          canStartDiagnosis
                              ? Icons.biotech_rounded
                              : Icons.lock_outline_rounded,
                          color: AppColors.sunYellow,
                        ),
                  label: Text(
                    _busy
                        ? _scanState == _ScanLeafState.validating
                            ? s.imageValidationInProgress
                            : s.diagnosisInProgressMessage
                        : canDiagnoseSelectedCrop
                            ? s.diagnosisActionLabel
                            : s.diagnosisUnavailableLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
