// lib/models/meltdown_log_model.dart
// Agent B: ok-computer — STABLE (consume by Agent C)
// Meltdown episode log for parent analytics and pattern detection.

import 'dart:convert';

/// Known resolution strategies for meltdown de-escalation.
/// Parents select one after the episode to build a data-driven
/// understanding of what works for their child.
enum ResolutionStrategy {
  deepBreathing('deep_breathing', 'Deep Breathing'),
  weightedBlanket('weighted_blanket', 'Weighted Blanket'),
  quietSpace('quiet_space', 'Quiet Space'),
  movementBreak('movement_break', 'Movement Break'),
  waterPlay('water_play', 'Water Play'),
  music('music', 'Music'),
  hug('hug', 'Physical Comfort'),
  changeLocation('change_location', 'Change Location'),
  sensoryToys('sensory_toys', 'Sensory Toys'),
  unknown('unknown', 'Not Recorded');

  final String storageKey;
  final String displayLabel;

  const ResolutionStrategy(this.storageKey, this.displayLabel);

  static ResolutionStrategy fromKey(String key) {
    return ResolutionStrategy.values.firstWhere(
      (s) => s.storageKey == key,
      orElse: () => ResolutionStrategy.unknown,
    );
  }
}

/// Log entry for a meltdown/autistic crisis episode.
///
/// Captured after the episode has resolved. Parents log:
/// 1. What triggered it (symbol IDs)
/// 2. What strategy helped resolve it
/// 3. How long it lasted
/// 4. Any free-form notes
///
/// Over time, this data reveals patterns to help prevent future episodes.
class MeltdownLogModel {
  /// UUID v4.
  final String id;

  /// FK to profiles.id.
  final String profileId;

  /// Symbol IDs representing what triggered the meltdown.
  final List<String> triggerSymbols;

  /// Strategy key that helped resolve the episode.
  /// See [ResolutionStrategy] for valid values.
  final String resolutionStrategy;

  /// Actual duration of the meltdown in seconds (parent-estimated or timer).
  final int? durationSeconds;

  /// Free-form parent note (max 500 characters recommended by UI).
  final String? parentNote;

  /// Unix timestamp when this log was created.
  final int createdAt;

  const MeltdownLogModel({
    required this.id,
    required this.profileId,
    this.triggerSymbols = const [],
    this.resolutionStrategy = 'unknown',
    this.durationSeconds,
    this.parentNote,
    required this.createdAt,
  });

  // ─────────────────────────────────────────────
  // Convenience getters
  // ─────────────────────────────────────────────

  /// Parse resolution strategy to enum.
  ResolutionStrategy get resolutionStrategyEnum =>
      ResolutionStrategy.fromKey(resolutionStrategy);

  /// Display label for the resolution strategy.
  String get resolutionStrategyLabel => resolutionStrategyEnum.displayLabel;

  /// Duration formatted as MM:SS.
  String? get durationDisplay {
    if (durationSeconds == null || durationSeconds! <= 0) return null;
    final minutes = durationSeconds! ~/ 60;
    final seconds = durationSeconds! % 60;
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    }
    return '${seconds}s';
  }

  /// Duration as a [Duration], or null.
  Duration? get duration =>
      durationSeconds != null ? Duration(seconds: durationSeconds!) : null;

  /// Whether this log has trigger symbols recorded.
  bool get hasTriggers => triggerSymbols.isNotEmpty;

  /// Whether this log has a parent note.
  bool get hasNote => parentNote != null && parentNote!.isNotEmpty;

  /// DateTime representation of createdAt.
  DateTime get createdAtDateTime =>
      DateTime.fromMillisecondsSinceEpoch(createdAt * 1000);

  // ─────────────────────────────────────────────
  // Immutability helpers
  // ─────────────────────────────────────────────

  MeltdownLogModel copyWith({
    String? id,
    String? profileId,
    List<String>? triggerSymbols,
    String? resolutionStrategy,
    int? durationSeconds,
    String? parentNote,
    int? createdAt,
  }) {
    return MeltdownLogModel(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      triggerSymbols: triggerSymbols ?? this.triggerSymbols,
      resolutionStrategy: resolutionStrategy ?? this.resolutionStrategy,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      parentNote: parentNote ?? this.parentNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ─────────────────────────────────────────────
  // sqflite serialization
  // ─────────────────────────────────────────────

  factory MeltdownLogModel.fromMap(Map<String, dynamic> map) {
    return MeltdownLogModel(
      id: map['id'] as String,
      profileId: map['profile_id'] as String,
      triggerSymbols: _parseJsonStringList(map['trigger_symbols_json']),
      resolutionStrategy: map['resolution_strategy'] as String? ?? 'unknown',
      durationSeconds: map['duration_seconds'] as int?,
      parentNote: map['parent_note'] as String?,
      createdAt: map['created_at'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profile_id': profileId,
      'trigger_symbols_json': jsonEncode(triggerSymbols),
      'resolution_strategy': resolutionStrategy,
      'duration_seconds': durationSeconds,
      'parent_note': parentNote,
      'created_at': createdAt,
    };
  }

  // ─────────────────────────────────────────────
  // JSON serialization
  // ─────────────────────────────────────────────

  factory MeltdownLogModel.fromJson(Map<String, dynamic> json) {
    return MeltdownLogModel(
      id: json['id'] as String,
      profileId: json['profile_id'] as String,
      triggerSymbols: (json['trigger_symbols'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      resolutionStrategy: json['resolution_strategy'] as String? ?? 'unknown',
      durationSeconds: json['duration_seconds'] as int?,
      parentNote: json['parent_note'] as String?,
      createdAt: json['created_at'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_id': profileId,
      'trigger_symbols': triggerSymbols,
      'resolution_strategy': resolutionStrategy,
      'duration_seconds': durationSeconds,
      'parent_note': parentNote,
      'created_at': createdAt,
    };
  }

  @override
  String toString() =>
      'MeltdownLogModel(id: $id, profile: $profileId, strategy: $resolutionStrategy)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeltdownLogModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ─────────────────────────────────────────────
// Extension: List<MeltdownLogModel> analytics
// ─────────────────────────────────────────────

extension MeltdownLogAnalytics on List<MeltdownLogModel> {
  /// Group logs by resolution strategy and count occurrences.
  /// Returns sorted list of (strategy, count) tuples, most frequent first.
  List<(String, int)> topStrategies({int limit = 5}) {
    final counts = <String, int>{};
    for (final log in this) {
      counts[log.resolutionStrategy] = (counts[log.resolutionStrategy] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).map((e) => (e.key, e.value)).toList();
  }

  /// Group logs by trigger symbol and count occurrences.
  /// Returns sorted list of (symbolId, count) tuples, most frequent first.
  List<(String, int)> topTriggers({int limit = 10}) {
    final counts = <String, int>{};
    for (final log in this) {
      for (final trigger in log.triggerSymbols) {
        counts[trigger] = (counts[trigger] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).map((e) => (e.key, e.value)).toList();
  }

  /// Average meltdown duration in seconds, across logs that have duration data.
  double? averageDurationSeconds() {
    final withDuration = where((l) => l.durationSeconds != null).toList();
    if (withDuration.isEmpty) return null;
    final total = withDuration.fold<int>(
      0,
      (sum, l) => sum + l.durationSeconds!,
    );
    return total / withDuration.length;
  }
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
