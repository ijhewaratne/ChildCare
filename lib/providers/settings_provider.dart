// /lib/providers/settings_provider.dart
// Agent C: ChangeNotifier for app settings and celebration milestone.

import 'package:flutter/foundation.dart';

import '../services/database_service.dart';
import '../models/app_settings_model.dart';

class SettingsProvider extends ChangeNotifier {
  final DatabaseService _db;
  AppSettingsModel _settings = const AppSettingsModel();
  bool _isLoading = true;

  SettingsProvider(this._db);

  AppSettingsModel get settings => _settings;
  bool get isLoading => _isLoading;
  String get language => _settings.primaryLanguage;
  bool get highContrast => _settings.highContrast;
  bool get celebrationReady => _settings.celebrationMilestoneReached;
  bool get hasPinLock => _settings.pinCode != null && _settings.pinCode!.isNotEmpty;

  Future<void> initialize() async {
    _settings = await _db.getSettings();
    _isLoading = false;
    notifyListeners();
  }

  /// Call when app is opened. Handles celebration day counting.
  Future<void> onAppOpened() async {
    final updated = await _db.recordAppOpened();
    _settings = updated;
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _settings = _settings.copyWith(primaryLanguage: lang);
    await _db.updateSettings(_settings);
    notifyListeners();
  }

  Future<void> setHighContrast(bool value) async {
    _settings = _settings.copyWith(highContrast: value);
    await _db.updateSettings(_settings);
    notifyListeners();
  }

  Future<void> setPinCode(String? pin) async {
    _settings = _settings.copyWith(pinCode: pin);
    await _db.updateSettings(_settings);
    notifyListeners();
  }

  Future<void> clearPin() async {
    _settings = _settings.copyWith(pinCode: null);
    await _db.updateSettings(_settings);
    notifyListeners();
  }

  bool validatePin(String entered) => !_settings.pinRequired(entered);

  /// Reset celebration counter after showing notification.
  Future<void> acknowledgeCelebration() async {
    _settings = _settings.copyWith(celebrationDayCount: 0);
    await _db.updateSettings(_settings);
    notifyListeners();
  }
}
