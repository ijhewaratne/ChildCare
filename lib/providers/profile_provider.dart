// /lib/providers/profile_provider.dart
// Agent C: ChangeNotifier for child profile (identity + crisis card data).

import 'package:flutter/foundation.dart';

import '../services/database_service.dart';
import '../models/child_profile_model.dart';

class ProfileProvider extends ChangeNotifier {
  final DatabaseService _db;
  ChildProfileModel? _profile;
  bool _isLoading = true;

  ProfileProvider(this._db);

  ChildProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get hasProfile => _profile != null;

  Future<void> initialize() async {
    _profile = await _db.getActiveProfile();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> createProfile(ChildProfileModel newProfile) async {
    final id = await _db.insertProfile(newProfile);
    _profile = newProfile.copyWith(id: id);

    // Link to settings.
    final settings = await _db.getSettings();
    await _db.updateSettings(settings.copyWith(profileId: id));

    notifyListeners();
  }

  Future<void> updateProfile(ChildProfileModel updated) async {
    await _db.updateProfile(updated);
    _profile = updated;
    notifyListeners();
  }

  Future<void> loadProfile() async {
    _profile = await _db.getActiveProfile();
    notifyListeners();
  }

  /// Refresh profile from DB (used after import from sharing).
  Future<void> refresh() async {
    _db.invalidateProfileCache();
    await loadProfile();
  }
}
