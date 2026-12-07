import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/crop_models.dart';
import 'sync_service.dart';

/// Central reactive application state with offline SharedPreferences persistence.
class AppState extends ChangeNotifier {
  static const _kLangKey = 'fasal_shifa_is_urdu';
  static const _kFarmerKey = 'fasal_shifa_farmer';
  static const _kHistoryKey = 'fasal_shifa_history';
  static const _kOfflineSimKey = 'fasal_shifa_offline_sim';
  static const _kServerUrlKey = 'fasal_shifa_server_url';
  static const _kStreakCountKey = 'fasal_shifa_streak_count';
  static const _kLastCheckInKey = 'fasal_shifa_last_checkin';
  static const _kOnboardingKey = 'fasal_shifa_onboarding_done';
  static const _kNotifEnabledKey = 'fasal_shifa_notif_enabled';
  static const _kWeatherAlertsKey = 'fasal_shifa_weather_alerts';
  static const _kAutoWifiSyncKey = 'fasal_shifa_auto_wifi_sync';
  static const _kConsultationsKey = 'fasal_shifa_consultations';

  final SyncService _syncService = SyncService();

  bool _isUrdu = true;
  bool _simulateOffline = true;
  bool _hasSeenOnboarding = false;
  bool _notificationsEnabled = true;
  bool _weatherAlertsEnabled = true;
  bool _autoSyncOnWifi = true;
  String _serverUrl = 'http://10.0.2.2:8000';
  FarmerProfile? _farmer;
  List<ScanRecord> _history = [];
  List<ConsultationRequest> _consultations = [];
  List<AppNotificationItem> _notifications = _defaultNotifications();
  int _streakDays = 1;
  String? _lastCheckInDate;
  bool _initialized = false;
  bool _syncing = false;

  bool get isUrdu => _isUrdu;
  bool get simulateOffline => _simulateOffline;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get weatherAlertsEnabled => _weatherAlertsEnabled;
  bool get autoSyncOnWifi => _autoSyncOnWifi;
  String get serverUrl => _serverUrl;
  FarmerProfile? get farmer => _farmer;
  List<ScanRecord> get history => List.unmodifiable(_history);
  List<ConsultationRequest> get consultations =>
      List.unmodifiable(_consultations);
  List<AppNotificationItem> get notifications =>
      List.unmodifiable(_notifications);
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;
  int get streakDays => _streakDays;
  bool get initialized => _initialized;
  bool get isSyncing => _syncing;

  bool get checkedInToday {
    final today = _todayIso();
    return _lastCheckInDate == today;
  }

  int get pendingSyncCount => _history.where((r) => !r.synced).length;

  static List<AppNotificationItem> _defaultNotifications() {
    final now = DateTime.now();
    return [
      AppNotificationItem(
        id: 'notif_1',
        titleUr: 'گندم کی پیلی کنگی کا موسمی انتباہ',
        titleEn: 'Wheat Yellow Rust Seasonal Alert',
        bodyUr:
            'صبح کی شبنم میں گندم کے جھنڈے پتے کا معائنہ کریں اور پیلی دھاریاں نظر آتے ہی اسکین کریں۔',
        bodyEn:
            'Inspect wheat flag leaves during morning dew and scan immediately if yellow rust stripes appear.',
        severity: DiseaseSeverity.early,
        timestamp: now.subtract(const Duration(hours: 2)),
      ),
      AppNotificationItem(
        id: 'notif_2',
        titleUr: 'کپاس سفید مکھی و پتہ مروڑ وائرس',
        titleEn: 'Cotton Whitefly & CLCuD Watch',
        bodyUr:
            'جنوبی پنجاب میں سفید مکھی کے پھیلاؤ سے بچاؤ کے لیے کھیت کی منڈیروں کو صاف رکھیں۔',
        bodyEn:
            'Keep field margins weed-free in cotton belts to reduce whitefly transmission of Cotton Leaf Curl Disease.',
        severity: DiseaseSeverity.severe,
        timestamp: now.subtract(const Duration(hours: 9)),
      ),
      AppNotificationItem(
        id: 'notif_3',
        titleUr: 'آف لائن اردو نالج بیس فعال ہے',
        titleEn: 'Offline Urdu Knowledge Base Active',
        bodyUr:
            'کپاس، گندم، گنا اور مکئی کی تمام 16 کلاسز بغیر انٹرنیٹ فون میں محفوظ ہیں۔',
        bodyEn:
            'All 16 crop classes across Cotton, Wheat, Sugarcane, and Maize are available offline on your device.',
        severity: DiseaseSeverity.healthy,
        timestamp: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isUrdu = prefs.getBool(_kLangKey) ?? true;
    _simulateOffline = prefs.getBool(_kOfflineSimKey) ?? true;
    _hasSeenOnboarding = prefs.getBool(_kOnboardingKey) ?? false;
    _notificationsEnabled = prefs.getBool(_kNotifEnabledKey) ?? true;
    _weatherAlertsEnabled = prefs.getBool(_kWeatherAlertsKey) ?? true;
    _autoSyncOnWifi = prefs.getBool(_kAutoWifiSyncKey) ?? true;
    _serverUrl = prefs.getString(_kServerUrlKey) ?? 'http://10.0.2.2:8000';
    _streakDays = prefs.getInt(_kStreakCountKey) ?? 1;
    _lastCheckInDate = prefs.getString(_kLastCheckInKey);

    final farmerJson = prefs.getString(_kFarmerKey);
    if (farmerJson != null) {
      try {
        _farmer = FarmerProfile.fromJson(
          jsonDecode(farmerJson) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    final historyJson = prefs.getString(_kHistoryKey);
    if (historyJson != null) {
      try {
        final list = jsonDecode(historyJson) as List<dynamic>;
        _history = list
            .map((e) => ScanRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    final consultJson = prefs.getString(_kConsultationsKey);
    if (consultJson != null) {
      try {
        final list = jsonDecode(consultJson) as List<dynamic>;
        _consultations = list
            .map((e) => ConsultationRequest.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingKey, true);
  }

  Future<void> setLanguage({required bool isUrdu}) async {
    if (_isUrdu == isUrdu) return;
    _isUrdu = isUrdu;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLangKey, _isUrdu);
  }

  Future<void> toggleLanguage() async {
    await setLanguage(isUrdu: !_isUrdu);
  }

  Future<void> setSimulateOffline(bool value) async {
    _simulateOffline = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOfflineSimKey, value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotifEnabledKey, value);
  }

  Future<void> setWeatherAlertsEnabled(bool value) async {
    _weatherAlertsEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kWeatherAlertsKey, value);
  }

  Future<void> setAutoSyncOnWifi(bool value) async {
    _autoSyncOnWifi = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAutoWifiSyncKey, value);
  }

  Future<void> setServerUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    _serverUrl = trimmed;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kServerUrlKey, _serverUrl);
  }

  Future<void> signInFarmer(FarmerProfile profile) async {
    _farmer = profile;
    _hasSeenOnboarding = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingKey, true);
    await prefs.setString(_kFarmerKey, jsonEncode(profile.toJson()));
  }

  Future<void> updateFarmerProfile(FarmerProfile profile) async {
    _farmer = profile;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFarmerKey, jsonEncode(profile.toJson()));
  }

  Future<void> signOut() async {
    _farmer = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kFarmerKey);
  }

  Future<void> addScanRecord(ScanRecord record) async {
    _history.insert(0, record);
    notifyListeners();
    await _persistHistory();
  }

  Future<void> deleteScanRecord(String id) async {
    _history.removeWhere((r) => r.id == id);
    notifyListeners();
    await _persistHistory();
  }

  Future<void> clearScanHistory() async {
    _history.clear();
    notifyListeners();
    await _persistHistory();
  }

  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  Future<void> addConsultationRequest(ConsultationRequest req) async {
    _consultations.insert(0, req);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kConsultationsKey,
      jsonEncode(_consultations.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> completeDailyCheckIn() async {
    final today = _todayIso();
    if (_lastCheckInDate == today) return;

    if (_lastCheckInDate != null) {
      final prev = DateTime.tryParse(_lastCheckInDate!);
      final now = DateTime.parse(today);
      if (prev != null && now.difference(prev).inDays == 1) {
        _streakDays += 1;
      } else {
        _streakDays = 1;
      }
    } else {
      _streakDays = 1;
    }

    _lastCheckInDate = today;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kStreakCountKey, _streakDays);
    await prefs.setString(_kLastCheckInKey, today);
  }

  Future<SyncResult> syncNow() async {
    _syncing = true;
    notifyListeners();

    final pending = _history.where((r) => !r.synced).toList();
    final result = await _syncService.syncPendingRecords(
      baseUrl: _serverUrl,
      farmer: _farmer,
      pendingRecords: pending,
      simulateOffline: _simulateOffline,
    );

    if (result.syncedCount > 0) {
      _history = _history.map((r) => r.copyWith(synced: true)).toList();
      await _persistHistory();
    }

    _syncing = false;
    notifyListeners();
    return result;
  }

  Future<void> _persistHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kHistoryKey,
      jsonEncode(_history.map((e) => e.toJson()).toList()),
    );
  }

  String _todayIso() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }
}
