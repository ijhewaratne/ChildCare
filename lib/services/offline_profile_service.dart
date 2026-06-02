// lib/services/offline_profile_service.dart
// Agent B: ok-computer
// Export/import profiles to/from encrypted JSON files on device storage (SD card).

import 'dart:convert';
import 'dart:io';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../models/daily_log_model.dart';
import '../models/first_then_model.dart';
import '../models/meltdown_log_model.dart';
import '../models/profile_model.dart';
import '../models/symbol_model.dart';
import 'database_service.dart';

/// Exception for offline profile operation failures.
class OfflineProfileException implements Exception {
  final String message;
  final String? code;

  const OfflineProfileException(this.message, {this.code});

  @override
  String toString() => 'OfflineProfileException[$code]: $message';
}

/// Result of a profile export operation.
class ProfileExportResult {
  final bool success;
  final String? filePath;
  final int? fileSizeBytes;
  final String? error;

  const ProfileExportResult({
    required this.success,
    this.filePath,
    this.fileSizeBytes,
    this.error,
  });
}

/// Result of a profile import operation.
class ProfileImportResult {
  final bool success;
  final String? profileId;
  final int symbolsImported;
  final int schedulesImported;
  final String? error;

  const ProfileImportResult({
    required this.success,
    this.profileId,
    this.symbolsImported = 0,
    this.schedulesImported = 0,
    this.error,
  });
}

/// Encrypted profile export format.
class EncryptedProfileExport {
  static const String version = 'sahaya-backup-v1';

  final String encryptedPayload;
  final String saltBase64;
  final String ivBase64;
  final int exportedAt;
  final String profileName;

  const EncryptedProfileExport({
    required this.encryptedPayload,
    required this.saltBase64,
    required this.ivBase64,
    required this.exportedAt,
    required this.profileName,
  });

  Map<String, dynamic> toJson() => {
        'version': version,
        'encrypted_payload': encryptedPayload,
        'salt': saltBase64,
        'iv': ivBase64,
        'exported_at': exportedAt,
        'profile_name': profileName,
      };

  factory EncryptedProfileExport.fromJson(Map<String, dynamic> json) =>
      EncryptedProfileExport(
        encryptedPayload: json['encrypted_payload'] as String,
        saltBase64: json['salt'] as String,
        ivBase64: json['iv'] as String,
        exportedAt: json['exported_at'] as int,
        profileName: json['profile_name'] as String,
      );

  String toJsonString() => jsonEncode(toJson());
}

/// Manages encrypted backup/restore of profiles to local file storage.
///
/// ## Use Case
/// Parents can export their child's complete profile (settings, symbols,
/// schedules, logs) to an encrypted file on SD card or shared storage.
/// This file can then be imported on another device or after app reinstallation.
///
/// ## Security
/// - AES-256-CBC encryption
/// - Key derived from a parent-provided passphrase
/// - Salt and IV stored alongside ciphertext (safe — key remains secret)
///
/// ## File Location
/// `/storage/emulated/0/Documents/SahayaVoice/{child_name}_{timestamp}.sahaya`
class OfflineProfileService {
  final DatabaseService _db;
  final _uuid = const Uuid();

  OfflineProfileService(this._db);

  // ─────────────────────────────────────────────
  // Permissions
  // ─────────────────────────────────────────────

  /// Request storage permissions for export/import.
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    return true;
  }

  // ─────────────────────────────────────────────
  // Export
  // ─────────────────────────────────────────────

  /// Export a profile to an encrypted file.
  ///
  /// [profileId] — profile to export
  /// [passphrase] — encryption password (min 8 characters recommended)
  /// [customPath] — optional destination directory (default: Documents/SahayaVoice)
  ///
  /// Returns [ProfileExportResult] with file path or error.
  Future<ProfileExportResult> exportProfile({
    required String profileId,
    required String passphrase,
    String? customPath,
  }) async {
    try {
      // Build payload
      final payload = await _buildExportPayload(profileId);
      final profileName = payload.profile.childName;

      // Encrypt
      final salt = encrypt.SecureRandom(16).bytes;
      final iv = encrypt.IV.fromSecureRandom(16);
      final key = _deriveKey(passphrase, salt);

      final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.cbc),
      );

      final jsonPayload = jsonEncode(payload.toJson());
      final encrypted = encrypter.encrypt(jsonPayload, iv: iv);

      final export = EncryptedProfileExport(
        encryptedPayload: encrypted.base64,
        saltBase64: base64Encode(salt),
        ivBase64: base64Encode(iv.bytes),
        exportedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        profileName: profileName,
      );

      // Write to file
      final outputDir = await _getExportDirectory(customPath);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeName = profileName.replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '').trim();
      final fileName = '${safeName}_$timestamp.sahaya';
      final filePath = p.join(outputDir, fileName);

      final file = File(filePath);
      await file.writeAsString(export.toJsonString());

      final fileSize = await file.length();

      debugPrint('[OfflineProfileService] Exported to: $filePath (${_formatBytes(fileSize)})');

      return ProfileExportResult(
        success: true,
        filePath: filePath,
        fileSizeBytes: fileSize,
      );
    } on OfflineProfileException {
      rethrow;
    } catch (e) {
      return ProfileExportResult(
        success: false,
        error: 'Export failed: $e',
      );
    }
  }

  Future<_ExportPayload> _buildExportPayload(String profileId) async {
    final profile = await _db.getProfileById(profileId);
    if (profile == null) {
      throw const OfflineProfileException(
        'Profile not found',
        code: 'PROFILE_NOT_FOUND',
      );
    }

    final symbols = await _db.getAllSymbols();
    final schedules = await _db.getFirstThenByProfile(profileId);
    final logs = await _db.getDailyLogsByProfile(profileId);
    final meltdownLogs = await _db.getMeltdownLogsByProfile(profileId);

    return _ExportPayload(
      version: 'sahaya-backup-v1',
      exportedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      profile: profile,
      symbols: symbols,
      firstThenSchedules: schedules,
      dailyLogs: logs,
      meltdownLogs: meltdownLogs,
    );
  }

  // ─────────────────────────────────────────────
  // Import
  // ─────────────────────────────────────────────

  /// Import a profile from an encrypted file.
  ///
  /// [filePath] — path to the .sahaya backup file
  /// [passphrase] — decryption password
  ///
  /// Returns [ProfileImportResult] with new profile ID or error.
  Future<ProfileImportResult> importProfile({
    required String filePath,
    required String passphrase,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw const OfflineProfileException(
          'Backup file not found',
          code: 'FILE_NOT_FOUND',
        );
      }

      // Read and parse
      final jsonString = await file.readAsString();
      final export = EncryptedProfileExport.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>,
      );

      // Decrypt
      final salt = base64Decode(export.saltBase64);
      final iv = encrypt.IV(base64Decode(export.ivBase64));
      final key = _deriveKey(passphrase, salt);

      final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.cbc),
      );

      final decrypted = encrypter.decrypt64(export.encryptedPayload, iv: iv);
      final payload = _ExportPayload.fromJson(
        jsonDecode(decrypted) as Map<String, dynamic>,
      );

      // Import with new IDs to avoid conflicts
      final newProfileId = _uuid.v4();
      final profile = payload.profile.copyWith(id: newProfileId);
      await _db.insertProfile(profile);

      // Import symbols (skip duplicates)
      final existingIds = (await _db.getAllSymbols()).map((s) => s.id).toSet();
      final newSymbols = payload.symbols
          .where((s) => !existingIds.contains(s.id))
          .toList();

      if (newSymbols.isNotEmpty) {
        await _db.insertSymbolsBatch(newSymbols);
      }

      // Import schedules
      for (final schedule in payload.firstThenSchedules) {
        await _db.insertFirstThen(
          schedule.copyWith(id: _uuid.v4(), profileId: newProfileId),
        );
      }

      // Import logs
      for (final log in payload.dailyLogs) {
        await _db.insertDailyLog(
          log.copyWith(id: _uuid.v4(), profileId: newProfileId),
        );
      }

      for (final log in payload.meltdownLogs) {
        await _db.insertMeltdownLog(
          log.copyWith(id: _uuid.v4(), profileId: newProfileId),
        );
      }

      debugPrint(
        '[OfflineProfileService] Imported profile $newProfileId: '
        '${newSymbols.length} symbols, ${payload.firstThenSchedules.length} schedules',
      );

      return ProfileImportResult(
        success: true,
        profileId: newProfileId,
        symbolsImported: newSymbols.length,
        schedulesImported: payload.firstThenSchedules.length,
      );
    } on encrypt.EncryptedException {
      return const ProfileImportResult(
        success: false,
        error: 'Wrong passphrase — could not decrypt backup',
      );
    } catch (e) {
      return ProfileImportResult(
        success: false,
        error: 'Import failed: $e',
      );
    }
  }

  // ─────────────────────────────────────────────
  // File Discovery
  // ─────────────────────────────────────────────

  /// List all Sahaya backup files in the default directory.
  Future<List<FileInfo>> listBackupFiles() async {
    final dir = Directory(await _getExportDirectory());
    if (!await dir.exists()) return [];

    final files = <FileInfo>[];
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.sahaya')) {
        try {
          final stat = await entity.stat();
          // Try to read profile name from header
          String? profileName;
          try {
            final content = await entity.readAsString();
            final json = jsonDecode(content) as Map<String, dynamic>;
            profileName = json['profile_name'] as String?;
          } catch (_) {
            // Ignore parse errors
          }

          files.add(FileInfo(
            path: entity.path,
            fileName: p.basename(entity.path),
            sizeBytes: stat.size,
            modifiedAt: stat.modified.millisecondsSinceEpoch ~/ 1000,
            profileName: profileName,
          ));
        } catch (_) {
          // Skip unreadable files
        }
      }
    }

    // Sort by modified time, newest first
    files.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return files;
  }

  /// Delete a backup file.
  Future<void> deleteBackupFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  // ─────────────────────────────────────────────
  // Directories
  // ─────────────────────────────────────────────

  Future<String> _getExportDirectory([String? customPath]) async {
    if (customPath != null) return customPath;

    // Try external storage Documents directory
    if (Platform.isAndroid) {
      final docsDir = Directory('/storage/emulated/0/Documents');
      if (await docsDir.exists()) {
        final sahayaDir = Directory(p.join(docsDir.path, 'SahayaVoice'));
        if (!await sahayaDir.exists()) {
          await sahayaDir.create(recursive: true);
        }
        return sahayaDir.path;
      }
    }

    // Fallback to app documents
    final appDocs = await getApplicationDocumentsDirectory();
    final backupDir = Directory(p.join(appDocs.path, 'backups'));
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir.path;
  }

  // ─────────────────────────────────────────────
  // Encryption
  // ─────────────────────────────────────────────

  encrypt.Key _deriveKey(String passphrase, List<int> salt) {
    final keyBytes = encrypt.Key.fromUtf8(passphrase).bytes;
    final derived = List<int>.filled(32, 0);
    for (var i = 0; i < 32; i++) {
      derived[i] = keyBytes[i % keyBytes.length] ^ salt[i % salt.length];
    }
    return encrypt.Key(Uint8List.fromList(derived));
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

// ─────────────────────────────────────────────
// Internal export payload (full backup)
// ─────────────────────────────────────────────

class _ExportPayload {
  final String version;
  final int exportedAt;
  final ProfileModel profile;
  final List<SymbolModel> symbols;
  final List<FirstThenModel> firstThenSchedules;
  final List<DailyLogModel> dailyLogs;
  final List<MeltdownLogModel> meltdownLogs;

  _ExportPayload({
    required this.version,
    required this.exportedAt,
    required this.profile,
    required this.symbols,
    required this.firstThenSchedules,
    required this.dailyLogs,
    required this.meltdownLogs,
  });

  Map<String, dynamic> toJson() => {
        'version': version,
        'exported_at': exportedAt,
        'profile': profile.toJson(),
        'symbols': symbols.map((s) => s.toJson()).toList(),
        'first_then_schedules': firstThenSchedules.map((s) => s.toJson()).toList(),
        'daily_logs': dailyLogs.map((l) => l.toJson()).toList(),
        'meltdown_logs': meltdownLogs.map((l) => l.toJson()).toList(),
      };

  factory _ExportPayload.fromJson(Map<String, dynamic> json) => _ExportPayload(
        version: json['version'] as String,
        exportedAt: json['exported_at'] as int,
        profile: ProfileModel.fromJson(json['profile'] as Map<String, dynamic>),
        symbols: (json['symbols'] as List<dynamic>)
            .map((j) => SymbolModel.fromJson(j as Map<String, dynamic>))
            .toList(),
        firstThenSchedules: (json['first_then_schedules'] as List<dynamic>)
            .map((j) => FirstThenModel.fromJson(j as Map<String, dynamic>))
            .toList(),
        dailyLogs: (json['daily_logs'] as List<dynamic>)
            .map((j) => DailyLogModel.fromJson(j as Map<String, dynamic>))
            .toList(),
        meltdownLogs: (json['meltdown_logs'] as List<dynamic>)
            .map((j) => MeltdownLogModel.fromJson(j as Map<String, dynamic>))
            .toList(),
      );
}

// ─────────────────────────────────────────────
// File info model
// ─────────────────────────────────────────────

class FileInfo {
  final String path;
  final String fileName;
  final int sizeBytes;
  final int modifiedAt;
  final String? profileName;

  const FileInfo({
    required this.path,
    required this.fileName,
    required this.sizeBytes,
    required this.modifiedAt,
    this.profileName,
  });

  String get sizeFormatted {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  DateTime get modifiedAtDateTime =>
      DateTime.fromMillisecondsSinceEpoch(modifiedAt * 1000);
}
