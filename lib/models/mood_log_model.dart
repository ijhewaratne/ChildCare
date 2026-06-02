// /lib/models/mood_log_model.dart
// Agent B: Data contract for the 3-tap Mood/Trigger/Resolution logger.
// Agent C imports this. Do NOT modify field names without updating Agent C.

/// Represents a single mood log entry created by the parent.
///
/// Logged via 3 taps: mood → trigger → resolution.
/// No typing required. Timestamp is auto-generated.
///
/// Phase 1 stores entries locally only. No cloud sync.
class MoodLogModel {
  final int? id;
  final DateTime timestamp;
  final MoodCategory moodCategory;
  final TriggerCategory triggerCategory;
  final ResolutionCategory resolutionCategory;
  final int? durationMinutes; // estimated meltdown duration
  final String? notes; // optional parent notes
  final int profileId;

  const MoodLogModel({
    this.id,
    required this.timestamp,
    required this.moodCategory,
    required this.triggerCategory,
    required this.resolutionCategory,
    this.durationMinutes,
    this.notes,
    required this.profileId,
  });

  /// Deserialize from SQLite row map.
  factory MoodLogModel.fromMap(Map<String, dynamic> map) {
    return MoodLogModel(
      id: map['id'] as int?,
      timestamp: DateTime.parse(map['timestamp'] as String),
      moodCategory: MoodCategory.fromString(map['mood_category'] as String),
      triggerCategory: TriggerCategory.fromString(map['trigger_category'] as String),
      resolutionCategory:
          ResolutionCategory.fromString(map['resolution_category'] as String),
      durationMinutes: map['duration_minutes'] as int?,
      notes: map['notes'] as String?,
      profileId: map['profile_id'] as int,
    );
  }

  /// Serialize to SQLite row map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'mood_category': moodCategory.storageKey,
      'trigger_category': triggerCategory.storageKey,
      'resolution_category': resolutionCategory.storageKey,
      'duration_minutes': durationMinutes,
      'notes': notes,
      'profile_id': profileId,
    };
  }

  /// Human-readable summary for list display.
  /// Format: "Anxious → Loud noise → Quiet space"
  String summary(String language) {
    return '${moodCategory.label(language)} → '
        '${triggerCategory.label(language)} → '
        '${resolutionCategory.label(language)}';
  }

  /// Formatted timestamp for display.
  String get formattedTimestamp {
    final d = timestamp;
    // e.g. "2026-06-02 14:30"
    return '${d.year}-${_2(d.month)}-${_2(d.day)} ${_2(d.hour)}:${_2(d.minute)}';
  }

  static String _2(int n) => n.toString().padLeft(2, '0');

  @override
  String toString() => 'MoodLogModel(id=$id, $moodCategory → $triggerCategory → $resolutionCategory)';
}

// ── Enum: Mood Category ──

enum MoodCategory {
  calm,
  happy,
  anxious,
  upset,
  angry,
  inPain;

  static MoodCategory fromString(String key) {
    return MoodCategory.values.firstWhere(
      (v) => v.storageKey == key,
      orElse: () => MoodCategory.calm,
    );
  }

  String get storageKey {
    switch (this) {
      case MoodCategory.calm: return 'calm';
      case MoodCategory.happy: return 'happy';
      case MoodCategory.anxious: return 'anxious';
      case MoodCategory.upset: return 'upset';
      case MoodCategory.angry: return 'angry';
      case MoodCategory.inPain: return 'in_pain';
    }
  }

  /// Display label in the requested language.
  String label(String lang) {
    switch (this) {
      case MoodCategory.calm:
        return _tr(lang, en: 'Calm', si: 'සන්සුන්', ta: 'அமைதி');
      case MoodCategory.happy:
        return _tr(lang, en: 'Happy', si: 'සතුටුයි', ta: 'மகிழ்ச்சி');
      case MoodCategory.anxious:
        return _tr(lang, en: 'Anxious', si: 'නිදුක්', ta: 'கவலை');
      case MoodCategory.upset:
        return _tr(lang, en: 'Upset', si: 'දුක්', ta: 'வருத்தம்');
      case MoodCategory.angry:
        return _tr(lang, en: 'Angry', si: 'රිදවිල්ල', ta: 'கோபம்');
      case MoodCategory.inPain:
        return _tr(lang, en: 'In Pain', si: 'වේදනාව', ta: 'வலி');
    }
  }

  /// Hex color for UI display (per PRD color palette — no red for non-emergency).
  String get colorHex {
    switch (this) {
      case MoodCategory.calm: return '#00897B'; // teal
      case MoodCategory.happy: return '#4CAF50'; // green
      case MoodCategory.anxious: return '#FFC107'; // amber
      case MoodCategory.upset: return '#FF9800'; // orange
      case MoodCategory.angry: return '#E65100'; // deep orange
      case MoodCategory.inPain: return '#7B1FA2'; // purple
    }
  }
}

// ── Enum: Trigger Category ──

enum TriggerCategory {
  loudNoise,
  brightLight,
  crowd,
  transitionDenied,
  physicalDiscomfort,
  tired,
  hungry,
  thirsty,
  overheated,
  unknown;

  static TriggerCategory fromString(String key) {
    return TriggerCategory.values.firstWhere(
      (v) => v.storageKey == key,
      orElse: () => TriggerCategory.unknown,
    );
  }

  String get storageKey {
    switch (this) {
      case TriggerCategory.loudNoise: return 'loud_noise';
      case TriggerCategory.brightLight: return 'bright_light';
      case TriggerCategory.crowd: return 'crowd';
      case TriggerCategory.transitionDenied: return 'transition_denied';
      case TriggerCategory.physicalDiscomfort: return 'physical_discomfort';
      case TriggerCategory.tired: return 'tired';
      case TriggerCategory.hungry: return 'hungry';
      case TriggerCategory.thirsty: return 'thirsty';
      case TriggerCategory.overheated: return 'overheated';
      case TriggerCategory.unknown: return 'unknown';
    }
  }

  String label(String lang) {
    switch (this) {
      case TriggerCategory.loudNoise:
        return _tr(lang, en: 'Loud noise', si: 'හයි සව්', ta: 'சத்தம்');
      case TriggerCategory.brightLight:
        return _tr(lang, en: 'Bright light', si: 'දීප්ත ආලෝකය', ta: 'பிரகாசமான விளக்கு');
      case TriggerCategory.crowd:
        return _tr(lang, en: 'Crowd', si: 'ජනකාය', ta: 'கூட்டம்');
      case TriggerCategory.transitionDenied:
        return _tr(lang, en: 'Transition denied', si: ' මාරුව ප්‍රතික්ෂේප විය', ta: 'மாற்றம் மறுக்கப்பட்டது');
      case TriggerCategory.physicalDiscomfort:
        return _tr(lang, en: 'Physical discomfort', si: 'ශාරීරික අසවාව', ta: 'உடல் அசௌகரியம்');
      case TriggerCategory.tired:
        return _tr(lang, en: 'Tired', si: 'දැවටිල්ල', ta: 'சோர்வு');
      case TriggerCategory.hungry:
        return _tr(lang, en: 'Hungry', si: 'බඩගිනි', ta: 'பசி');
      case TriggerCategory.thirsty:
        return _tr(lang, en: 'Thirsty', si: 'බොරැව', ta: 'தாகம்');
      case TriggerCategory.overheated:
        return _tr(lang, en: 'Overheated', si: 'උණුසුම්', ta: 'கட்டவிழிப்பு');
      case TriggerCategory.unknown:
        return _tr(lang, en: 'Unknown', si: 'නොදන්නා', ta: 'தெரியவில்லை');
    }
  }
}

// ── Enum: Resolution Category ──

enum ResolutionCategory {
  quietSpace,
  deepPressure,
  waterSnack,
  movement,
  distraction,
  timeWaited,
  medication,
  other;

  static ResolutionCategory fromString(String key) {
    return ResolutionCategory.values.firstWhere(
      (v) => v.storageKey == key,
      orElse: () => ResolutionCategory.other,
    );
  }

  String get storageKey {
    switch (this) {
      case ResolutionCategory.quietSpace: return 'quiet_space';
      case ResolutionCategory.deepPressure: return 'deep_pressure';
      case ResolutionCategory.waterSnack: return 'water_snack';
      case ResolutionCategory.movement: return 'movement';
      case ResolutionCategory.distraction: return 'distraction';
      case ResolutionCategory.timeWaited: return 'time_waited';
      case ResolutionCategory.medication: return 'medication';
      case ResolutionCategory.other: return 'other';
    }
  }

  String label(String lang) {
    switch (this) {
      case ResolutionCategory.quietSpace:
        return _tr(lang, en: 'Quiet space', si: 'නිහඬ ස්ථානය', ta: 'அமைதியான இடம்');
      case ResolutionCategory.deepPressure:
        return _tr(lang, en: 'Deep pressure', si: 'ගැඹුරු පීඩනය', ta: 'ஆழமான அழுத்தம்');
      case ResolutionCategory.waterSnack:
        return _tr(lang, en: 'Water or snack', si: 'වතුර හෝ කෑම', ta: 'தண்ணீர் அல்லது உணவு');
      case ResolutionCategory.movement:
        return _tr(lang, en: 'Movement', si: 'චලනය', ta: 'அசைவு');
      case ResolutionCategory.distraction:
        return _tr(lang, en: 'Distraction', si: 'විකර්ෂණය', ta: 'கவனத்திசைதிருப்பல்');
      case ResolutionCategory.timeWaited:
        return _tr(lang, en: 'Waited it out', si: 'කාලය ගත කළා', ta: 'காத்திருந்தோம்');
      case ResolutionCategory.medication:
        return _tr(lang, en: 'Medication', si: 'බෙහෙත්', ta: 'மருந்து');
      case ResolutionCategory.other:
        return _tr(lang, en: 'Other', si: 'වෙනත්', ta: 'வேறு');
    }
  }
}

// ── Translation helper ──

String _tr(
  String lang, {
  required String en,
  required String si,
  required String ta,
}) {
  switch (lang) {
    case 'si':
      return si;
    case 'ta':
      return ta;
    case 'en':
    default:
      return en;
  }
}
