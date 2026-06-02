// /lib/providers/mood_log_provider.dart
// Agent C: ChangeNotifier for 3-tap mood/trigger/resolution logging.

import 'package:flutter/foundation.dart';

import '../services/database_service.dart';
import '../models/mood_log_model.dart';

/// Controls the 3-step mood logging flow:
/// Step 1: Select mood
/// Step 2: Select trigger
/// Step 3: Select resolution → Save
class MoodLogProvider extends ChangeNotifier {
  final DatabaseService _db;

  // Step tracking.
  int _currentStep = 0; // 0=mood, 1=trigger, 2=resolution, 3=done
  MoodCategory? _selectedMood;
  TriggerCategory? _selectedTrigger;
  ResolutionCategory? _selectedResolution;

  // Logs list.
  List<MoodLogModel> _logs = [];
  bool _isSaving = false;

  MoodLogProvider(this._db);

  // ── Getters ──
  int get currentStep => _currentStep;
  MoodCategory? get selectedMood => _selectedMood;
  TriggerCategory? get selectedTrigger => _selectedTrigger;
  ResolutionCategory? get selectedResolution => _selectedResolution;
  List<MoodLogModel> get logs => List.unmodifiable(_logs);
  bool get isSaving => _isSaving;
  bool get isComplete => _currentStep >= 3;

  // ── Step Navigation ──

  void selectMood(MoodCategory mood) {
    _selectedMood = mood;
    _currentStep = 1;
    notifyListeners();
  }

  void selectTrigger(TriggerCategory trigger) {
    _selectedTrigger = trigger;
    _currentStep = 2;
    notifyListeners();
  }

  void selectResolution(ResolutionCategory resolution) {
    _selectedResolution = resolution;
    _currentStep = 3;
    notifyListeners();
  }

  void goBack() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  void reset() {
    _currentStep = 0;
    _selectedMood = null;
    _selectedTrigger = null;
    _selectedResolution = null;
    notifyListeners();
  }

  // ── Persistence ──

  Future<void> saveLog({int? profileId, int? durationMinutes, String? notes}) async {
    if (_selectedMood == null || _selectedTrigger == null || _selectedResolution == null) return;

    _isSaving = true;
    notifyListeners();

    final log = MoodLogModel(
      timestamp: DateTime.now(),
      moodCategory: _selectedMood!,
      triggerCategory: _selectedTrigger!,
      resolutionCategory: _selectedResolution!,
      durationMinutes: durationMinutes,
      notes: notes,
      profileId: profileId ?? 1,
    );

    await _db.insertMoodLog(log);
    _logs.insert(0, log);

    _isSaving = false;
    notifyListeners();
  }

  Future<void> loadLogs({int? profileId}) async {
    _logs = await _db.getMoodLogs(profileId: profileId);
    notifyListeners();
  }

  Future<void> deleteLog(int id) async {
    await _db.deleteMoodLog(id);
    _logs.removeWhere((l) => l.id == id);
    notifyListeners();
  }

  /// Get summary text for the confirmation screen.
  String getSummary(String language) {
    if (_selectedMood == null) return '';
    if (_selectedTrigger == null) return _selectedMood!.label(language);
    if (_selectedResolution == null) {
      return '${_selectedMood!.label(language)} → ${_selectedTrigger!.label(language)}';
    }
    return '${_selectedMood!.label(language)} → ${_selectedTrigger!.label(language)} → ${_selectedResolution!.label(language)}';
  }
}
