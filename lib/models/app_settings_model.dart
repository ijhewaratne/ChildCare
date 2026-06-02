// /lib/models/app_settings_model.dart
// Agent B: Data contract for app-wide settings and celebration milestone tracking.
// Agent C imports this. Do NOT modify field names without updating Agent C.

/// Singleton-style app settings. Always stored as row 1 in the settings table.
///
/// Celebration milestone tracking:
/// [celebrationDayCount] increments each day the app is opened.
/// When it reaches 7 and the child has tapped symbols on ≥5 days,
/// the celebration notification fires.
/// [lastOpenedDate] prevents double-counting same-day opens.
class AppSettingsModel {
  final int id; // Always 1
  final int? profileId; // FK → child_profiles.id
  final String primaryLanguage; // 'en', 'si', 'ta'
  final bool highContrast; // Default true for accessibility
  final String? pinCode; // 4-digit parent lock, null = no lock
  final int celebrationDayCount; // Days app opened (consecutive or total)
  final String? lastOpenedDate; // ISO 8601 YYYY-MM-DD
  final bool ttsEnabled; // Always false in Phase 1
  final bool analyticsEnabled; // Always false (no telemetry)
  final int dbVersion; // For migration tracking

  const AppSettingsModel({
    this.id = 1,
    this.profileId,
    this.primaryLanguage = 'si',
    this.highContrast = true,
    this.pinCode,
    this.celebrationDayCount = 0,
    this.lastOpenedDate,
    this.ttsEnabled = false,
    this.analyticsEnabled = false,
    this.dbVersion = 1,
  });

  /// Deserialize from SQLite row map.
  factory AppSettingsModel.fromMap(Map<String, dynamic> map) {
    return AppSettingsModel(
      id: map['id'] as int? ?? 1,
      profileId: map['profile_id'] as int?,
      primaryLanguage: map['primary_language'] as String? ?? 'si',
      highContrast: (map['high_contrast'] as int? ?? 1) == 1,
      pinCode: map['pin_code'] as String?,
      celebrationDayCount: map['celebration_day_count'] as int? ?? 0,
      lastOpenedDate: map['last_opened_date'] as String?,
      ttsEnabled: (map['tts_enabled'] as int? ?? 0) == 1,
      analyticsEnabled: (map['analytics_enabled'] as int? ?? 0) == 1,
      dbVersion: map['db_version'] as int? ?? 1,
    );
  }

  /// Serialize to SQLite row map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'profile_id': profileId,
      'primary_language': primaryLanguage,
      'high_contrast': highContrast ? 1 : 0,
      'pin_code': pinCode,
      'celebration_day_count': celebrationDayCount,
      'last_opened_date': lastOpenedDate,
      'tts_enabled': ttsEnabled ? 1 : 0,
      'analytics_enabled': analyticsEnabled ? 1 : 0,
      'db_version': dbVersion,
    };
  }

  /// Returns true if the PIN lock is active and the provided PIN does not match.
  bool pinRequired(String? enteredPin) {
    if (pinCode == null || pinCode!.isEmpty) return false;
    return enteredPin != pinCode;
  }

  /// Checks if today is a new day compared to lastOpenedDate.
  /// Used by Provider to decide whether to increment celebrationDayCount.
  bool get isNewDay {
    if (lastOpenedDate == null) return true;
    final today = _dateString(DateTime.now());
    return lastOpenedDate != today;
  }

  /// Checks if the celebration milestone (7 days) has been reached.
  bool get celebrationMilestoneReached => celebrationDayCount >= 7;

  /// Creates a copy with updated fields.
  AppSettingsModel copyWith({
    int? id,
    int? profileId,
    String? primaryLanguage,
    bool? highContrast,
    String? pinCode,
    int? celebrationDayCount,
    String? lastOpenedDate,
    bool? ttsEnabled,
    bool? analyticsEnabled,
    int? dbVersion,
  }) {
    return AppSettingsModel(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      primaryLanguage: primaryLanguage ?? this.primaryLanguage,
      highContrast: highContrast ?? this.highContrast,
      pinCode: pinCode ?? this.pinCode,
      celebrationDayCount: celebrationDayCount ?? this.celebrationDayCount,
      lastOpenedDate: lastOpenedDate ?? this.lastOpenedDate,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      dbVersion: dbVersion ?? this.dbVersion,
    );
  }

  static String _dateString(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  String toString() => 'AppSettingsModel(lang=$primaryLanguage, highContrast=$highContrast, celebrationDay=$celebrationDayCount)';
}
