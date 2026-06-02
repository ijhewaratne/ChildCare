// lib/models/profile_model.dart
// Agent B: ok-computer — STABLE (consume by Agent C)
// Child profile configuration including crisis card info and sensory triggers.

import 'dart:convert';

/// Immutable model representing one child's configuration in Sahaya Voice.
///
/// Each profile contains personalization data (name, photo), crisis information
/// for bystanders (Crisis Card), emergency contact for SOS SMS, and sensory
/// trigger preferences for the Meltdown Helper.
class ProfileModel {
  /// UUID v4 — unique identifier for this profile.
  final String id;

  /// Child's display name (e.g., "Dinu").
  final String childName;

  /// Absolute path to child's photo in app documents directory.
  /// Null if no photo has been set.
  final String? photoPath;

  /// Crisis card text in Sinhala — shown full-screen to bystanders during episodes.
  /// Should be concise: "මෙම දරුවා අවධාරණයක් අත්විඳිනවා. කරුණාකර හඳුන්නා දෙන්න."
  final String? crisisTextSi;

  /// Crisis card text in Tamil.
  final String? crisisTextTa;

  /// Crisis card text in English. This is the fallback — always non-null.
  final String crisisTextEn;

  /// Emergency contact person's name (for SOS SMS).
  final String? emergencyContactName;

  /// Emergency contact phone number (for SOS SMS).
  final String? emergencyContactPhone;

  /// JSON array of symbol IDs that are known sensory triggers for this child.
  /// e.g., '["loud_noise", "bright_lights", "crowded_place"]'
  final List<String> sensoryTriggers;

  /// Preferred calming strategy identifier.
  /// Values: "deep_breathing", "weighted_blanket", "quiet_space",
  ///         "movement_break", "water_play", "music", "hug", "unknown"
  final String preferredCalmStrategy;

  /// Unix timestamp (seconds) when this profile was created.
  final int createdAt;

  const ProfileModel({
    required this.id,
    required this.childName,
    this.photoPath,
    this.crisisTextSi,
    this.crisisTextTa,
    required this.crisisTextEn,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.sensoryTriggers = const [],
    this.preferredCalmStrategy = 'unknown',
    required this.createdAt,
  });

  // ─────────────────────────────────────────────
  // Localization helpers
  // ─────────────────────────────────────────────

  /// Get crisis card text in the requested language.
  /// Falls back through: requested lang → English → hardcoded default.
  ///
  /// [lang] must be one of: 'si' (Sinhala), 'ta' (Tamil), 'en' (English).
  String getCrisisText(String lang) {
    switch (lang.toLowerCase()) {
      case 'si':
        return crisisTextSi ?? crisisTextEn;
      case 'ta':
        return crisisTextTa ?? crisisTextEn;
      case 'en':
        return crisisTextEn;
      default:
        return crisisTextEn;
    }
  }

  /// Get child's name formatted for display.
  /// If photo exists, UI should show photo; otherwise show name with fallback icon.
  String get displayName => childName.trim();

  /// Check if emergency contact is configured (both name and phone present).
  bool get hasEmergencyContact =>
      emergencyContactName != null &&
      emergencyContactName!.isNotEmpty &&
      emergencyContactPhone != null &&
      emergencyContactPhone!.isNotEmpty;

  /// Get the emergency contact as a formatted string for SMS.
  /// e.g., "Emergency: Amma (0771234567)"
  String get emergencyContactSummary {
    if (!hasEmergencyContact) return '';
    return '$emergencyContactName ($emergencyContactPhone)';
  }

  /// Check if a specific symbol ID is a known sensory trigger for this child.
  bool isSensoryTrigger(String symbolId) => sensoryTriggers.contains(symbolId);

  // ─────────────────────────────────────────────
  // Immutability helpers (copy-with pattern)
  // ─────────────────────────────────────────────

  ProfileModel copyWith({
    String? id,
    String? childName,
    String? photoPath,
    String? crisisTextSi,
    String? crisisTextTa,
    String? crisisTextEn,
    String? emergencyContactName,
    String? emergencyContactPhone,
    List<String>? sensoryTriggers,
    String? preferredCalmStrategy,
    int? createdAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      childName: childName ?? this.childName,
      photoPath: photoPath ?? this.photoPath,
      crisisTextSi: crisisTextSi ?? this.crisisTextSi,
      crisisTextTa: crisisTextTa ?? this.crisisTextTa,
      crisisTextEn: crisisTextEn ?? this.crisisTextEn,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      sensoryTriggers: sensoryTriggers ?? this.sensoryTriggers,
      preferredCalmStrategy: preferredCalmStrategy ?? this.preferredCalmStrategy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ─────────────────────────────────────────────
  // sqflite serialization (fromMap / toMap)
  // ─────────────────────────────────────────────

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as String,
      childName: map['child_name'] as String,
      photoPath: map['photo_path'] as String?,
      crisisTextSi: map['crisis_text_si'] as String?,
      crisisTextTa: map['crisis_text_ta'] as String?,
      crisisTextEn: map['crisis_text_en'] as String,
      emergencyContactName: map['emergency_contact_name'] as String?,
      emergencyContactPhone: map['emergency_contact_phone'] as String?,
      sensoryTriggers: _parseJsonStringList(map['sensory_triggers_json']),
      preferredCalmStrategy: map['preferred_calm_strategy'] as String? ?? 'unknown',
      createdAt: map['created_at'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'child_name': childName,
      'photo_path': photoPath,
      'crisis_text_si': crisisTextSi,
      'crisis_text_ta': crisisTextTa,
      'crisis_text_en': crisisTextEn,
      'emergency_contact_name': emergencyContactName,
      'emergency_contact_phone': emergencyContactPhone,
      'sensory_triggers_json': jsonEncode(sensoryTriggers),
      'preferred_calm_strategy': preferredCalmStrategy,
      'created_at': createdAt,
    };
  }

  // ─────────────────────────────────────────────
  // JSON serialization (fromJson / toJson)
  // ─────────────────────────────────────────────

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      childName: json['child_name'] as String,
      photoPath: json['photo_path'] as String?,
      crisisTextSi: json['crisis_text_si'] as String?,
      crisisTextTa: json['crisis_text_ta'] as String?,
      crisisTextEn: json['crisis_text_en'] as String,
      emergencyContactName: json['emergency_contact_name'] as String?,
      emergencyContactPhone: json['emergency_contact_phone'] as String?,
      sensoryTriggers: (json['sensory_triggers'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          _parseJsonStringList(json['sensory_triggers_json']),
      preferredCalmStrategy: json['preferred_calm_strategy'] as String? ?? 'unknown',
      createdAt: json['created_at'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_name': childName,
      'photo_path': photoPath,
      'crisis_text_si': crisisTextSi,
      'crisis_text_ta': crisisTextTa,
      'crisis_text_en': crisisTextEn,
      'emergency_contact_name': emergencyContactName,
      'emergency_contact_phone': emergencyContactPhone,
      'sensory_triggers': sensoryTriggers,
      'preferred_calm_strategy': preferredCalmStrategy,
      'created_at': createdAt,
    };
  }

  @override
  String toString() =>
      'ProfileModel(id: $id, name: $childName, calmStrategy: $preferredCalmStrategy)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileModel &&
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
