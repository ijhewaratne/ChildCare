// /lib/models/child_profile_model.dart
// Agent B: Data contract for child profile (identity + crisis info).
// Agent C imports this. Do NOT modify field names without updating Agent C.

import 'dart:convert';

/// Represents a single child's configuration.
///
/// In Phase 1, only one profile is supported. The active profile ID
/// is stored in [AppSettingsModel.profileId].
///
/// Crisis triggers and sensory preferences are stored as JSON strings
/// in SQLite for flexibility without schema migrations.
class ChildProfileModel {
  final int? id;
  final String name;
  final String? preferredName;
  final String? photoPath;
  final String? birthDate; // ISO 8601: YYYY-MM-DD
  final String primaryLanguage; // 'en', 'si', 'ta'
  final String? secondaryLanguage;
  final List<String> crisisTriggers; // Parsed from JSON
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? emergencyContactRelationship;
  final Map<String, List<String>> sensoryPreferences; // {likes: [], dislikes: []}
  final String? crisisCardNote;
  final DateTime dateCreated;
  final DateTime dateModified;

  const ChildProfileModel({
    this.id,
    required this.name,
    this.preferredName,
    this.photoPath,
    this.birthDate,
    required this.primaryLanguage,
    this.secondaryLanguage,
    this.crisisTriggers = const [],
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.emergencyContactRelationship,
    this.sensoryPreferences = const {},
    this.crisisCardNote,
    required this.dateCreated,
    required this.dateModified,
  });

  /// Deserialize from SQLite row map.
  factory ChildProfileModel.fromMap(Map<String, dynamic> map) {
    // Safely parse JSON fields with fallbacks for malformed data.
    List<String> _parseTriggers(dynamic raw) {
      if (raw == null) return [];
      try {
        final decoded = jsonDecode(raw as String);
        if (decoded is List) return decoded.cast<String>();
      } catch (_) {}
      return [];
    }

    Map<String, List<String>> _parseSensory(dynamic raw) {
      if (raw == null) return {};
      try {
        final decoded = jsonDecode(raw as String);
        if (decoded is Map) {
          return {
            'likes': (decoded['likes'] as List?)?.cast<String>() ?? [],
            'dislikes': (decoded['dislikes'] as List?)?.cast<String>() ?? [],
          };
        }
      } catch (_) {}
      return {};
    }

    DateTime _parseDate(dynamic raw) {
      if (raw == null) return DateTime.now();
      try {
        return DateTime.parse(raw as String);
      } catch (_) {
        return DateTime.now();
      }
    }

    return ChildProfileModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      preferredName: map['preferred_name'] as String?,
      photoPath: map['photo_path'] as String?,
      birthDate: map['birth_date'] as String?,
      primaryLanguage: map['primary_language'] as String,
      secondaryLanguage: map['secondary_language'] as String?,
      crisisTriggers: _parseTriggers(map['crisis_triggers_json']),
      emergencyContactName: map['emergency_contact_name'] as String?,
      emergencyContactPhone: map['emergency_contact_phone'] as String?,
      emergencyContactRelationship: map['emergency_contact_relationship'] as String?,
      sensoryPreferences: _parseSensory(map['sensory_preferences_json']),
      crisisCardNote: map['crisis_card_note'] as String?,
      dateCreated: _parseDate(map['date_created']),
      dateModified: _parseDate(map['date_modified']),
    );
  }

  /// Serialize to SQLite row map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'preferred_name': preferredName,
      'photo_path': photoPath,
      'birth_date': birthDate,
      'primary_language': primaryLanguage,
      'secondary_language': secondaryLanguage,
      'crisis_triggers_json': jsonEncode(crisisTriggers),
      'emergency_contact_name': emergencyContactName,
      'emergency_contact_phone': emergencyContactPhone,
      'emergency_contact_relationship': emergencyContactRelationship,
      'sensory_preferences_json': jsonEncode(sensoryPreferences),
      'crisis_card_note': crisisCardNote,
      'date_created': dateCreated.toIso8601String(),
      'date_modified': dateModified.toIso8601String(),
    };
  }

  /// Returns a Crisis Card display model derived from this profile.
  /// Used by CrisisCardScreen (Agent C).
  CrisisCardDisplay toCrisisCardDisplay() {
    return CrisisCardDisplay(
      childName: preferredName ?? name,
      photoPath: photoPath,
      cannotSpeakText: 'I cannot speak. Please be patient with me.',
      triggers: crisisTriggers,
      howToHelp: [
        'Give me space',
        'Speak slowly and calmly',
        'Do not touch me unexpectedly',
        'Wait for my parent or caregiver',
      ],
      emergencyContactName: emergencyContactName,
      emergencyContactPhone: emergencyContactPhone,
      emergencyContactRelationship: emergencyContactRelationship,
      additionalNote: crisisCardNote,
    );
  }

  /// Creates a copy with modified fields.
  ChildProfileModel copyWith({
    int? id,
    String? name,
    String? preferredName,
    String? photoPath,
    String? birthDate,
    String? primaryLanguage,
    String? secondaryLanguage,
    List<String>? crisisTriggers,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
    Map<String, List<String>>? sensoryPreferences,
    String? crisisCardNote,
    DateTime? dateCreated,
    DateTime? dateModified,
  }) {
    return ChildProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      preferredName: preferredName ?? this.preferredName,
      photoPath: photoPath ?? this.photoPath,
      birthDate: birthDate ?? this.birthDate,
      primaryLanguage: primaryLanguage ?? this.primaryLanguage,
      secondaryLanguage: secondaryLanguage ?? this.secondaryLanguage,
      crisisTriggers: crisisTriggers ?? this.crisisTriggers,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      emergencyContactRelationship:
          emergencyContactRelationship ?? this.emergencyContactRelationship,
      sensoryPreferences: sensoryPreferences ?? this.sensoryPreferences,
      crisisCardNote: crisisCardNote ?? this.crisisCardNote,
      dateCreated: dateCreated ?? this.dateCreated,
      dateModified: dateModified ?? DateTime.now(),
    );
  }

  /// Default starter profile used on first launch before parent configures.
  static ChildProfileModel get defaultProfile => ChildProfileModel(
        name: 'Your Child',
        preferredName: 'Child',
        primaryLanguage: 'si',
        crisisTriggers: const ['Loud noises', 'Crowded spaces'],
        dateCreated: DateTime.now(),
        dateModified: DateTime.now(),
      );

  @override
  String toString() => 'ChildProfileModel(id=$id, name=$name)';
}

// ── Embedded display model for Crisis Card ──

/// Immutable display data for the Crisis Card screen.
/// This is NOT a database model — it is derived from [ChildProfileModel].
class CrisisCardDisplay {
  final String childName;
  final String? photoPath;
  final String cannotSpeakText;
  final List<String> triggers;
  final List<String> howToHelp;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? emergencyContactRelationship;
  final String? additionalNote;

  const CrisisCardDisplay({
    required this.childName,
    this.photoPath,
    required this.cannotSpeakText,
    required this.triggers,
    required this.howToHelp,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.emergencyContactRelationship,
    this.additionalNote,
  });
}
