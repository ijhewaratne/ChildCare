// lib/models/daily_log_model.dart
// Agent B: ok-computer — STABLE (consume by Agent C)
// 3-tap Mood/Trigger/Resolution logger for parents.

import 'dart:convert';

/// Predefined mood options as Unicode emoji.
/// Ordered from positive to distressed.
enum MoodEmoji {
  happy('😊', 'happy'),
  calm('😐', 'calm'),
  sad('😢', 'sad'),
  angry('😠', 'angry'),
  anxious('😰', 'anxious'),
  tired('😴', 'tired');

  final String emoji;
  final String label;

  const MoodEmoji(this.emoji, this.label);

  static MoodEmoji? fromEmoji(String emoji) {
    return MoodEmoji.values.cast<MoodEmoji?>().firstWhere(
      (m) => m!.emoji == emoji,
      orElse: () => null,
    );
  }

  static MoodEmoji? fromLabel(String label) {
    return MoodEmoji.values.cast<MoodEmoji?>().firstWhere(
      (m) => m!.label == label.toLowerCase(),
      orElse: () => null,
    );
  }
}

/// Daily log entry created by parents in 3 taps:
/// 1. Select mood (emoji)
/// 2. Select trigger symbols
/// 3. Select resolution symbols (optional)
///
/// Logs are stored per-profile and filterable by date range.
class DailyLogModel {
  /// UUID v4.
  final String id;

  /// FK to profiles.id — which child this log is for.
  final String profileId;

  /// Unix timestamp (seconds) representing the start of the log day (00:00:00).
  /// All logs for the same day share the same date value.
  final int date;

  /// Mood emoji as Unicode string: 😊😐😢😠😰😴
  final String moodEmoji;

  /// Symbol IDs representing what triggered the episode/event.
  final List<String> triggerSymbols;

  /// Symbol IDs representing what helped resolve the situation.
  final List<String> resolutionSymbols;

  /// Absolute path to optional photo note taken by parent.
  final String? notePhotoPath;

  /// Estimated duration of the episode in minutes (parent estimate).
  final int? durationMinutes;

  /// Unix timestamp when this log entry was created.
  final int createdAt;

  const DailyLogModel({
    required this.id,
    required this.profileId,
    required this.date,
    required this.moodEmoji,
    this.triggerSymbols = const [],
    this.resolutionSymbols = const [],
    this.notePhotoPath,
    this.durationMinutes,
    required this.createdAt,
  });

  // ─────────────────────────────────────────────
  // Convenience getters
  // ─────────────────────────────────────────────

  /// Parse the stored emoji back to enum.
  MoodEmoji? get moodEnum => MoodEmoji.fromEmoji(moodEmoji);

  /// Display label for the mood.
  String get moodLabel => moodEnum?.label ?? moodEmoji;

  /// Whether this log has associated trigger symbols.
  bool get hasTriggers => triggerSymbols.isNotEmpty;

  /// Whether this log has associated resolution symbols.
  bool get hasResolutions => resolutionSymbols.isNotEmpty;

  /// Whether a parent photo note was attached.
  bool get hasPhotoNote => notePhotoPath != null && notePhotoPath!.isNotEmpty;

  /// Get the date as a DateTime (UTC, day-start).
  DateTime get dateAsDateTime => DateTime.fromMillisecondsSinceEpoch(date * 1000);

  // ─────────────────────────────────────────────
  // Immutability helpers
  // ─────────────────────────────────────────────

  DailyLogModel copyWith({
    String? id,
    String? profileId,
    int? date,
    String? moodEmoji,
    List<String>? triggerSymbols,
    List<String>? resolutionSymbols,
    String? notePhotoPath,
    int? durationMinutes,
    int? createdAt,
  }) {
    return DailyLogModel(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      date: date ?? this.date,
      moodEmoji: moodEmoji ?? this.moodEmoji,
      triggerSymbols: triggerSymbols ?? this.triggerSymbols,
      resolutionSymbols: resolutionSymbols ?? this.resolutionSymbols,
      notePhotoPath: notePhotoPath ?? this.notePhotoPath,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ─────────────────────────────────────────────
  // sqflite serialization
  // ─────────────────────────────────────────────

  factory DailyLogModel.fromMap(Map<String, dynamic> map) {
    return DailyLogModel(
      id: map['id'] as String,
      profileId: map['profile_id'] as String,
      date: map['date'] as int,
      moodEmoji: map['mood_emoji'] as String,
      triggerSymbols: _parseJsonStringList(map['trigger_symbols_json']),
      resolutionSymbols: _parseJsonStringList(map['resolution_symbols_json']),
      notePhotoPath: map['note_photo_path'] as String?,
      durationMinutes: map['duration_minutes'] as int?,
      createdAt: map['created_at'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profile_id': profileId,
      'date': date,
      'mood_emoji': moodEmoji,
      'trigger_symbols_json': jsonEncode(triggerSymbols),
      'resolution_symbols_json': jsonEncode(resolutionSymbols),
      'note_photo_path': notePhotoPath,
      'duration_minutes': durationMinutes,
      'created_at': createdAt,
    };
  }

  // ─────────────────────────────────────────────
  // JSON serialization
  // ─────────────────────────────────────────────

  factory DailyLogModel.fromJson(Map<String, dynamic> json) {
    return DailyLogModel(
      id: json['id'] as String,
      profileId: json['profile_id'] as String,
      date: json['date'] as int,
      moodEmoji: json['mood_emoji'] as String,
      triggerSymbols: (json['trigger_symbols'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      resolutionSymbols: (json['resolution_symbols'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      notePhotoPath: json['note_photo_path'] as String?,
      durationMinutes: json['duration_minutes'] as int?,
      createdAt: json['created_at'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_id': profileId,
      'date': date,
      'mood_emoji': moodEmoji,
      'trigger_symbols': triggerSymbols,
      'resolution_symbols': resolutionSymbols,
      'note_photo_path': notePhotoPath,
      'duration_minutes': durationMinutes,
      'created_at': createdAt,
    };
  }

  @override
  String toString() =>
      'DailyLogModel(id: $id, profile: $profileId, mood: $moodEmoji, date: $date)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyLogModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ─────────────────────────────────────────────
// Private helpers
// ─────────────────────────────────────────────

List<String> _parseJsonStringList(dynamic value) {
  if (value == null) return const [];
  if (value is String) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {
      return const [];
    }
  }
  if (value is List) {
    return value.map((e) => e.toString()).toList();
  }
  return const [];
}
