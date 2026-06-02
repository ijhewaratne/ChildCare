// /lib/models/first_then_session_model.dart
// Agent B: Data contract for First-Then visual schedule sessions.
// Agent C imports this. Do NOT modify field names without updating Agent C.

/// Represents a single First-Then session.
///
/// The First-Then board is a 2-slot visual schedule: First [activity],
/// Then [reward]. A countdown timer runs during the "First" activity.
/// When the timer expires, the "Then" reward is presented.
///
/// This model tracks sessions for the mood log integration
/// (meltdown helper auto-logs when a session is abandoned).
class FirstThenSessionModel {
  final int? id;
  final String firstSymbolId; // FK → symbols.id
  final String thenSymbolId; // FK → symbols.id
  final int timerDurationSeconds; // 60, 300, 600, or custom
  final bool completed; // true if timer ran to completion
  final DateTime startTime;
  final DateTime? endTime; // null if not completed or still running
  final int profileId;

  const FirstThenSessionModel({
    this.id,
    required this.firstSymbolId,
    required this.thenSymbolId,
    required this.timerDurationSeconds,
    this.completed = false,
    required this.startTime,
    this.endTime,
    required this.profileId,
  });

  /// Deserialize from SQLite row map.
  factory FirstThenSessionModel.fromMap(Map<String, dynamic> map) {
    return FirstThenSessionModel(
      id: map['id'] as int?,
      firstSymbolId: map['first_symbol_id'] as String,
      thenSymbolId: map['then_symbol_id'] as String,
      timerDurationSeconds: map['timer_duration_seconds'] as int,
      completed: (map['completed'] as int) == 1,
      startTime: DateTime.parse(map['start_time'] as String),
      endTime: map['end_time'] != null
          ? DateTime.parse(map['end_time'] as String)
          : null,
      profileId: map['profile_id'] as int,
    );
  }

  /// Serialize to SQLite row map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'first_symbol_id': firstSymbolId,
      'then_symbol_id': thenSymbolId,
      'timer_duration_seconds': timerDurationSeconds,
      'completed': completed ? 1 : 0,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'profile_id': profileId,
    };
  }

  /// Duration the session actually ran (null if still running).
  Duration? get actualDuration {
    if (endTime == null) return null;
    return endTime!.difference(startTime);
  }

  /// Whether the timer was manually abandoned before completion.
  bool get wasAbandoned => !completed && endTime != null;

  /// Human-readable duration label.
  String get timerDurationLabel {
    if (timerDurationSeconds < 60) return '${timerDurationSeconds}s';
    if (timerDurationSeconds == 60) return '1 min';
    if (timerDurationSeconds == 300) return '5 min';
    if (timerDurationSeconds == 600) return '10 min';
    final m = timerDurationSeconds ~/ 60;
    final s = timerDurationSeconds % 60;
    return s == 0 ? '$m min' : '$m:${s.toString().padLeft(2, '0')}';
  }

  /// Creates a copy with updated fields.
  FirstThenSessionModel copyWith({
    int? id,
    String? firstSymbolId,
    String? thenSymbolId,
    int? timerDurationSeconds,
    bool? completed,
    DateTime? startTime,
    DateTime? endTime,
    int? profileId,
  }) {
    return FirstThenSessionModel(
      id: id ?? this.id,
      firstSymbolId: firstSymbolId ?? this.firstSymbolId,
      thenSymbolId: thenSymbolId ?? this.thenSymbolId,
      timerDurationSeconds: timerDurationSeconds ?? this.timerDurationSeconds,
      completed: completed ?? this.completed,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      profileId: profileId ?? this.profileId,
    );
  }

  @override
  String toString() =>
      'FirstThenSessionModel(id=$id, first=$firstSymbolId, then=$thenSymbolId, completed=$completed)';
}

// ── Timer preset constants ──

abstract class TimerPresets {
  static const int oneMinute = 60;
  static const int fiveMinutes = 300;
  static const int tenMinutes = 600;

  static const List<int> all = [oneMinute, fiveMinutes, tenMinutes];

  static String label(int seconds) {
    switch (seconds) {
      case oneMinute:
        return '1 min';
      case fiveMinutes:
        return '5 min';
      case tenMinutes:
        return '10 min';
      default:
        final m = seconds ~/ 60;
        final s = seconds % 60;
        return s == 0 ? '$m min' : '$m:${s.toString().padLeft(2, '0')}';
    }
  }
}
