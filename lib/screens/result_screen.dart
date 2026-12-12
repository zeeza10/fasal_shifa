import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';
import '../services/app_state.dart';
import '../services/diagnosis_pdf_service.dart';
import '../widgets/severity_badge.dart';
import 'advisory_screen.dart';

class ResultScreen extends StatelessWidget {
  final AppState appState;
  final ScanRecord record;
  final int inferenceMs;
  final String engineMode;
  final Uint8List? previewBytes;

  const ResultScreen({
    super.key,
    required this.appState,
    required this.record,
    required this.inferenceMs,
    required this.engineMode,
    this.previewBytes,
  });

  @override
  Widget build(BuildContext context) {
    final isUrdu = appState.isUrdu;
    final s = AppStrings(isUrdu: isUrdu);
    final advisory = record.hasValidModelProvenance
        ? DiseaseKnowledgeBase.tryGetById(record.diseaseId)
        : null;
    final crop = record.crop;
    final disease = crop != null && advisory?.crop == crop ? advisory : null;
    if (disease == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.resultTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 52,
                  color: AppColors.harvestOrange,
                ),
                const SizedBox(height: 16),
                Text(
                  s.unverifiedDiagnosisNotice,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(s.navHistory),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final sev = disease.severity;
    final confPct = (record.confidence * 100).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.resultTitle),
        backgroundColor: sev.color,
        foregroundColor:
            sev == DiseaseSeverity.early ? AppColors.textPrimary : Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (previewBytes != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.memory(
                previewBytes!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Primary Result Banner (Green / Yellow / Orange / Red)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: sev.softBackground,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: sev.color, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SeverityBadge(
                      severity: sev,
                      isUrdu: isUrdu,
                      large: true,
                    ),
                    Chip(
                      backgroundColor: Colors.white,
                      label: Text(
                        crop!.label(isUrdu: isUrdu),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  disease.name(isUrdu: isUrdu),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: sev.textOnSoft,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  disease.name(isUrdu: !isUrdu),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: sev.textOnSoft.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.confidenceLabel,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '$confPct%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: sev.textOnSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: record.confidence.clamp(0.0, 1.0),
                    minHeight: 12,
                    backgroundColor: Colors.white,
                    color: sev.color,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  disease.description(isUrdu: isUrdu),
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () => _sharePdf(context, disease, s),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(s.pdfReportBtn),
            ),
          ),
          const SizedBox(height: 12),

          // Primary CTA to Urdu Treatment Advisory
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AdvisoryScreen(
                      appState: appState,
                      advisory: disease,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.medical_services_rounded,
                  color: AppColors.sunYellow),
              label: Text(
                s.viewTreatmentBtn,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Top Class Probabilities
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.topPredictions,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...record.topCandidates.map((cand) {
                    final item =
                        DiseaseKnowledgeBase.tryGetById(cand.diseaseId);
                    if (item == null || item.crop != record.crop) {
                      return const SizedBox.shrink();
                    }
                    final pct = (cand.confidence * 100).toStringAsFixed(1);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.name(isUrdu: isUrdu),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: cand.confidence.clamp(0.0, 1.0),
                              minHeight: 7,
                              backgroundColor: AppColors.borderLight,
                              color: item.severity.color,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Offline Queue & Telemetry Info
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.softMint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: AppColors.primaryGreen.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.offline_pin_rounded,
                        color: AppColors.primaryGreen, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.savedOfflineNote,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '$engineMode • ${inferenceMs}ms',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(s.scanAnotherBtn),
          ),
        ],
      ),
    );
  }

  Future<void> _sharePdf(
    BuildContext context,
    DiseaseAdvisory disease,
    AppStrings strings,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(content: Text(strings.pdfPreparingMessage)),
    );

    try {
      final bytes = await DiagnosisPdfService().generate(
        record: record,
        disease: disease,
        isUrdu: appState.isUrdu,
        imageBytes: previewBytes,
        farmerName: appState.farmer?.name,
        district: appState.farmer?.district,
        inferenceMs: inferenceMs,
        engineMode: engineMode,
      );
      if (!context.mounted) return;

      messenger.hideCurrentSnackBar();
      final shared = await Printing.sharePdf(
        bytes: bytes,
        filename: 'FasalShifa-report-${record.id}.pdf',
        subject: strings.reportTitle,
      );
      if (!context.mounted || shared) return;

      messenger.showSnackBar(
        SnackBar(content: Text(strings.pdfShareCancelled)),
      );
    } on Exception {
      if (!context.mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text(strings.pdfGenerationFailed)),
      );
    }
  }
}
