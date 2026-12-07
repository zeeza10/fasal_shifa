import 'dart:convert';
import 'package:http/http.dart' as http;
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
  }) async {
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

    try {
      final uri = Uri.parse('$baseUrl/api/v1/detections/sync');
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'farmer': farmer?.toJson(),
              'records': pendingRecords.map((r) => r.toJson()).toList(),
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
    } catch (_) {
      return const SyncResult(
        syncedCount: 0,
        reachedServer: false,
        messageEn:
            'FastAPI server unreachable right now. Records remain queued offline.',
        messageUr:
            'اس وقت سرور دستیاب نہیں ہے۔ ریکارڈ آف لائن محفوظ کر لیا گیا ہے۔',
      );
    }
  }
}
