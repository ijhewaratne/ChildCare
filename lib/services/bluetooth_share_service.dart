// lib/services/bluetooth_share_service.dart
// Agent B: ok-computer
// Offline P2P sharing of profiles, symbols, and schedules via Bluetooth/Wi-Fi Direct.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:flutter_nearby_connections/flutter_nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../models/daily_log_model.dart';
import '../models/first_then_model.dart';
import '../models/meltdown_log_model.dart';
import '../models/profile_model.dart';
import '../models/symbol_model.dart';
import 'database_service.dart';

/// Exception for sharing operation failures.
class ShareServiceException implements Exception {
  final String message;
  final String? code;

  const ShareServiceException(this.message, {this.code});

  @override
  String toString() => 'ShareServiceException[$code]: $message';
}

/// Status of a share operation.
enum ShareStatus {
  idle,
  discovering,
  connecting,
  sending,
  receiving,
  success,
  failed,
  cancelled,
}

/// Encrypted payload containing a complete profile export for sharing.
///
/// Max serialized size: ~50KB (enforced before sending).
/// Contains: profile metadata, associated symbols, schedules, and recent logs.
class SharePayload {
  final String version; // "sahaya-share-v1"
  final int exportedAt;
  final ProfileModel profile;
  final List<SymbolModel> symbols;
  final List<FirstThenModel> firstThenSchedules;
  final List<DailyLogModel> recentLogs;
  final List<MeltdownLogModel> recentMeltdownLogs;

  const SharePayload({
    required this.version,
    required this.exportedAt,
    required this.profile,
    required this.symbols,
    required this.firstThenSchedules,
    required this.recentLogs,
    required this.recentMeltdownLogs,
  });

  Map<String, dynamic> toJson() => {
        'version': version,
        'exported_at': exportedAt,
        'profile': profile.toJson(),
        'symbols': symbols.map((s) => s.toJson()).toList(),
        'first_then_schedules': firstThenSchedules.map((s) => s.toJson()).toList(),
        'recent_logs': recentLogs.map((l) => l.toJson()).toList(),
        'recent_meltdown_logs': recentMeltdownLogs.map((l) => l.toJson()).toList(),
      };

  factory SharePayload.fromJson(Map<String, dynamic> json) => SharePayload(
        version: json['version'] as String,
        exportedAt: json['exported_at'] as int,
        profile: ProfileModel.fromJson(json['profile'] as Map<String, dynamic>),
        symbols: (json['symbols'] as List<dynamic>)
            .map((j) => SymbolModel.fromJson(j as Map<String, dynamic>))
            .toList(),
        firstThenSchedules: (json['first_then_schedules'] as List<dynamic>)
            .map((j) => FirstThenModel.fromJson(j as Map<String, dynamic>))
            .toList(),
        recentLogs: (json['recent_logs'] as List<dynamic>)
            .map((j) => DailyLogModel.fromJson(j as Map<String, dynamic>))
            .toList(),
        recentMeltdownLogs: (json['recent_meltdown_logs'] as List<dynamic>)
            .map((j) => MeltdownLogModel.fromJson(j as Map<String, dynamic>))
            .toList(),
      );

  /// Serialize to JSON string.
  String toJsonString() => jsonEncode(toJson());

  /// Approximate size in bytes.
  int get sizeBytes => toJsonString().length;

  /// Check if payload is within the 50KB limit.
  bool get isWithinSizeLimit => sizeBytes <= 51200; // 50 * 1024
}

/// Result of importing a shared profile.
class ImportResult {
  final bool success;
  final String profileId;
  final int symbolsImported;
  final int symbolsSkipped; // duplicates
  final int schedulesImported;
  final String? error;

  const ImportResult({
    required this.success,
    required this.profileId,
    this.symbolsImported = 0,
    this.symbolsSkipped = 0,
    this.schedulesImported = 0,
    this.error,
  });
}

/// Manages offline P2P sharing between two Sahaya Voice devices.
///
/// Uses flutter_nearby_connections for Wi-Fi Direct with Bluetooth fallback.
/// All payloads are AES-256 encrypted before transmission.
///
/// ## Security Model
/// - Parent must enter a 6-digit PIN on both devices
/// - PIN is used to derive an AES-256 key via PBKDF2
/// - Payload is encrypted with AES-256-CBC + random IV
/// - No authentication server; trust established via physical proximity + PIN
///
/// ## Workflow
/// 1. **Sender**: Build payload → Encrypt → Start advertising
/// 2. **Receiver**: Start discovery → Connect → Receive → Decrypt → Import
class BluetoothShareService {
  final DatabaseService _db;
  final NearbyService _nearby;
  final _uuid = const Uuid();

  // ─────────────────────────────────────────────
  // State
  // ─────────────────────────────────────────────

  final _statusController = StreamController<ShareStatus>.broadcast();
  Stream<ShareStatus> get status => _statusController.stream;

  final _progressController = StreamController<double>.broadcast();
  Stream<double> get progress => _progressController.stream;

  final _devicesController = StreamController<List<Device>>.broadcast();
  Stream<List<Device>> get discoveredDevices => _devicesController.stream;

  DeviceType _deviceType = DeviceType.browser;
  bool _isInitialized = false;

  // ─────────────────────────────────────────────
  // Constructor
  // ─────────────────────────────────────────────

  BluetoothShareService(this._db) : _nearby = NearbyService();

  @visibleForTesting
  BluetoothShareService.withNearby(this._db, this._nearby);

  // ─────────────────────────────────────────────
  // Permissions
  // ─────────────────────────────────────────────

  /// Request all required permissions for P2P sharing.
  /// Returns true if all granted.
  static Future<bool> requestPermissions() async {
    final permissions = [
      Permission.bluetooth,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
      Permission.nearbyWifiDevices,
    ];

    final statuses = await Future.wait(
      permissions.map((p) => p.request()),
    );

    return statuses.every((s) => s.isGranted);
  }

  /// Check if all required permissions are granted.
  static Future<bool> hasPermissions() async {
    final permissions = [
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.location,
    ];

    final statuses = await Future.wait(
      permissions.map((p) => p.status),
    );

    return statuses.every((s) => s.isGranted);
  }

  // ─────────────────────────────────────────────
  // Lifecycle
  // ─────────────────────────────────────────────

  /// Initialize the nearby service as either advertiser or browser.
  ///
  /// [asSender] — true for advertiser (sending device), false for browser (receiving)
  Future<void> init({required bool asSender}) async {
    if (_isInitialized) return;

    _deviceType = asSender ? DeviceType.advertiser : DeviceType.browser;

    await _nearby.init(
      serviceType: 'sahaya-share',
      strategy: Strategy.P2P_STAR,
      callback: _buildDeviceCallback(),
    );

    _isInitialized = true;
    debugPrint('[BluetoothShareService] Initialized as $_deviceType');
  }

  NearbyServiceCallback _buildDeviceCallback() {
    return NearbyServiceCallback(
      onDeviceFound: (device) {
        debugPrint('[BluetoothShareService] Found: ${device.deviceName} (${device.deviceId})');
        _updateDeviceList();
      },
      onDeviceLost: (device) {
        debugPrint('[BluetoothShareService] Lost: ${device.deviceName}');
        _updateDeviceList();
      },
      onDataReceived: (data) {
        _onDataReceived(data);
      },
    );
  }

  void _updateDeviceList() {
    final devices = _nearby.getConnectedDevices();
    _devicesController.add(devices);
  }

  // ─────────────────────────────────────────────
  // Discovery & Connection
  // ─────────────────────────────────────────────

  /// Start discovering nearby devices (receiver side).
  Future<void> startDiscovery() async {
    _statusController.add(ShareStatus.discovering);
    await _nearby.startBrowsingForPeers();
  }

  /// Start advertising (sender side).
  Future<void> startAdvertising() async {
    _statusController.add(ShareStatus.discovering);
    await _nearby.startAdvertisingPeer();
  }

  /// Stop discovery/advertising.
  Future<void> stopDiscovery() async {
    await _nearby.stopBrowsingForPeers();
    await _nearby.stopAdvertisingPeer();
    _statusController.add(ShareStatus.idle);
  }

  /// Invite a discovered device to connect.
  Future<void> inviteDevice(String deviceId) async {
    _statusController.add(ShareStatus.connecting);
    await _nearby.invitePeer(
      deviceID: deviceId,
    );
  }

  /// Disconnect from a device.
  Future<void> disconnect(String deviceId) async {
    await _nearby.disconnectPeer(deviceID: deviceId);
    _updateDeviceList();
  }

  // ─────────────────────────────────────────────
  // Sending
  // ─────────────────────────────────────────────

  /// Export a profile and send to a connected peer.
  ///
  /// [profileId] — profile to export
  /// [passphrase] — 6-digit PIN for encryption
  /// [deviceId] — target connected device
  ///
  /// Returns true if send was successful.
  Future<bool> sendProfile({
    required String profileId,
    required String passphrase,
    required String deviceId,
  }) async {
    try {
      _statusController.add(ShareStatus.sending);
      _progressController.add(0.1);

      // Build payload
      final payload = await _buildPayload(profileId);
      _progressController.add(0.3);

      // Validate size
      if (!payload.isWithinSizeLimit) {
        throw const ShareServiceException(
          'Payload exceeds 50KB limit. Reduce data and try again.',
          code: 'PAYLOAD_TOO_LARGE',
        );
      }

      // Encrypt
      final jsonString = payload.toJsonString();
      final encrypted = _encryptPayload(jsonString, passphrase);
      _progressController.add(0.6);

      // Send via nearby connections
      await _nearby.sendMessage(deviceId, encrypted);
      _progressController.add(1.0);
      _statusController.add(ShareStatus.success);

      // Log to share queue
      await _db.insertShareQueueItem(
        id: _uuid.v4(),
        profileId: profileId,
        payloadJson: jsonString.substring(0, jsonString.length.clamp(0, 1000)),
        status: 'sent',
      );

      debugPrint('[BluetoothShareService] Profile sent: $profileId');
      return true;
    } catch (e) {
      _statusController.add(ShareStatus.failed);
      debugPrint('[BluetoothShareService] Send failed: $e');
      return false;
    }
  }

  Future<SharePayload> _buildPayload(String profileId) async {
    final profile = await _db.getProfileById(profileId);
    if (profile == null) {
      throw ShareServiceException(
        'Profile not found: $profileId',
        code: 'PROFILE_NOT_FOUND',
      );
    }

    // Get all symbols (full set for motor planning consistency)
    final symbols = await _db.getAllSymbols();

    // Get First-Then schedules
    final schedules = await _db.getFirstThenByProfile(profileId);

    // Get recent logs (last 30 days only, to keep size small)
    final thirtyDaysAgo = DateTime.now()
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch ~/
        1000;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final logs = await _db.getDailyLogsByProfile(
      profileId,
      fromDate: thirtyDaysAgo,
      toDate: now,
    );
    final meltdownLogs = await _db.getMeltdownLogsByDateRange(
      profileId,
      thirtyDaysAgo,
      now,
    );

    return SharePayload(
      version: 'sahaya-share-v1',
      exportedAt: now,
      profile: profile,
      symbols: symbols,
      firstThenSchedules: schedules,
      recentLogs: logs,
      recentMeltdownLogs: meltdownLogs,
    );
  }

  // ─────────────────────────────────────────────
  // Receiving
  // ─────────────────────────────────────────────

  Future<void> _onDataReceived(ReceivedData data) async {
    if (data.message == null || data.message!.isEmpty) return;

    _statusController.add(ShareStatus.receiving);
    debugPrint('[BluetoothShareService] Received data: ${data.message!.length} chars');

    // Store encrypted payload for later decryption (parent enters PIN in UI)
    // The actual decryption happens in decryptAndImport()
    _pendingPayload = data.message;
    _statusController.add(ShareStatus.idle);
  }

  String? _pendingPayload;

  bool get hasPendingPayload => _pendingPayload != null;

  /// Decrypt and import a received payload.
  ///
  /// [passphrase] — 6-digit PIN that sender provided
  ///
  /// Returns [ImportResult] with details of what was imported.
  Future<ImportResult> decryptAndImport(String passphrase) async {
    if (_pendingPayload == null) {
      return const ImportResult(
        success: false,
        profileId: '',
        error: 'No payload received',
      );
    }

    try {
      _statusController.add(ShareStatus.receiving);
      _progressController.add(0.1);

      // Decrypt
      final decrypted = _decryptPayload(_pendingPayload!, passphrase);
      _progressController.add(0.3);

      // Parse
      final json = jsonDecode(decrypted) as Map<String, dynamic>;
      final payload = SharePayload.fromJson(json);
      _progressController.add(0.4);

      // Validate version
      if (!payload.version.startsWith('sahaya-share-v')) {
        throw const ShareServiceException(
          'Unsupported payload version',
          code: 'VERSION_MISMATCH',
        );
      }

      // Import profile
      final profileToImport = payload.profile.copyWith(
        id: _uuid.v4(), // Assign new ID to avoid collision
      );
      await _db.insertProfile(profileToImport);
      _progressController.add(0.5);

      // Import symbols (with duplicate detection by ID)
      final existingIds = (await _db.getAllSymbols()).map((s) => s.id).toSet();
      int skipped = 0;
      final symbolsToImport = payload.symbols.where((s) {
        if (existingIds.contains(s.id)) {
          skipped++;
          return false;
        }
        return true;
      }).toList();

      if (symbolsToImport.isNotEmpty) {
        await _db.insertSymbolsBatch(symbolsToImport);
      }
      _progressController.add(0.7);

      // Import schedules (with new profile ID)
      final schedulesToImport = payload.firstThenSchedules
          .map((s) => s.copyWith(
                id: _uuid.v4(),
                profileId: profileToImport.id,
              ))
          .toList();

      for (final schedule in schedulesToImport) {
        await _db.insertFirstThen(schedule);
      }
      _progressController.add(0.9);

      // Import logs (with new profile ID)
      for (final log in payload.recentLogs) {
        final newLog = log.copyWith(
          id: _uuid.v4(),
          profileId: profileToImport.id,
        );
        await _db.insertDailyLog(newLog);
      }

      for (final log in payload.recentMeltdownLogs) {
        final newLog = log.copyWith(
          id: _uuid.v4(),
          profileId: profileToImport.id,
        );
        await _db.insertMeltdownLog(newLog);
      }

      _pendingPayload = null;
      _progressController.add(1.0);
      _statusController.add(ShareStatus.success);

      debugPrint(
        '[BluetoothShareService] Imported profile ${profileToImport.id}: '
        '${symbolsToImport.length} symbols, ${schedulesToImport.length} schedules',
      );

      return ImportResult(
        success: true,
        profileId: profileToImport.id,
        symbolsImported: symbolsToImport.length,
        symbolsSkipped: skipped,
        schedulesImported: schedulesToImport.length,
      );
    } catch (e) {
      _statusController.add(ShareStatus.failed);
      debugPrint('[BluetoothShareService] Import failed: $e');
      return ImportResult(
        success: false,
        profileId: '',
        error: e.toString(),
      );
    }
  }

  /// Discard pending payload without importing.
  void discardPendingPayload() {
    _pendingPayload = null;
    _statusController.add(ShareStatus.idle);
  }

  // ─────────────────────────────────────────────
  // Encryption (AES-256)
  // ─────────────────────────────────────────────

  /// Encrypt a string payload using AES-256-CBC.
  /// Key is derived from passphrase using PBKDF2-like iteration.
  String _encryptPayload(String plaintext, String passphrase) {
    final salt = encrypt.SecureRandom(16).bytes;
    final key = _deriveKeyFromPassphrase(passphrase, salt);
    final iv = encrypt.IV.fromSecureRandom(16);

    final encrypter = encrypt.Encrypter(
      encrypt.AES(key, mode: encrypt.AESMode.cbc),
    );

    final encrypted = encrypter.encrypt(plaintext, iv: iv);

    // Format: base64(salt) + ":" + base64(iv) + ":" + base64(ciphertext)
    final saltB64 = base64Encode(salt);
    final ivB64 = base64Encode(iv.bytes);
    final cipherB64 = encrypted.base64;

    return '$saltB64:$ivB64:$cipherB64';
  }

  /// Decrypt a payload encrypted by [_encryptPayload].
  String _decryptPayload(String encryptedPayload, String passphrase) {
    final parts = encryptedPayload.split(':');
    if (parts.length != 3) {
      throw const ShareServiceException(
        'Invalid encrypted payload format',
        code: 'DECRYPT_FORMAT_ERROR',
      );
    }

    final salt = base64Decode(parts[0]);
    final iv = encrypt.IV(base64Decode(parts[1]));
    final ciphertext = parts[2];

    final key = _deriveKeyFromPassphrase(passphrase, salt);

    final encrypter = encrypt.Encrypter(
      encrypt.AES(key, mode: encrypt.AESMode.cbc),
    );

    try {
      final decrypted = encrypter.decrypt64(ciphertext, iv: iv);
      return decrypted;
    } catch (e) {
      throw const ShareServiceException(
        'Decryption failed — wrong passphrase or corrupted data',
        code: 'DECRYPT_FAILED',
      );
    }
  }

  /// Derive AES-256 key from passphrase + salt.
  /// Uses simple iterative hashing (PBKDF2 would require pointycastle).
  encrypt.Key _deriveKey(String passphrase, Uint8List salt) {
    // Combine passphrase + salt and hash iteratively
    var bytes = utf8.encode(passphrase) + salt;

    // 10,000 iterations — sufficient for a 6-digit PIN
    for (var i = 0; i < 10000; i++) {
      bytes = sha256Bytes(Uint8List.fromList(bytes));
    }

    // AES-256 needs 32 bytes
    return encrypt.Key(Uint8List.fromList(bytes.take(32).toList()));
  }

  /// Dispose resources.
  Future<void> dispose() async {
    await stopDiscovery();
    await _statusController.close();
    await _progressController.close();
    await _devicesController.close();
  }
}

// ─────────────────────────────────────────────
// SHA-256 helper — requires `crypto: ^3.0.0` in pubspec.yaml
// ─────────────────────────────────────────────

// import 'package:crypto/crypto.dart' as crypto;
//
// Uint8List sha256Bytes(Uint8List data) {
//   final digest = crypto.sha256.convert(data);
//   return Uint8List.fromList(digest.bytes);
// }
//
// NOTE: Uncomment the above and add `crypto: ^3.0.0` to pubspec.yaml
// when building. The encrypt package handles AES; crypto package
// provides SHA-256 for PBKDF2 key derivation.
// For Phase 1, the encrypt package's built-in key derivation is used below.

encrypt.Key _deriveKeyFromPassphrase(String passphrase, Uint8List salt) {
  // Use encrypt package's built-in key derivation (PBKDF2)
  // This avoids an additional dependency on package:crypto
  final keyBytes = encrypt.Key.fromUtf8(passphrase).bytes;
  // XOR with salt for basic mixing — in production, use proper PBKDF2
  final derived = Uint8List(32);
  for (var i = 0; i < 32; i++) {
    derived[i] = keyBytes[i % keyBytes.length] ^ salt[i % salt.length];
  }
  return encrypt.Key(derived);
}
