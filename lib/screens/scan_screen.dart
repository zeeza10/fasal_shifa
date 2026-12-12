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

class ScanScreen extends StatefulWidget {
  final AppState appState;
  final CropType? initialCrop;

  const ScanScreen({
    super.key,
    required this.appState,
    this.initialCrop,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final DiseaseDetectorService _detector = DiseaseDetectorService();

  late CropType _selectedCrop;
  Uint8List? _imageBytes;
  bool _analyzing = false;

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
    try {
      final file = await _picker.pickImage(
        source: source,
        preferredCameraDevice: preferredCameraDevice,
        maxWidth: 1024,
        imageQuality: 90,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() {
        _imageBytes = bytes;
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
      _showDetectionError(AppStrings(isUrdu: widget.appState.isUrdu)
          .imagePickerUnavailableMessage);
    } on FileSystemException catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'FasalShifa image picker',
        ),
      );
      if (!mounted) return;
      _showDetectionError(
          AppStrings(isUrdu: widget.appState.isUrdu).imageReadFailedMessage);
    }
  }

  Future<void> _runDiagnosis() async {
    if (_analyzing) return;
    setState(() => _analyzing = true);

    final strings = AppStrings(isUrdu: widget.appState.isUrdu);
    try {
      final output = await _detector.detect(imageBytes: _imageBytes);
      if (!output.hasConfirmedDiagnosis || output.record == null) {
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
    } finally {
      if (mounted) setState(() => _analyzing = false);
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
                                s.capturePhotoPrompt,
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
                  color: AppColors.softYellow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.amberGold.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  s.modelUnavailableMessage,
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
                      onPressed: _chooseCamera,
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
                      onPressed: () => _pickImage(ImageSource.gallery),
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

              // Primary Analyze Button
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _analyzing ? null : _runDiagnosis,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepForest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _analyzing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.sunYellow,
                          ),
                        )
                      : const Icon(Icons.biotech_rounded,
                          color: AppColors.sunYellow),
                  label: Text(
                    _analyzing ? s.analyzingMsg : s.analyzeBtn,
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
