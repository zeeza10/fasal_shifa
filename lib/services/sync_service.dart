import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/disease_knowledge_base.dart';
import '../models/crop_models.dart';

class SyncResult {
  final int syncedCount;
  final bool reachedServer;
  final String messageEn;
  final String messageUr;

  const SyncResult({
    required this.syncedCount,
    required this.reachedServer,
    required this.messageEn,
    required this.messageUr,
  });
}

/// Handles synchronization of offline detection records and knowledge-base
/// metadata with the proposed Python + FastAPI + PostgreSQL backend.
class SyncService {
  final http.Client _client;

  SyncService({http.Client? client}) : _client = client ?? http.Client();

  Future<SyncResult> syncPendingRecords({
    required String baseUrl,
    required FarmerProfile? farmer,
    required List<ScanRecord> pendingRecords,
    required bool simulateOffline,
    required String? authToken,
    required bool hasPrivacyConsent,
  }) async {
    if (pendingRecords.any((record) => !_isValidatedRecord(record))) {
      throw ArgumentError(
        'Only validated diagnoses with known crop and disease labels can be '
        'synchronized.',
      );
    }

    if (pendingRecords.isEmpty) {
      return const SyncResult(
        syncedCount: 0,
        reachedServer: true,
        messageEn: 'All records are already synchronized.',
        messageUr: 'تمام ریکارڈ پہلے ہی سنک ہو چکے ہیں۔',
      );
    }

    if (simulateOffline) {
      return const SyncResult(
        syncedCount: 0,
        reachedServer: false,
        messageEn:
            'Offline mode is active. Records stay safely stored on your phone.',
        messageUr:
            'آف لائن موڈ فعال ہے۔ آپ کا ریکارڈ فون میں محفوظ ہے اور انٹرنیٹ پر سنک ہو گا۔',
      );
    }

    final token = authToken?.trim();
    if (!hasPrivacyConsent || token == null || token.isEmpty) {
      return const SyncResult(
        syncedCount: 0,
        reachedServer: false,
        messageEn:
            'Secure sync is not configured. Records remain on your phone.',
        messageUr:
            'محفوظ سنک ابھی ترتیب نہیں ہے۔ ریکارڈ آپ کے فون میں محفوظ رہیں گے۔',
      );
    }

    final serverUri = Uri.tryParse(baseUrl.trim());
    if (serverUri == null ||
        serverUri.scheme != 'https' ||
        serverUri.host.isEmpty ||
        serverUri.userInfo.isNotEmpty ||
        serverUri.hasQuery ||
        serverUri.hasFragment) {
      return const SyncResult(
        syncedCount: 0,
        reachedServer: false,
        messageEn:
            'Sync requires a valid HTTPS server. Records remain on your phone.',
        messageUr:
            'سنک کے لیے درست HTTPS سرور ضروری ہے۔ ریکارڈ فون میں محفوظ رہیں گے۔',
      );
    }

    final basePath = serverUri.path.replaceFirst(RegExp(r'/+$'), '');
    final uri = serverUri.replace(
      path: '$basePath/api/v1/detections/sync',
      query: null,
      fragment: null,
    );
    try {
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'farmer': farmer?.toJson(),
              'records': pendingRecords.map(_toSyncJson).toList(),
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return SyncResult(
          syncedCount: pendingRecords.length,
          reachedServer: true,
          messageEn:
              'Synced ${pendingRecords.length} scan(s) with FastAPI backend.',
          messageUr:
              '${pendingRecords.length} ریکارڈ کامیابی سے سرور پر سنک ہو گئے۔',
        );
      }

      return SyncResult(
        syncedCount: 0,
        reachedServer: false,
        messageEn:
            'Backend returned HTTP ${response.statusCode}. Saved locally.',
        messageUr:
            'سرور سے رابطہ مکمل نہ ہو سکا (HTTP ${response.statusCode})۔ ریکارڈ فون میں محفوظ ہے۔',
      );
    } on http.ClientException {
      return const SyncResult(
        syncedCount: 0,
        reachedServer: false,
        messageEn:
            'FastAPI server unreachable right now. Records remain queued offline.',
        messageUr:
            'اس وقت سرور دستیاب نہیں ہے۔ ریکارڈ آف لائن محفوظ کر لیا گیا ہے۔',
      );
    } on TimeoutException {
      return const SyncResult(
        syncedCount: 0,
        reachedServer: false,
        messageEn: 'FastAPI server timed out. Records remain queued offline.',
        messageUr: 'سرور سے جواب موصول نہیں ہوا۔ ریکارڈ آف لائن محفوظ ہیں۔',
      );
    }
  }

  bool _isValidatedRecord(ScanRecord record) {
    final disease = DiseaseKnowledgeBase.tryGetById(record.diseaseId);
    if (!record.hasValidModelProvenance ||
        disease == null ||
        disease.crop != record.crop) {
      return false;
    }
    return record.topCandidates.every((candidate) {
      final candidateDisease =
          DiseaseKnowledgeBase.tryGetById(candidate.diseaseId);
      return candidateDisease != null &&
          candidateDisease.crop == record.crop &&
          candidate.confidence.isFinite &&
          candidate.confidence >= 0 &&
          candidate.confidence <= 1;
    });
  }

  Map<String, dynamic> _toSyncJson(ScanRecord record) {
    final payload = record.toJson()
      ..remove('imagePath')
      ..remove('synced');
    return payload;
  }
}
