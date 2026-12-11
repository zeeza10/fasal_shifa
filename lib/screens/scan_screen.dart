import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';
import '../services/disease_detector_service.dart';
import '../widgets/brand_header.dart';
import '../widgets/crop_selector_grid.dart';
import '../widgets/severity_badge.dart';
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
  String? _imagePath;
  String? _selectedDemoDiseaseId;
  bool _analyzing = false;

  @override
  void initState() {
    super.initState();
    _selectedCrop = widget.initialCrop ?? CropType.cotton;
  }

  @override
  void didUpdateWidget(covariant ScanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCrop != null &&
        widget.initialCrop != oldWidget.initialCrop) {
      _selectedCrop = widget.initialCrop!;
      _selectedDemoDiseaseId = null;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 90,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imagePath = file.path;
        _selectedDemoDiseaseId = null;
      });
    } catch (_) {
      if (!mounted) return;
      final isUrdu = widget.appState.isUrdu;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.harvestOrange,
          content: Text(
            isUrdu
                ? 'کیمرہ دستیاب نہیں؛ آپ نیچے نمونہ پتے منتخب کر کے ٹیسٹ کر سکتے ہیں'
                : 'Camera/gallery unavailable on this device—use Quick Test Samples below!',
          ),
        ),
      );
    }
  }

  Future<void> _runDiagnosis() async {
    if (_analyzing) return;
    setState(() => _analyzing = true);

    final output = await _detector.detect(
      crop: _selectedCrop,
      imageBytes: _imageBytes,
      imagePath: _imagePath,
      demoDiseaseId: _selectedDemoDiseaseId,
      sourceLabel: _selectedDemoDiseaseId != null
          ? 'Demo Sample'
          : (_imageBytes != null ? 'Leaf Photo' : 'Quick Scan'),
    );

    await widget.appState.addScanRecord(output.record);

    if (!mounted) return;
    setState(() => _analyzing = false);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          appState: widget.appState,
          record: output.record,
          inferenceMs: output.inferenceMs,
          engineMode: output.engineMode,
          previewBytes: _imageBytes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);
    final cropDiseases = DiseaseKnowledgeBase.byCrop(_selectedCrop);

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
                    _selectedDemoDiseaseId = null;
                  });
                },
              ),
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
                                _selectedDemoDiseaseId != null
                                    ? DiseaseKnowledgeBase.getById(
                                            _selectedDemoDiseaseId!)
                                        .name(isUrdu: isUrdu)
                                    : (isUrdu
                                        ? 'کیمرہ یا گیلری سے پتے کی تصویر منتخب کریں'
                                        : 'Capture a clear leaf photo or pick a test sample'),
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

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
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

              // Quick Test Samples (for immediate testing & professor demo)
              Text(
                s.demoSamplesTitle,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: cropDiseases.map((disease) {
                  final active = _selectedDemoDiseaseId == disease.id;
                  return ChoiceChip(
                    selected: active,
                    selectedColor: disease.severity.softBackground,
                    side: BorderSide(
                      color: active
                          ? disease.severity.color
                          : AppColors.borderLight,
                    ),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          disease.severity.icon,
                          size: 16,
                          color: disease.severity.color,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          disease.name(isUrdu: isUrdu),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? disease.severity.textOnSoft
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedDemoDiseaseId = disease.id;
                        _imageBytes = null;
                        _imagePath = null;
                      });
                    },
                  );
                }).toList(),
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
