import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/l10n/app_strings.dart';
import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';

class DiagnosisPdfService {
  Future<Uint8List> generate({
    required ScanRecord record,
    required DiseaseAdvisory disease,
    required bool isUrdu,
    required Uint8List? imageBytes,
    required String? farmerName,
    required String? district,
    required int inferenceMs,
    required String engineMode,
  }) async {
    final crop = record.crop;
    if (!record.hasValidModelProvenance ||
        crop == null ||
        disease.id != record.diseaseId ||
        disease.crop != crop) {
      throw ArgumentError(
        'A treatment report requires a validated diagnosis with a matching '
        'disease, crop, and model version.',
      );
    }

    final regularFont = pw.Font.ttf(
        await rootBundle.load('assets/fonts/NotoNastaliqUrdu-Regular.ttf'));
    final strings = AppStrings(isUrdu: isUrdu);
    final document = pw.Document(
      title: strings.reportTitle,
      author: 'FasalShifa',
      theme: pw.ThemeData.withFont(
        base: regularFont,
        bold: regularFont,
        fontFallback: [regularFont, pw.Font.helvetica()],
      ),
    );
    final direction = isUrdu ? pw.TextDirection.rtl : pw.TextDirection.ltr;
    final reportDate =
        DateFormat('dd MMM yyyy, hh:mm a').format(record.timestamp.toLocal());

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 44),
        textDirection: direction,
        header: (_) => _pageHeader(strings),
        footer: (context) => _pageFooter(strings, context),
        build: (_) => [
          pw.SizedBox(height: 12),
          _reportHeading(strings, record, reportDate),
          if (imageBytes != null) ...[
            pw.SizedBox(height: 14),
            pw.ClipRRect(
              horizontalRadius: 10,
              verticalRadius: 10,
              child: pw.Image(
                pw.MemoryImage(imageBytes),
                height: 190,
                width: double.infinity,
                fit: pw.BoxFit.cover,
              ),
            ),
          ],
          pw.SizedBox(height: 14),
          _section(
            title: strings.diseaseLabel,
            children: [
              _detail(strings.cropLabel, crop.label(isUrdu: isUrdu)),
              _detail(
                strings.diseaseLabel,
                '${disease.name(isUrdu: isUrdu)}\n${disease.name(isUrdu: !isUrdu)}',
              ),
              _detail(
                strings.severityLabel,
                disease.severity.label(isUrdu: isUrdu),
                valueColor: _severityColor(disease.severity),
              ),
              _detail(
                strings.confidenceLabel,
                '${(record.confidence * 100).toStringAsFixed(1)}%',
              ),
              _detail(strings.analysisModeLabel, engineMode),
              _detail(
                strings.inferenceTimeLabel,
                '$inferenceMs ms',
              ),
              _detail(strings.reportSourceLabel, disease.verifiedBy),
              _detail(strings.imageSourceLabel, record.sourceLabel),
              if (farmerName != null && farmerName.isNotEmpty)
                _detail(strings.farmerLabel, farmerName),
              if (district != null && district.isNotEmpty)
                _detail(strings.districtLabel, district),
            ],
          ),
          _section(
            title: strings.descriptionHeading,
            children: [_paragraph(disease.description(isUrdu: isUrdu))],
          ),
          _section(
            title: strings.symptomsHeading,
            children: _bulletList(disease.symptoms(isUrdu: isUrdu)),
          ),
          _section(
            title: strings.prescriptionHeading,
            children: _bulletList(disease.management(isUrdu: isUrdu)),
          ),
          _section(
            title: strings.preventionHeading,
            children: _bulletList(disease.prevention(isUrdu: isUrdu)),
          ),
          _section(
            title: strings.pesticideHeading,
            children: [_paragraph(disease.pesticideGuidance(isUrdu: isUrdu))],
          ),
          _section(
            title: strings.safetyHeading,
            children: [_paragraph(disease.safetyPrecautions(isUrdu: isUrdu))],
          ),
          if (record.topCandidates.isNotEmpty)
            _section(
              title: strings.topPredictions,
              children: record.topCandidates.map((candidate) {
                final candidateDisease =
                    _diseaseFor(candidate.diseaseId, disease);
                return _detail(
                  candidateDisease.name(isUrdu: isUrdu),
                  '${(candidate.confidence * 100).toStringAsFixed(1)}%',
                );
              }).toList(),
            ),
          _disclaimer(strings),
        ],
      ),
    );

    return document.save();
  }

  DiseaseAdvisory _diseaseFor(String diseaseId, DiseaseAdvisory current) {
    if (diseaseId == current.id) return current;
    return DiseaseKnowledgeBase.getById(diseaseId);
  }

  pw.Widget _pageHeader(AppStrings strings) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColor.fromInt(0xFF2E7058), width: 1),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'FASAL SHIFA',
            // const TextStyle fails when fontWeight is set in pdf 3.11.3.
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF173F35),
            ),
          ),
          pw.Text(
            strings.reportTitle,
            style: const pw.TextStyle(
              fontSize: 10,
              color: PdfColor.fromInt(0xFF64736A),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _pageFooter(AppStrings strings, pw.Context context) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColor.fromInt(0xFFE2E8E3)),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            strings.appName,
            style: const pw.TextStyle(
              fontSize: 8,
              color: PdfColor.fromInt(0xFF64736A),
            ),
          ),
          pw.Text(
            '${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(
              fontSize: 8,
              color: PdfColor.fromInt(0xFF64736A),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _reportHeading(
    AppStrings strings,
    ScanRecord record,
    String reportDate,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFE7F2EA),
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            strings.reportTitle,
            // const TextStyle fails when fontWeight is set in pdf 3.11.3.
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF173F35),
            ),
          ),
          pw.SizedBox(height: 8),
          _detail(strings.reportIdLabel, record.id),
          _detail(strings.reportDateLabel, reportDate),
        ],
      ),
    );
  }

  pw.Widget _section({
    required String title,
    required List<pw.Widget> children,
  }) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: const PdfColor.fromInt(0xFFE2E8E3)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            // const TextStyle fails when fontWeight is set in pdf 3.11.3.
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF2E7058),
            ),
          ),
          pw.SizedBox(height: 7),
          ...children,
        ],
      ),
    );
  }

  pw.Widget _detail(String label, String value, {PdfColor? valueColor}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Text(
              label,
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColor.fromInt(0xFF64736A),
              ),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            flex: 2,
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 9.5,
                color: valueColor ?? const PdfColor.fromInt(0xFF1E2B25),
                fontWeight: valueColor == null
                    ? pw.FontWeight.normal
                    : pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<pw.Widget> _bulletList(List<String> items) {
    return items
        .map(
          (item) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 5),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 4,
                  height: 4,
                  margin: const pw.EdgeInsets.only(top: 5),
                  decoration: const pw.BoxDecoration(
                    color: PdfColor.fromInt(0xFF2E7058),
                    shape: pw.BoxShape.circle,
                  ),
                ),
                pw.SizedBox(width: 7),
                pw.Expanded(child: _paragraph(item)),
              ],
            ),
          ),
        )
        .toList();
  }

  pw.Widget _paragraph(String text) {
    return pw.Text(
      text,
      style: const pw.TextStyle(
        fontSize: 9.5,
        lineSpacing: 2,
        color: PdfColor.fromInt(0xFF1E2B25),
      ),
    );
  }

  pw.Widget _disclaimer(AppStrings strings) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(top: 2),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFFAF0E5),
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: const PdfColor.fromInt(0xFFE6A15B)),
      ),
      child: _paragraph(strings.reportDisclaimer),
    );
  }

  PdfColor _severityColor(DiseaseSeverity severity) {
    return switch (severity) {
      DiseaseSeverity.healthy => const PdfColor.fromInt(0xFF2E7058),
      DiseaseSeverity.early => const PdfColor.fromInt(0xFFC99237),
      DiseaseSeverity.moderate => const PdfColor.fromInt(0xFFD8893E),
      DiseaseSeverity.severe => const PdfColor.fromInt(0xFFC84E48),
    };
  }
}
