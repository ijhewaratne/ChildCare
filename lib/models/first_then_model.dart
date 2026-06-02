// lib/models/first_then_model.dart
// Agent B: ok-computer — STABLE (consume by Agent C)
// 2-slot visual schedule with optional countdown timer.

/// Immutable model for a First-Then visual schedule.
///
/// The First-Then board is a cornerstone of autism visual scheduling:
/// "First [non-preferred activity], Then [preferred activity]".
///
/// Used by: First-Then screen, CaptionService for sentence generation.
class FirstThenModel {
  /// UUID v4.
  final String id;

  /// FK to profiles.id.
  final String profileId;

  /// Symbol ID for the FIRST activity (non-preferred / must-do).
  /// e.g., "bathroom", "homework", "brush_teeth"
  final String firstSymbolId;

  /// Symbol ID for the THEN activity (preferred / reward).
  /// e.g., "play", "tablet", "snack", "hug"
  final String thenSymbolId;

  /// Optional countdown timer in seconds.
  /// If set, a visual timer counts down during the FIRST activity.
  /// Null means no timer (child proceeds at own pace).
  final int? timerSeconds;

  /// Whether the child has completed this schedule.
  /// false = pending, true = done.
  final bool isCompleted;

  /// Unix timestamp when marked complete, or null if pending.
  final int? completedAt;

  /// Unix timestamp when this schedule was created.
  final int createdAt;

  const FirstThenModel({
    required this.id,
    required this.profileId,
    required this.firstSymbolId,
    required this.thenSymbolId,
    this.timerSeconds,
    this.isCompleted = false,
    this.completedAt,
    required this.createdAt,
  });

  // ─────────────────────────────────────────────
  // Convenience getters
  // ─────────────────────────────────────────────

  /// Whether this schedule has an active timer.
  bool get hasTimer => timerSeconds != null && timerSeconds! > 0;

  /// Timer duration as a [Duration], or null.
  Duration? get timerDuration =>
      hasTimer ? Duration(seconds: timerSeconds!) : null;

  /// Whether this schedule is still pending.
  bool get isPending => !isCompleted;

  /// Format timer as MM:SS display string.
  String get timerDisplay {
    if (!hasTimer) return '';
    final minutes = timerSeconds! ~/ 60;
    final seconds = timerSeconds! % 60;
    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = seconds.toString().padLeft(2, '0');
    return '$mStr:$sStr';
  }

  // ─────────────────────────────────────────────
  // Immutability helpers
  // ─────────────────────────────────────────────

  FirstThenModel copyWith({
    String? id,
    String? profileId,
    String? firstSymbolId,
    String? thenSymbolId,
    int? timerSeconds,
    bool? isCompleted,
    int? completedAt,
    int? createdAt,
  }) {
    return FirstThenModel(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      firstSymbolId: firstSymbolId ?? this.firstSymbolId,
      thenSymbolId: thenSymbolId ?? this.thenSymbolId,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Mark this schedule as completed. Returns new instance.
  FirstThenModel markCompleted() {
    return copyWith(
      isCompleted: true,
      completedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  /// Reset to pending state. Returns new instance.
  FirstThenModel reset() {
    return copyWith(isCompleted: false, completedAt: null);
  }

  // ─────────────────────────────────────────────
  // sqflite serialization
  // ─────────────────────────────────────────────

  factory FirstThenModel.fromMap(Map<String, dynamic> map) {
    return FirstThenModel(
      id: map['id'] as String,
      profileId: map['profile_id'] as String,
      firstSymbolId: map['first_symbol_id'] as String,
      thenSymbolId: map['then_symbol_id'] as String,
      timerSeconds: map['timer_seconds'] as int?,
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
      completedAt: map['completed_at'] as int?,
      createdAt: map['created_at'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profile_id': profileId,
      'first_symbol_id': firstSymbolId,
      'then_symbol_id': thenSymbolId,
      'timer_seconds': timerSeconds,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt,
      'created_at': createdAt,
    };
  }

  // ─────────────────────────────────────────────
  // JSON serialization
  // ─────────────────────────────────────────────

  factory FirstThenModel.fromJson(Map<String, dynamic> json) {
    return FirstThenModel(
      id: json['id'] as String,
      profileId: json['profile_id'] as String,
      firstSymbolId: json['first_symbol_id'] as String,
      thenSymbolId: json['then_symbol_id'] as String,
      timerSeconds: json['timer_seconds'] as int?,
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] as int?,
      createdAt: json['created_at'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_id': profileId,
      'first_symbol_id': firstSymbolId,
      'then_symbol_id': thenSymbolId,
      'timer_seconds': timerSeconds,
      'is_completed': isCompleted,
      'completed_at': completedAt,
      'created_at': createdAt,
    };
  }

  @override
  String toString() =>
      'FirstThenModel(id: $id, first: $firstSymbolId, then: $thenSymbolId, completed: $isCompleted)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FirstThenModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
