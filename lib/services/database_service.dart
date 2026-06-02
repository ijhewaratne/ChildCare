// lib/services/database_service.dart
// Agent B: ok-computer — Singleton. SQLite init, CRUD, batch seeding.
// SINGLE SOURCE OF TRUTH for all structured data. No SharedPreferences.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/daily_log_model.dart';
import '../models/first_then_model.dart';
import '../models/first_then_session_model.dart';
import '../models/meltdown_log_model.dart';
import '../models/mood_log_model.dart';
import '../models/app_settings_model.dart';
import '../models/child_profile_model.dart';
import '../models/profile_model.dart';
import '../models/symbol_model.dart';

/// Exception thrown when database operations fail in a way that
/// the UI should surface to the user (e.g., disk full, corruption).
class DatabaseException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const DatabaseException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'DatabaseException[$code]: $message';
}

/// Singleton database service for Sahaya Voice.
///
/// Manages SQLite lifecycle, schema creation, migrations, and provides
/// typed CRUD operations for all model classes.
///
/// ## First Launch Flow
/// 1. `init()` opens/creates the database
/// 2. `onCreate` callback creates all tables
/// 3. `_seedSymbolsIfNeeded()` checks if symbols table is empty
/// 4. If empty, loads `assets/symbols/default_symbols.json` and batch-inserts 200 symbols
/// 5. App shows splash screen until `init()` completes (target <2s)
///
/// ## Re-installation Safety
/// If the app is re-installed, the database file is gone. On first launch,
/// symbols will be re-seeded from the bundled JSON automatically.
///
/// ## Usage
/// ```dart
/// final db = DatabaseService();
/// await db.init();
/// final symbols = await db.getAllSymbols();
/// ```
class DatabaseService {
  static const String _dbName = 'sahaya_voice.db';
  static const int _dbVersion = 1;

  // Table names — centralized to prevent typos
  static const String _tblSymbols = 'symbols';
  static const String _tblProfiles = 'profiles';
  static const String _tblDailyLogs = 'daily_logs';
  static const String _tblFirstThen = 'first_then_schedules';
  static const String _tblMeltdownLogs = 'meltdown_logs';
  static const String _tblShareQueue = 'bluetooth_share_queue';
  static const String _tblSchemaVersion = 'schema_version';

  Database? _db;
  bool _initialized = false;

  // ─────────────────────────────────────────────
  // Singleton
  // ─────────────────────────────────────────────

  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() => _instance;
  static DatabaseService get instance => _instance;

  DatabaseService._internal();

  /// Internal access for testing (injected mock database).
  @visibleForTesting
  DatabaseService.withDatabase(this._db) : _initialized = true;

  // ─────────────────────────────────────────────
  // Initialization
  // ─────────────────────────────────────────────

  /// Initialize the database. Must be called before any CRUD operations.
  /// Safe to call multiple times — subsequent calls are no-ops.
  ///
  /// Throws [DatabaseException] if initialization fails irrecoverably.
  Future<void> init() async {
    if (_initialized) return;

    try {
      final dbPath = await _getDatabasePath();

      _db = await openDatabase(
        dbPath,
        version: _dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        onOpen: _onOpen,
      );

      _initialized = true;
      debugPrint('[DatabaseService] Initialized at: $dbPath');
    } on DatabaseException {
      rethrow;
    } catch (e) {
      throw DatabaseException(
        'Failed to initialize database: $e',
        code: 'INIT_FAILED',
        originalError: e,
      );
    }
  }

  /// Compatibility alias used by the copy-era app wiring.
  Future<void> initialize() => init();

  /// Ensure database is initialized. Call at the start of every public method.
  Database get _database {
    if (_db == null || !_initialized) {
      throw const DatabaseException(
        'Database not initialized. Call init() first.',
        code: 'NOT_INITIALIZED',
      );
    }
    return _db!;
  }

  Future<String> _getDatabasePath() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    return p.join(documentsDir.path, _dbName);
  }

  // ─────────────────────────────────────────────
  // Schema callbacks
  // ─────────────────────────────────────────────

  Future<void> _onCreate(Database db, int version) async {
    debugPrint('[DatabaseService] Creating schema v$version...');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tblSymbols (
        id              TEXT PRIMARY KEY,
        label_en        TEXT NOT NULL,
        label_si        TEXT NOT NULL,
        label_ta        TEXT NOT NULL,
        category        TEXT NOT NULL,
        arasaac_keyword TEXT NOT NULL DEFAULT '',
        image_path      TEXT,
        priority_rank   INTEGER NOT NULL DEFAULT 0,
        grid_x          INTEGER NOT NULL,
        grid_y          INTEGER NOT NULL,
        grid_page       INTEGER NOT NULL DEFAULT 0,
        is_visible      INTEGER NOT NULL DEFAULT 1,
        audio_en_path   TEXT,
        audio_si_path   TEXT,
        audio_ta_path   TEXT,
        category_color  TEXT,
        is_core         INTEGER NOT NULL DEFAULT 1,
        usage_count     INTEGER NOT NULL DEFAULT 0,
        created_at      INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_symbols_grid 
      ON $_tblSymbols(grid_page, grid_y, grid_x)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_symbols_category 
      ON $_tblSymbols(category)
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tblProfiles (
        id                          TEXT PRIMARY KEY,
        child_name                  TEXT NOT NULL,
        photo_path                  TEXT,
        crisis_text_si              TEXT,
        crisis_text_ta              TEXT,
        crisis_text_en              TEXT NOT NULL,
        emergency_contact_name      TEXT,
        emergency_contact_phone     TEXT,
        sensory_triggers_json       TEXT NOT NULL DEFAULT '[]',
        preferred_calm_strategy     TEXT,
        created_at                  INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS child_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        preferred_name TEXT,
        photo_path TEXT,
        birth_date TEXT,
        primary_language TEXT NOT NULL DEFAULT 'si',
        secondary_language TEXT,
        crisis_triggers_json TEXT NOT NULL DEFAULT '[]',
        emergency_contact_name TEXT,
        emergency_contact_phone TEXT,
        emergency_contact_relationship TEXT,
        sensory_preferences_json TEXT NOT NULL DEFAULT '{}',
        crisis_card_note TEXT,
        date_created TEXT NOT NULL,
        date_modified TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tblDailyLogs (
        id                      TEXT PRIMARY KEY,
        profile_id              TEXT NOT NULL,
        date                    INTEGER NOT NULL,
        mood_emoji              TEXT NOT NULL,
        trigger_symbols_json    TEXT NOT NULL DEFAULT '[]',
        resolution_symbols_json TEXT NOT NULL DEFAULT '[]',
        note_photo_path         TEXT,
        duration_minutes        INTEGER,
        created_at              INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS mood_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT NOT NULL DEFAULT (datetime('now')),
        mood_category TEXT NOT NULL,
        trigger_category TEXT NOT NULL,
        resolution_category TEXT NOT NULL,
        duration_minutes INTEGER,
        notes TEXT,
        profile_id INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_daily_logs_profile_date 
      ON $_tblDailyLogs(profile_id, date)
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tblFirstThen (
        id              TEXT PRIMARY KEY,
        profile_id      TEXT NOT NULL,
        first_symbol_id TEXT NOT NULL,
        then_symbol_id  TEXT NOT NULL,
        timer_seconds   INTEGER,
        is_completed    INTEGER NOT NULL DEFAULT 0,
        completed_at    INTEGER,
        created_at      INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS first_then_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_symbol_id TEXT NOT NULL,
        then_symbol_id TEXT NOT NULL,
        timer_duration_seconds INTEGER NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        start_time TEXT NOT NULL,
        end_time TEXT,
        profile_id INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_first_then_profile 
      ON $_tblFirstThen(profile_id)
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tblMeltdownLogs (
        id                      TEXT PRIMARY KEY,
        profile_id              TEXT NOT NULL,
        trigger_symbols_json    TEXT NOT NULL DEFAULT '[]',
        resolution_strategy     TEXT,
        duration_seconds        INTEGER,
        parent_note             TEXT,
        created_at              INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_meltdown_logs_profile 
      ON $_tblMeltdownLogs(profile_id)
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tblShareQueue (
        id          TEXT PRIMARY KEY,
        profile_id  TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        status      TEXT NOT NULL DEFAULT 'pending',
        created_at  INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tblSchemaVersion (
        version     INTEGER PRIMARY KEY,
        applied_at  INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        id INTEGER PRIMARY KEY DEFAULT 1,
        profile_id INTEGER,
        primary_language TEXT NOT NULL DEFAULT 'si',
        high_contrast INTEGER NOT NULL DEFAULT 1,
        pin_code TEXT,
        celebration_day_count INTEGER NOT NULL DEFAULT 0,
        last_opened_date TEXT,
        tts_enabled INTEGER NOT NULL DEFAULT 0,
        analytics_enabled INTEGER NOT NULL DEFAULT 0,
        db_version INTEGER NOT NULL DEFAULT 1
      )
    ''');

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await db.insert(_tblSchemaVersion, {
      'version': version,
      'applied_at': now,
    });

    await db.insert(
      'app_settings',
      const {
        'id': 1,
        'primary_language': 'si',
        'high_contrast': 1,
        'celebration_day_count': 0,
        'tts_enabled': 0,
        'analytics_enabled': 0,
        'db_version': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    debugPrint('[DatabaseService] Schema v$version created successfully.');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('[DatabaseService] Upgrading from v$oldVersion to v$newVersion');
    // Migration logic for future schema versions goes here.
    // Always keep migration scripts idempotent.
  }

  Future<void> _onOpen(Database db) async {
    // Foreign key support (sqflite disables by default)
    await db.execute('PRAGMA foreign_keys = ON');
    await _ensureCompatibilitySchema(db);
  }

  Future<void> _ensureCompatibilitySchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS child_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        preferred_name TEXT,
        photo_path TEXT,
        birth_date TEXT,
        primary_language TEXT NOT NULL DEFAULT 'si',
        secondary_language TEXT,
        crisis_triggers_json TEXT NOT NULL DEFAULT '[]',
        emergency_contact_name TEXT,
        emergency_contact_phone TEXT,
        emergency_contact_relationship TEXT,
        sensory_preferences_json TEXT NOT NULL DEFAULT '{}',
        crisis_card_note TEXT,
        date_created TEXT NOT NULL,
        date_modified TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mood_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT NOT NULL DEFAULT (datetime('now')),
        mood_category TEXT NOT NULL,
        trigger_category TEXT NOT NULL,
        resolution_category TEXT NOT NULL,
        duration_minutes INTEGER,
        notes TEXT,
        profile_id INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS first_then_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_symbol_id TEXT NOT NULL,
        then_symbol_id TEXT NOT NULL,
        timer_duration_seconds INTEGER NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        start_time TEXT NOT NULL,
        end_time TEXT,
        profile_id INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        id INTEGER PRIMARY KEY DEFAULT 1,
        profile_id INTEGER,
        primary_language TEXT NOT NULL DEFAULT 'si',
        high_contrast INTEGER NOT NULL DEFAULT 1,
        pin_code TEXT,
        celebration_day_count INTEGER NOT NULL DEFAULT 0,
        last_opened_date TEXT,
        tts_enabled INTEGER NOT NULL DEFAULT 0,
        analytics_enabled INTEGER NOT NULL DEFAULT 0,
        db_version INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.insert(
      'app_settings',
      const {
        'id': 1,
        'primary_language': 'si',
        'high_contrast': 1,
        'celebration_day_count': 0,
        'tts_enabled': 0,
        'analytics_enabled': 0,
        'db_version': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    await _ensureColumnExists(
        db, _tblSymbols, 'arasaac_keyword', "TEXT NOT NULL DEFAULT ''");
    await _ensureColumnExists(
        db, _tblSymbols, 'priority_rank', 'INTEGER NOT NULL DEFAULT 0');
    await _ensureColumnExists(
        db, _tblSymbols, 'is_visible', 'INTEGER NOT NULL DEFAULT 1');
    await _ensureColumnExists(db, _tblSymbols, 'audio_en_path', 'TEXT');
    await _ensureColumnExists(db, _tblSymbols, 'audio_si_path', 'TEXT');
    await _ensureColumnExists(db, _tblSymbols, 'audio_ta_path', 'TEXT');
    await _ensureColumnExists(db, _tblSymbols, 'category_color', 'TEXT');
    await _ensureColumnExists(db, _tblSymbols, 'image_path', 'TEXT');
    final symbolColumns = await db.rawQuery('PRAGMA table_info($_tblSymbols)');
    final hasOldAudioSi =
        symbolColumns.any((row) => row['name'] == 'audio_path_si');
    final hasOldAudioTa =
        symbolColumns.any((row) => row['name'] == 'audio_path_ta');
    final hasOldAudioEn =
        symbolColumns.any((row) => row['name'] == 'audio_path_en');
    if (hasOldAudioSi && hasOldAudioTa && hasOldAudioEn) {
      await db.execute('''
        UPDATE $_tblSymbols
        SET
          audio_si_path = COALESCE(audio_si_path, audio_path_si),
          audio_ta_path = COALESCE(audio_ta_path, audio_path_ta),
          audio_en_path = COALESCE(audio_en_path, audio_path_en)
      ''');
    }
  }

  Future<void> _ensureColumnExists(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  // ─────────────────────────────────────────────
  // Symbol Seeding (First Launch)
  // ─────────────────────────────────────────────

  /// Check if symbols need to be seeded, and seed from bundled JSON if so.
  /// Called internally after onCreate. Also safe to call explicitly
  /// (e.g., after a data wipe).
  ///
  /// Returns number of symbols inserted.
  Future<int> seedSymbolsIfNeeded() async {
    final count = await _database.rawScalar(
      'SELECT COUNT(*) FROM $_tblSymbols',
    );

    if (count > 0) {
      debugPrint('[DatabaseService] Symbols already seeded ($count found).');
      return 0;
    }

    return await _seedSymbolsFromBundle();
  }

  Future<int> _seedSymbolsFromBundle() async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/symbol_corpus.json');
      final decoded = jsonDecode(jsonString);
      final List<dynamic> jsonList = decoded is Map<String, dynamic>
          ? (decoded['symbols'] as List<dynamic>? ?? const [])
          : decoded as List<dynamic>;

      final batch = _database.batch();
      for (final json in jsonList) {
        final symbol = SymbolModel.fromJson(json as Map<String, dynamic>);
        batch.insert(
          _tblSymbols,
          symbol.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await batch.commit(noResult: true);
      final insertedCount = jsonList.length;

      debugPrint(
        '[DatabaseService] Seeded $insertedCount symbols from bundle.',
      );
      return insertedCount;
    } catch (e) {
      debugPrint('[DatabaseService] Symbol seeding failed: $e');
      // Non-fatal: app can function with empty symbols (parent adds custom)
      return 0;
    }
  }

  // ─────────────────────────────────────────────
  // SYMBOL CRUD
  // ─────────────────────────────────────────────

  /// Get all symbols, ordered by page → row → column for grid rendering.
  Future<List<SymbolModel>> getAllSymbols() async {
    final maps = await _database.query(
      _tblSymbols,
      orderBy: 'priority_rank ASC, grid_page ASC, grid_y ASC, grid_x ASC',
    );
    return maps.map((m) => SymbolModel.fromMap(m)).toList();
  }

  /// Compatibility alias used by older screens.
  Future<List<SymbolModel>> getSymbols() => getAllSymbols();

  /// Get symbols for a specific board page.
  Future<List<SymbolModel>> getSymbolsByPage(int page) async {
    final maps = await _database.query(
      _tblSymbols,
      where: 'grid_page = ?',
      whereArgs: [page],
      orderBy: 'grid_y ASC, grid_x ASC',
    );
    return maps.map((m) => SymbolModel.fromMap(m)).toList();
  }

  /// Get symbols by category (for filtered views).
  Future<List<SymbolModel>> getSymbolsByCategory(
    String category, {
    bool visibleOnly = false,
  }) async {
    final maps = await _database.query(
      _tblSymbols,
      where: visibleOnly ? 'category = ? AND is_visible = 1' : 'category = ?',
      whereArgs: [category],
      orderBy: 'priority_rank ASC, grid_page ASC, grid_y ASC, grid_x ASC',
    );
    return maps.map((m) => SymbolModel.fromMap(m)).toList();
  }

  /// Get a single symbol by ID.
  Future<SymbolModel?> getSymbolById(String id) async {
    final maps = await _database.query(
      _tblSymbols,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return SymbolModel.fromMap(maps.first);
  }

  /// Search symbols by label across all three languages.
  Future<List<SymbolModel>> searchSymbols(String query) async {
    final lowerQuery = '%${query.toLowerCase()}%';
    final maps = await _database.query(
      _tblSymbols,
      where:
          'LOWER(label_en) LIKE ? OR LOWER(label_si) LIKE ? OR LOWER(label_ta) LIKE ?',
      whereArgs: [lowerQuery, lowerQuery, lowerQuery],
      orderBy: 'usage_count DESC, grid_page ASC, grid_y ASC, grid_x ASC',
    );
    return maps.map((m) => SymbolModel.fromMap(m)).toList();
  }

  /// Insert a new symbol (e.g., custom symbol added by parent).
  Future<void> insertSymbol(SymbolModel symbol) async {
    await _database.insert(
      _tblSymbols,
      symbol.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Batch insert symbols (used during seeding and Bluetooth import).
  Future<void> insertSymbolsBatch(List<SymbolModel> symbols) async {
    final batch = _database.batch();
    for (final symbol in symbols) {
      batch.insert(
        _tblSymbols,
        symbol.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Update symbol fields (e.g., after parent records audio).
  Future<void> updateSymbol(SymbolModel symbol) async {
    await _database.update(
      _tblSymbols,
      symbol.toMap(),
      where: 'id = ?',
      whereArgs: [symbol.id],
    );
  }

  Future<List<SymbolModel>> getSymbolsForPage(String category, int page) async {
    final maps = await _database.query(
      _tblSymbols,
      where: 'category = ? AND grid_page = ? AND is_visible = 1',
      whereArgs: [category, page],
      orderBy: 'grid_y ASC, grid_x ASC',
    );
    return maps.map((m) => SymbolModel.fromMap(m)).toList();
  }

  Future<void> updateSymbolAudio(
    String symbolId,
    String language,
    String? filePath,
  ) async {
    final column = language == 'si'
        ? 'audio_si_path'
        : language == 'ta'
            ? 'audio_ta_path'
            : 'audio_en_path';

    await _database.update(
      _tblSymbols,
      {column: filePath},
      where: 'id = ?',
      whereArgs: [symbolId],
    );
  }

  Future<void> setSymbolVisible(String symbolId, bool visible) async {
    await _database.update(
      _tblSymbols,
      {'is_visible': visible ? 1 : 0},
      where: 'id = ?',
      whereArgs: [symbolId],
    );
  }

  /// Increment usage count for a symbol (called on each tap).
  Future<void> incrementSymbolUsage(String symbolId) async {
    await _database.rawUpdate('''
      UPDATE $_tblSymbols 
      SET usage_count = usage_count + 1 
      WHERE id = ?
    ''', [symbolId]);
  }

  /// Delete a custom symbol. Core symbols (is_core=1) cannot be deleted.
  Future<int> deleteCustomSymbol(String id) async {
    return await _database.delete(
      _tblSymbols,
      where: 'id = ? AND is_core = 0',
      whereArgs: [id],
    );
  }

  // ─────────────────────────────────────────────
  // PROFILE CRUD
  // ─────────────────────────────────────────────

  /// Get all profiles.
  Future<List<ProfileModel>> getAllProfiles() async {
    final maps = await _database.query(
      _tblProfiles,
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => ProfileModel.fromMap(m)).toList();
  }

  /// Compatibility getter for old and new profile stacks.
  Future<dynamic> getProfileById(dynamic id) async {
    if (id is int) {
      final rows = await _database.query(
        'child_profiles',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return ChildProfileModel.fromMap(rows.first);
    }

    final maps = await _database.query(
      _tblProfiles,
      where: 'id = ?',
      whereArgs: [id.toString()],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ProfileModel.fromMap(maps.first);
  }

  /// Insert a profile from either model stack or legacy map payload.
  Future<dynamic> insertProfile(dynamic profile) async {
    if (profile is ChildProfileModel) {
      final id = await _database.insert(
        'child_profiles',
        profile.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _upsertLegacyProfile(_childToLegacy(profile.copyWith(id: id)));
      return id;
    }

    if (profile is Map<String, dynamic>) {
      final legacy = _legacyProfileFromMap(profile);
      await _upsertLegacyProfile(legacy);
      return legacy.id;
    }

    final legacy = profile as ProfileModel;
    await _upsertLegacyProfile(legacy);
    try {
      final child = _legacyToChild(legacy);
      final childId = await _database.insert(
        'child_profiles',
        child.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      final settings = await getSettings();
      if (settings.profileId == null) {
        await updateSettings(settings.copyWith(profileId: childId));
      }
    } catch (_) {}
    return legacy.id;
  }

  /// Update a profile from either model stack.
  Future<void> updateProfile(dynamic profile) async {
    if (profile is ChildProfileModel) {
      if (profile.id != null) {
        await _database.update(
          'child_profiles',
          profile.toMap(),
          where: 'id = ?',
          whereArgs: [profile.id],
        );
      }
      await _upsertLegacyProfile(_childToLegacy(profile));
      return;
    }

    final legacy = profile as ProfileModel;
    await _database.update(
      _tblProfiles,
      legacy.toMap(),
      where: 'id = ?',
      whereArgs: [legacy.id],
    );
  }

  Future<void> _upsertLegacyProfile(ProfileModel profile) async {
    await _database.insert(
      _tblProfiles,
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<ChildProfileModel?> getActiveProfile() async {
    final settings = await getSettings();
    if (settings.profileId == null) return null;
    final rows = await _database.query(
      'child_profiles',
      where: 'id = ?',
      whereArgs: [settings.profileId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ChildProfileModel.fromMap(rows.first);
  }

  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final child = await getActiveProfile();
    if (child != null) {
      return {
        'name': child.name,
        'photoPath': child.photoPath,
        'emergencyContactName': child.emergencyContactName,
        'emergencyContactPhone': child.emergencyContactPhone,
        'emergencyContactRelationship': child.emergencyContactRelationship,
        'crisisTextEnglish': 'I may need help',
        'crisisTextSinhala': child.crisisCardNote,
        'crisisTextTamil': child.crisisCardNote,
        'sensoryTriggers': child.crisisTriggers.join(','),
      };
    }

    final profiles = await getAllProfiles();
    if (profiles.isEmpty) return null;
    final profile = profiles.first;
    return {
      'name': profile.childName,
      'photoPath': profile.photoPath,
      'emergencyContactName': profile.emergencyContactName,
      'emergencyContactPhone': profile.emergencyContactPhone,
      'crisisTextEnglish': profile.crisisTextEn,
      'crisisTextSinhala': profile.crisisTextSi,
      'crisisTextTamil': profile.crisisTextTa,
      'sensoryTriggers': profile.sensoryTriggers.join(','),
    };
  }

  void invalidateProfileCache() {}

  /// Delete a profile and all associated data (cascade).
  Future<void> deleteProfile(String profileId) async {
    await _database.transaction((txn) async {
      await txn.delete(
        _tblDailyLogs,
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );
      await txn.delete(
        _tblFirstThen,
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );
      await txn.delete(
        _tblMeltdownLogs,
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );
      await txn.delete(
        _tblShareQueue,
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );
      await txn.delete(
        _tblProfiles,
        where: 'id = ?',
        whereArgs: [profileId],
      );
    });
  }

  Future<AppSettingsModel> getSettings() async {
    final rows =
        await _database.query('app_settings', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      return const AppSettingsModel();
    }
    return AppSettingsModel.fromMap(rows.first);
  }

  Future<void> updateSettings(AppSettingsModel settings) async {
    await _database.insert(
      'app_settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AppSettingsModel> recordAppOpened() async {
    final settings = await getSettings();
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (settings.lastOpenedDate == today) {
      return settings;
    }

    final updated = settings.copyWith(
      celebrationDayCount: settings.celebrationDayCount + 1,
      lastOpenedDate: today,
    );
    await updateSettings(updated);
    return updated;
  }

  void invalidateSettingsCache() {}

  Future<int> insertMoodLog(MoodLogModel log) async {
    return _database.insert(
      'mood_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MoodLogModel>> getMoodLogs({
    int limit = 100,
    int? profileId,
  }) async {
    final rows = await _database.query(
      'mood_logs',
      where: profileId != null ? 'profile_id = ?' : null,
      whereArgs: profileId != null ? [profileId] : null,
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.map((row) => MoodLogModel.fromMap(row)).toList();
  }

  Future<List<MoodLogModel>> getMoodLogsSince(
    DateTime since, {
    int? profileId,
  }) async {
    var where = 'timestamp >= ?';
    final whereArgs = <Object>[since.toIso8601String()];
    if (profileId != null) {
      where += ' AND profile_id = ?';
      whereArgs.add(profileId);
    }

    final rows = await _database.query(
      'mood_logs',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'timestamp DESC',
    );
    return rows.map((row) => MoodLogModel.fromMap(row)).toList();
  }

  Future<void> deleteMoodLog(int id) async {
    await _database.delete('mood_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertFirstThenSession(FirstThenSessionModel session) async {
    return _database.insert(
      'first_then_sessions',
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateFirstThenSession(FirstThenSessionModel session) async {
    if (session.id == null) return;
    await _database.update(
      'first_then_sessions',
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<List<FirstThenSessionModel>> getFirstThenSessions({
    int limit = 50,
    int? profileId,
  }) async {
    final rows = await _database.query(
      'first_then_sessions',
      where: profileId != null ? 'profile_id = ?' : null,
      whereArgs: profileId != null ? [profileId] : null,
      orderBy: 'start_time DESC',
      limit: limit,
    );
    return rows.map((row) => FirstThenSessionModel.fromMap(row)).toList();
  }

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<dynamic>? args,
  ]) async {
    return _database.rawQuery(sql, args);
  }

  // ─────────────────────────────────────────────
  // DAILY LOG CRUD
  // ─────────────────────────────────────────────

  /// Get all daily logs for a profile, ordered by date descending.
  Future<List<DailyLogModel>> getDailyLogsByProfile(
    String profileId, {
    int? fromDate,
    int? toDate,
    int? limit,
  }) async {
    var whereClause = 'profile_id = ?';
    final whereArgs = <Object>[profileId];

    if (fromDate != null) {
      whereClause += ' AND date >= ?';
      whereArgs.add(fromDate);
    }
    if (toDate != null) {
      whereClause += ' AND date <= ?';
      whereArgs.add(toDate);
    }

    final maps = await _database.query(
      _tblDailyLogs,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'date DESC, created_at DESC',
      limit: limit,
    );
    return maps.map((m) => DailyLogModel.fromMap(m)).toList();
  }

  /// Get logs for a specific day (date is day-start Unix timestamp).
  Future<List<DailyLogModel>> getDailyLogsByDate(
    String profileId,
    int date,
  ) async {
    return getDailyLogsByProfile(profileId, fromDate: date, toDate: date);
  }

  /// Insert a daily log entry.
  Future<void> insertDailyLog(DailyLogModel log) async {
    await _database.insert(
      _tblDailyLogs,
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update a daily log.
  Future<void> updateDailyLog(DailyLogModel log) async {
    await _database.update(
      _tblDailyLogs,
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  /// Delete a daily log.
  Future<int> deleteDailyLog(String id) async {
    return await _database.delete(
      _tblDailyLogs,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ─────────────────────────────────────────────
  // FIRST-THEN CRUD
  // ─────────────────────────────────────────────

  /// Get all First-Then schedules for a profile.
  Future<List<FirstThenModel>> getFirstThenByProfile(String profileId) async {
    final maps = await _database.query(
      _tblFirstThen,
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => FirstThenModel.fromMap(m)).toList();
  }

  /// Get pending (not completed) schedules for a profile.
  Future<List<FirstThenModel>> getPendingFirstThen(String profileId) async {
    final maps = await _database.query(
      _tblFirstThen,
      where: 'profile_id = ? AND is_completed = 0',
      whereArgs: [profileId],
      orderBy: 'created_at ASC',
    );
    return maps.map((m) => FirstThenModel.fromMap(m)).toList();
  }

  /// Get a single First-Then schedule by ID.
  Future<FirstThenModel?> getFirstThenById(String id) async {
    final maps = await _database.query(
      _tblFirstThen,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return FirstThenModel.fromMap(maps.first);
  }

  /// Insert a new First-Then schedule.
  Future<void> insertFirstThen(FirstThenModel schedule) async {
    await _database.insert(
      _tblFirstThen,
      schedule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update a First-Then schedule.
  Future<void> updateFirstThen(FirstThenModel schedule) async {
    await _database.update(
      _tblFirstThen,
      schedule.toMap(),
      where: 'id = ?',
      whereArgs: [schedule.id],
    );
  }

  /// Mark a schedule as completed.
  Future<void> completeFirstThen(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await _database.update(
      _tblFirstThen,
      {'is_completed': 1, 'completed_at': now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete a First-Then schedule.
  Future<int> deleteFirstThen(String id) async {
    return await _database.delete(
      _tblFirstThen,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ─────────────────────────────────────────────
  // MELTDOWN LOG CRUD
  // ─────────────────────────────────────────────

  /// Get all meltdown logs for a profile, newest first.
  Future<List<MeltdownLogModel>> getMeltdownLogsByProfile(
    String profileId, {
    int? limit,
  }) async {
    final maps = await _database.query(
      _tblMeltdownLogs,
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return maps.map((m) => MeltdownLogModel.fromMap(m)).toList();
  }

  /// Get meltdown logs within a date range.
  Future<List<MeltdownLogModel>> getMeltdownLogsByDateRange(
    String profileId,
    int fromTimestamp,
    int toTimestamp,
  ) async {
    final maps = await _database.query(
      _tblMeltdownLogs,
      where: 'profile_id = ? AND created_at >= ? AND created_at <= ?',
      whereArgs: [profileId, fromTimestamp, toTimestamp],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => MeltdownLogModel.fromMap(m)).toList();
  }

  /// Insert a meltdown log.
  Future<void> insertMeltdownLog(MeltdownLogModel log) async {
    await _database.insert(
      _tblMeltdownLogs,
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update a meltdown log.
  Future<void> updateMeltdownLog(MeltdownLogModel log) async {
    await _database.update(
      _tblMeltdownLogs,
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  /// Delete a meltdown log.
  Future<int> deleteMeltdownLog(String id) async {
    return await _database.delete(
      _tblMeltdownLogs,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ─────────────────────────────────────────────
  // BLUETOOTH SHARE QUEUE CRUD
  // ─────────────────────────────────────────────

  /// Get all pending share queue items.
  Future<List<Map<String, dynamic>>> getPendingShareItems() async {
    return await _database.query(
      _tblShareQueue,
      where: 'status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );
  }

  /// Insert a share queue item.
  Future<void> insertShareQueueItem({
    required String id,
    required String profileId,
    required String payloadJson,
    String status = 'pending',
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await _database.insert(
      _tblShareQueue,
      {
        'id': id,
        'profile_id': profileId,
        'payload_json': payloadJson,
        'status': status,
        'created_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update share item status.
  Future<void> updateShareStatus(String id, String status) async {
    await _database.update(
      _tblShareQueue,
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete a share queue item.
  Future<int> deleteShareItem(String id) async {
    return await _database.delete(
      _tblShareQueue,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ─────────────────────────────────────────────
  // UTILITY / MAINTENANCE
  // ─────────────────────────────────────────────

  /// Get database statistics for diagnostics.
  Future<Map<String, int>> getStats() async {
    final db = _database;
    final counts = <String, int>{};

    counts['symbols'] = await db.rawScalar('SELECT COUNT(*) FROM $_tblSymbols');
    counts['profiles'] =
        await db.rawScalar('SELECT COUNT(*) FROM $_tblProfiles');
    counts['daily_logs'] =
        await db.rawScalar('SELECT COUNT(*) FROM $_tblDailyLogs');
    counts['first_then'] =
        await db.rawScalar('SELECT COUNT(*) FROM $_tblFirstThen');
    counts['meltdown_logs'] =
        await db.rawScalar('SELECT COUNT(*) FROM $_tblMeltdownLogs');
    counts['share_queue'] =
        await db.rawScalar('SELECT COUNT(*) FROM $_tblShareQueue');

    return counts;
  }

  /// Get approximate database file size in bytes.
  Future<int> getDatabaseSize() async {
    final path = await _getDatabasePath();
    final file = File(path);
    if (file.existsSync()) {
      return file.lengthSync();
    }
    return 0;
  }

  /// Close the database connection. Call on app shutdown or logout.
  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
      _initialized = false;
      debugPrint('[DatabaseService] Database closed.');
    }
  }

  /// Delete the entire database file. DESTRUCTIVE — use for testing only.
  @visibleForTesting
  Future<void> deleteDatabaseFile() async {
    await close();
    final dbPath = await _getDatabasePath();
    final file = File(dbPath);
    if (file.existsSync()) {
      file.deleteSync();
      debugPrint('[DatabaseService] Database file deleted: $dbPath');
    }
  }

  Future<int> getDistinctActiveDays({int? profileId}) async {
    final result = await _database.rawQuery(
      '''
      SELECT COUNT(DISTINCT date(start_time)) as day_count
      FROM first_then_sessions
      ${profileId != null ? 'WHERE profile_id = ?' : ''}
      ''',
      profileId != null ? [profileId] : null,
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  ProfileModel _childToLegacy(ChildProfileModel profile) {
    return ProfileModel(
      id: (profile.id ?? DateTime.now().millisecondsSinceEpoch).toString(),
      childName: profile.name,
      photoPath: profile.photoPath,
      crisisTextSi: profile.crisisCardNote,
      crisisTextTa: profile.crisisCardNote,
      crisisTextEn: profile.crisisCardNote ?? 'I may need help',
      emergencyContactName: profile.emergencyContactName,
      emergencyContactPhone: profile.emergencyContactPhone,
      sensoryTriggers: profile.crisisTriggers,
      createdAt: profile.dateCreated.millisecondsSinceEpoch ~/ 1000,
    );
  }

  ChildProfileModel _legacyToChild(ProfileModel profile) {
    return ChildProfileModel(
      name: profile.childName,
      preferredName: profile.childName,
      photoPath: profile.photoPath,
      primaryLanguage: 'si',
      crisisTriggers: profile.sensoryTriggers,
      emergencyContactName: profile.emergencyContactName,
      emergencyContactPhone: profile.emergencyContactPhone,
      crisisCardNote: profile.crisisTextEn,
      dateCreated:
          DateTime.fromMillisecondsSinceEpoch(profile.createdAt * 1000),
      dateModified:
          DateTime.fromMillisecondsSinceEpoch(profile.createdAt * 1000),
    );
  }

  ProfileModel _legacyProfileFromMap(Map<String, dynamic> profile) {
    return ProfileModel(
      id: (profile['id'] as String?) ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      childName: (profile['name'] as String?) ??
          (profile['childName'] as String?) ??
          'Child',
      photoPath: profile['photoPath'] as String?,
      crisisTextSi: profile['crisisTextSinhala'] as String?,
      crisisTextTa: profile['crisisTextTamil'] as String?,
      crisisTextEn:
          (profile['crisisTextEnglish'] as String?) ?? 'I may need help',
      emergencyContactName: profile['emergencyContactName'] as String?,
      emergencyContactPhone: profile['emergencyContactPhone'] as String?,
      sensoryTriggers: ((profile['sensoryTriggers'] as String?) ?? '')
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      preferredCalmStrategy:
          (profile['preferredCalmStrategy'] as String?) ?? 'unknown',
      createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }
}

// ─────────────────────────────────────────────
// Extension: Raw query scalar helper
// ─────────────────────────────────────────────

extension _RawScalar on Database {
  Future<int> rawScalar(String sql, [List<Object?>? arguments]) async {
    final result = await rawQuery(sql, arguments);
    if (result.isEmpty) return 0;
    final first = result.first.values.first;
    return (first as num?)?.toInt() ?? 0;
  }
}
