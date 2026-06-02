// test/database_service_test.dart
// Agent B: ok-computer
// Unit tests for DatabaseService: CRUD, batch insert, schema migration.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sahaya_voice/models/daily_log_model.dart';
import 'package:sahaya_voice/models/first_then_model.dart';
import 'package:sahaya_voice/models/meltdown_log_model.dart';
import 'package:sahaya_voice/models/profile_model.dart';
import 'package:sahaya_voice/models/symbol_model.dart';
import 'package:sahaya_voice/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// ─────────────────────────────────────────────
// Mock PathProvider for testing (desktop FFI)
// ─────────────────────────────────────────────

class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final String tempPath;

  _FakePathProviderPlatform(this.tempPath);

  @override
  Future<String?> getApplicationDocumentsPath() async => tempPath;

  @override
  Future<String?> getTemporaryPath() async => p.join(tempPath, 'temp');
}

void main() {
  // Initialize FFI for desktop testing
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late String testDir;
  late DatabaseService db;

  setUpAll(() async {
    testDir = p.join(
      Directory.systemTemp.path,
      'sahaya_test_${DateTime.now().millisecondsSinceEpoch}',
    );
    await Directory(testDir).create(recursive: true);

    PathProviderPlatform.instance = _FakePathProviderPlatform(testDir);
  });

  setUp(() async {
    db = DatabaseService();
    await db.init();
  });

  tearDown(() async {
    await db.close();
  });

  tearDownAll(() async {
    // Clean up test directory
    final dir = Directory(testDir);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  // ─────────────────────────────────────────────
  // Group: Schema & Initialization
  // ─────────────────────────────────────────────

  group('Schema & Initialization', () {
    test('database initializes successfully', () async {
      final stats = await db.getStats();
      expect(stats, isA<Map<String, int>>());
      expect(stats['symbols'], 0); // No seeded symbols in test
      expect(stats['profiles'], 0);
    });

    test('double init is safe (idempotent)', () async {
      // Should not throw
      await db.init();
      await db.init();

      final stats = await db.getStats();
      expect(stats, isNotNull);
    });

    test('database file is created', () async {
      final dbPath = p.join(testDir, 'sahaya_voice.db');
      final file = File(dbPath);
      expect(await file.exists(), isTrue);
    });

    test('getDatabaseSize returns non-negative', () async {
      final size = await db.getDatabaseSize();
      expect(size, greaterThanOrEqualTo(0));
    });
  });

  // ─────────────────────────────────────────────
  // Group: Symbol CRUD
  // ─────────────────────────────────────────────

  group('Symbol CRUD', () {
    final testSymbol = SymbolModel(
      id: 'test_bathroom',
      labelEn: 'Bathroom',
      labelSi: 'බාත්‍රුම',
      labelTa: 'குளியலறை',
      category: SymbolCategory.basicNeeds,
      imagePath: '/test/symbols/bathroom.png',
      audioPathSi: null,
      audioPathTa: null,
      audioPathEn: null,
      gridX: 0,
      gridY: 0,
      gridPage: 0,
      isCore: true,
      usageCount: 0,
      createdAt: 1700000000,
    );

    test('insert and retrieve symbol', () async {
      await db.insertSymbol(testSymbol);

      final retrieved = await db.getSymbolById('test_bathroom');
      expect(retrieved, isNotNull);
      expect(retrieved!.id, 'test_bathroom');
      expect(retrieved.labelEn, 'Bathroom');
      expect(retrieved.labelSi, 'බාත්‍රුම');
      expect(retrieved.labelTa, 'குளியலறை');
      expect(retrieved.category, SymbolCategory.basicNeeds);
      expect(retrieved.gridX, 0);
      expect(retrieved.gridY, 0);
      expect(retrieved.isCore, isTrue);
    });

    test('getSymbolById returns null for non-existent', () async {
      final result = await db.getSymbolById('nonexistent');
      expect(result, isNull);
    });

    test('getAllSymbols returns ordered list', () async {
      // Insert multiple symbols with different grid positions
      for (var i = 0; i < 5; i++) {
        await db.insertSymbol(testSymbol.copyWith(
          id: 'sym_$i',
          gridX: i % 4,
          gridY: i ~/ 4,
        ));
      }

      final all = await db.getAllSymbols();
      expect(all.length, 5);

      // Verify ordering by page, row, column
      for (var i = 1; i < all.length; i++) {
        final prev = all[i - 1];
        final curr = all[i];
        final prevOrder = prev.gridPage * 100 + prev.gridY * 10 + prev.gridX;
        final currOrder = curr.gridPage * 100 + curr.gridY * 10 + curr.gridX;
        expect(currOrder, greaterThanOrEqualTo(prevOrder));
      }
    });

    test('getSymbolsByPage filters correctly', () async {
      await db.insertSymbol(testSymbol.copyWith(
        id: 'page0_sym',
        gridPage: 0,
      ));
      await db.insertSymbol(testSymbol.copyWith(
        id: 'page1_sym',
        gridPage: 1,
      ));

      final page0 = await db.getSymbolsByPage(0);
      expect(page0.length, 1);
      expect(page0.first.id, 'page0_sym');

      final page1 = await db.getSymbolsByPage(1);
      expect(page1.length, 1);
      expect(page1.first.id, 'page1_sym');
    });

    test('getSymbolsByCategory filters correctly', () async {
      await db.insertSymbol(testSymbol.copyWith(
        id: 'needs_sym',
        category: SymbolCategory.basicNeeds,
      ));
      await db.insertSymbol(testSymbol.copyWith(
        id: 'food_sym',
        category: SymbolCategory.food,
      ));

      final needs = await db.getSymbolsByCategory('basic_needs');
      expect(needs.length, 1);
      expect(needs.first.id, 'needs_sym');
    });

    test('update symbol audio path', () async {
      await db.insertSymbol(testSymbol);

      final updated = testSymbol.copyWith(audioPathSi: '/audio/test_si.m4a');
      await db.updateSymbol(updated);

      final retrieved = await db.getSymbolById('test_bathroom');
      expect(retrieved!.audioPathSi, '/audio/test_si.m4a');
    });

    test('incrementSymbolUsage increases count', () async {
      await db.insertSymbol(testSymbol);

      await db.incrementSymbolUsage('test_bathroom');
      await db.incrementSymbolUsage('test_bathroom');

      final retrieved = await db.getSymbolById('test_bathroom');
      expect(retrieved!.usageCount, 2);
    });

    test('searchSymbols finds by any language', () async {
      await db.insertSymbol(testSymbol.copyWith(
        id: 'search_test',
        labelEn: 'Water',
        labelSi: 'වතුර',
        labelTa: 'தண்ணீர்',
      ));

      final enResults = await db.searchSymbols('Water');
      expect(enResults.any((s) => s.id == 'search_test'), isTrue);

      final siResults = await db.searchSymbols('වතුර');
      expect(siResults.any((s) => s.id == 'search_test'), isTrue);

      final taResults = await db.searchSymbols('தண்ணீர்');
      expect(taResults.any((s) => s.id == 'search_test'), isTrue);
    });

    test('deleteCustomSymbol removes non-core only', () async {
      await db.insertSymbol(testSymbol.copyWith(
        id: 'core_sym',
        isCore: true,
      ));
      await db.insertSymbol(testSymbol.copyWith(
        id: 'custom_sym',
        isCore: false,
      ));

      final coreDeleted = await db.deleteCustomSymbol('core_sym');
      expect(coreDeleted, 0); // Core symbols can't be deleted
      expect(await db.getSymbolById('core_sym'), isNotNull);

      final customDeleted = await db.deleteCustomSymbol('custom_sym');
      expect(customDeleted, 1);
      expect(await db.getSymbolById('custom_sym'), isNull);
    });

    test('batch insert symbols', () async {
      final symbols = List.generate(
        50,
        (i) => testSymbol.copyWith(
          id: 'batch_$i',
          gridX: i % 4,
          gridY: (i ~/ 4) % 4,
          gridPage: i ~/ 16,
        ),
      );

      await db.insertSymbolsBatch(symbols);

      final retrieved = await db.getAllSymbols();
      expect(retrieved.length, 50);
    });

    test('symbol id collision uses replace', () async {
      await db.insertSymbol(testSymbol);
      await db.insertSymbol(testSymbol.copyWith(labelEn: 'Updated'));

      final retrieved = await db.getSymbolById('test_bathroom');
      expect(retrieved!.labelEn, 'Updated');
    });
  });

  // ─────────────────────────────────────────────
  // Group: Profile CRUD
  // ─────────────────────────────────────────────

  group('Profile CRUD', () {
    final testProfile = ProfileModel(
      id: 'profile_001',
      childName: 'Dinu',
      photoPath: null,
      crisisTextSi: 'මෙම දරුවා අවධාරණයක් අත්විඳිනවා.',
      crisisTextTa: 'இந்த குழந்தை ஒரு அவசர நிலையை எதிர்கொள்கிறது.',
      crisisTextEn: 'This child is experiencing a crisis.',
      emergencyContactName: 'Amma',
      emergencyContactPhone: '0771234567',
      sensoryTriggers: const ['loud_noise', 'bright_lights'],
      preferredCalmStrategy: 'deep_breathing',
      createdAt: 1700000000,
    );

    test('insert and retrieve profile', () async {
      await db.insertProfile(testProfile);

      final retrieved = await db.getProfileById('profile_001');
      expect(retrieved, isNotNull);
      expect(retrieved!.childName, 'Dinu');
      expect(retrieved.crisisTextEn, 'This child is experiencing a crisis.');
      expect(retrieved.emergencyContactName, 'Amma');
      expect(retrieved.emergencyContactPhone, '0771234567');
      expect(retrieved.sensoryTriggers, contains('loud_noise'));
      expect(retrieved.sensoryTriggers, contains('bright_lights'));
      expect(retrieved.preferredCalmStrategy, 'deep_breathing');
      expect(retrieved.hasEmergencyContact, isTrue);
    });

    test('getCrisisText returns correct language', () async {
      await db.insertProfile(testProfile);
      final retrieved = await db.getProfileById('profile_001');

      expect(retrieved!.getCrisisText('en'), 'This child is experiencing a crisis.');
      expect(retrieved.getCrisisText('si'), 'මෙම දරුවා අවධාරණයක් අත්විඳිනවා.');
      expect(retrieved.getCrisisText('ta'), 'இந்த குழந்தை ஒரு அவசர நிலையை எதிர்கொள்கிறது.');
      expect(retrieved.getCrisisText('unknown'), 'This child is experiencing a crisis.');
    });

    test('update profile', () async {
      await db.insertProfile(testProfile);

      final updated = testProfile.copyWith(
        childName: 'Dinu Updated',
        emergencyContactPhone: '0779999999',
      );
      await db.updateProfile(updated);

      final retrieved = await db.getProfileById('profile_001');
      expect(retrieved!.childName, 'Dinu Updated');
      expect(retrieved.emergencyContactPhone, '0779999999');
      // Other fields unchanged
      expect(retrieved.crisisTextEn, 'This child is experiencing a crisis.');
    });

    test('getAllProfiles returns list', () async {
      await db.insertProfile(testProfile);
      await db.insertProfile(testProfile.copyWith(
        id: 'profile_002',
        childName: 'Sara',
      ));

      final all = await db.getAllProfiles();
      expect(all.length, 2);
    });

    test('deleteProfile removes profile and cascades', () async {
      await db.insertProfile(testProfile);

      // Insert associated data
      await db.insertDailyLog(DailyLogModel(
        id: 'log_001',
        profileId: 'profile_001',
        date: 1700000000,
        moodEmoji: '😊',
        createdAt: 1700000000,
      ));
      await db.insertFirstThen(FirstThenModel(
        id: 'ft_001',
        profileId: 'profile_001',
        firstSymbolId: 'bath',
        thenSymbolId: 'story',
        createdAt: 1700000000,
      ));
      await db.insertMeltdownLog(MeltdownLogModel(
        id: 'ml_001',
        profileId: 'profile_001',
        createdAt: 1700000000,
      ));

      await db.deleteProfile('profile_001');

      expect(await db.getProfileById('profile_001'), isNull);
      // Verify cascade — logs should be gone
      final logs = await db.getDailyLogsByProfile('profile_001');
      expect(logs, isEmpty);
      final schedules = await db.getFirstThenByProfile('profile_001');
      expect(schedules, isEmpty);
      final meltdownLogs = await db.getMeltdownLogsByProfile('profile_001');
      expect(meltdownLogs, isEmpty);
    });

    test('profile without emergency contact', () async {
      final noContactProfile = testProfile.copyWith(
        id: 'no_contact',
        emergencyContactName: null,
        emergencyContactPhone: null,
      );
      await db.insertProfile(noContactProfile);

      final retrieved = await db.getProfileById('no_contact');
      expect(retrieved!.hasEmergencyContact, isFalse);
    });
  });

  // ─────────────────────────────────────────────
  // Group: Daily Log CRUD
  // ─────────────────────────────────────────────

  group('Daily Log CRUD', () {
    final testLog = DailyLogModel(
      id: 'log_001',
      profileId: 'profile_001',
      date: 1700000000,
      moodEmoji: '😊',
      triggerSymbols: const ['loud_noise', 'crowd'],
      resolutionSymbols: const ['quiet_space'],
      notePhotoPath: null,
      durationMinutes: 15,
      createdAt: 1700000000,
    );

    test('insert and retrieve daily log', () async {
      await db.insertDailyLog(testLog);

      final retrieved = await db.getDailyLogsByProfile('profile_001');
      expect(retrieved.length, 1);
      expect(retrieved.first.moodEmoji, '😊');
      expect(retrieved.first.triggerSymbols, contains('loud_noise'));
      expect(retrieved.first.resolutionSymbols, contains('quiet_space'));
      expect(retrieved.first.durationMinutes, 15);
    });

    test('getDailyLogsByDate filters by date range', () async {
      await db.insertDailyLog(testLog);
      await db.insertDailyLog(testLog.copyWith(
        id: 'log_002',
        date: 1700086400, // Next day
      ));

      final day1 = await db.getDailyLogsByProfile(
        'profile_001',
        fromDate: 1700000000,
        toDate: 1700000000,
      );
      expect(day1.length, 1);

      final allDays = await db.getDailyLogsByProfile(
        'profile_001',
        fromDate: 1700000000,
        toDate: 1700086400,
      );
      expect(allDays.length, 2);
    });

    test('getDailyLogsByProfile respects limit', () async {
      for (var i = 0; i < 10; i++) {
        await db.insertDailyLog(testLog.copyWith(
          id: 'log_$i',
          createdAt: 1700000000 + i,
        ));
      }

      final limited = await db.getDailyLogsByProfile('profile_001', limit: 5);
      expect(limited.length, 5);
    });

    test('update daily log', () async {
      await db.insertDailyLog(testLog);

      final updated = testLog.copyWith(moodEmoji: '😢');
      await db.updateDailyLog(updated);

      final retrieved = await db.getDailyLogsByProfile('profile_001');
      expect(retrieved.first.moodEmoji, '😢');
    });

    test('delete daily log', () async {
      await db.insertDailyLog(testLog);
      expect((await db.getDailyLogsByProfile('profile_001')).length, 1);

      await db.deleteDailyLog('log_001');
      expect((await db.getDailyLogsByProfile('profile_001')), isEmpty);
    });
  });

  // ─────────────────────────────────────────────
  // Group: First-Then CRUD
  // ─────────────────────────────────────────────

  group('First-Then CRUD', () {
    final testSchedule = FirstThenModel(
      id: 'ft_001',
      profileId: 'profile_001',
      firstSymbolId: 'bath',
      thenSymbolId: 'story',
      timerSeconds: 300,
      isCompleted: false,
      createdAt: 1700000000,
    );

    test('insert and retrieve First-Then schedule', () async {
      await db.insertFirstThen(testSchedule);

      final retrieved = await db.getFirstThenById('ft_001');
      expect(retrieved, isNotNull);
      expect(retrieved!.firstSymbolId, 'bath');
      expect(retrieved.thenSymbolId, 'story');
      expect(retrieved.timerSeconds, 300);
      expect(retrieved.isCompleted, isFalse);
      expect(retrieved.hasTimer, isTrue);
    });

    test('getFirstThenByProfile returns profile-specific', () async {
      await db.insertFirstThen(testSchedule);
      await db.insertFirstThen(testSchedule.copyWith(
        id: 'ft_002',
        profileId: 'profile_002',
        firstSymbolId: 'eat',
      ));

      final p1Schedules = await db.getFirstThenByProfile('profile_001');
      expect(p1Schedules.length, 1);
      expect(p1Schedules.first.firstSymbolId, 'bath');

      final p2Schedules = await db.getFirstThenByProfile('profile_002');
      expect(p2Schedules.length, 1);
      expect(p2Schedules.first.firstSymbolId, 'eat');
    });

    test('getPendingFirstThen filters completed', () async {
      await db.insertFirstThen(testSchedule);
      await db.insertFirstThen(testSchedule.copyWith(
        id: 'ft_done',
        isCompleted: true,
        completedAt: 1700000100,
      ));

      final pending = await db.getPendingFirstThen('profile_001');
      expect(pending.length, 1);
      expect(pending.first.id, 'ft_001');
    });

    test('completeFirstThen updates status', () async {
      await db.insertFirstThen(testSchedule);

      await db.completeFirstThen('ft_001');

      final retrieved = await db.getFirstThenById('ft_001');
      expect(retrieved!.isCompleted, isTrue);
      expect(retrieved.completedAt, isNotNull);
    });

    test('update First-Then schedule', () async {
      await db.insertFirstThen(testSchedule);

      final updated = testSchedule.copyWith(timerSeconds: 600);
      await db.updateFirstThen(updated);

      final retrieved = await db.getFirstThenById('ft_001');
      expect(retrieved!.timerSeconds, 600);
    });

    test('delete First-Then schedule', () async {
      await db.insertFirstThen(testSchedule);
      expect((await db.getFirstThenByProfile('profile_001')).length, 1);

      await db.deleteFirstThen('ft_001');
      expect((await db.getFirstThenByProfile('profile_001')), isEmpty);
    });

    test('timer display formatting', () {
      expect(
        testSchedule.timerDisplay,
        '05:00',
      );
      final noTimer = testSchedule.copyWith(timerSeconds: null);
      expect(noTimer.timerDisplay, '');
    });
  });

  // ─────────────────────────────────────────────
  // Group: Meltdown Log CRUD
  // ─────────────────────────────────────────────

  group('Meltdown Log CRUD', () {
    final testMeltdown = MeltdownLogModel(
      id: 'ml_001',
      profileId: 'profile_001',
      triggerSymbols: const ['loud_noise', 'crowded_place'],
      resolutionStrategy: 'deep_breathing',
      durationSeconds: 300,
      parentNote: 'Started after school pickup',
      createdAt: 1700000000,
    );

    test('insert and retrieve meltdown log', () async {
      await db.insertMeltdownLog(testMeltdown);

      final retrieved = await db.getMeltdownLogsByProfile('profile_001');
      expect(retrieved.length, 1);
      expect(retrieved.first.triggerSymbols, contains('loud_noise'));
      expect(retrieved.first.resolutionStrategy, 'deep_breathing');
      expect(retrieved.first.durationSeconds, 300);
      expect(retrieved.first.parentNote, 'Started after school pickup');
    });

    test('getMeltdownLogsByDateRange filters correctly', () async {
      await db.insertMeltdownLog(testMeltdown);
      await db.insertMeltdownLog(testMeltdown.copyWith(
        id: 'ml_002',
        createdAt: 1700600000, // 7 days later
      ));

      final weekLogs = await db.getMeltdownLogsByDateRange(
        'profile_001',
        1699900000,
        1700300000,
      );
      expect(weekLogs.length, 1);
    });

    test('update meltdown log', () async {
      await db.insertMeltdownLog(testMeltdown);

      final updated = testMeltdown.copyWith(
        parentNote: 'Updated note',
        durationSeconds: 600,
      );
      await db.updateMeltdownLog(updated);

      final retrieved = await db.getMeltdownLogsByProfile('profile_001');
      expect(retrieved.first.parentNote, 'Updated note');
      expect(retrieved.first.durationSeconds, 600);
    });

    test('delete meltdown log', () async {
      await db.insertMeltdownLog(testMeltdown);
      expect((await db.getMeltdownLogsByProfile('profile_001')).length, 1);

      await db.deleteMeltdownLog('ml_001');
      expect((await db.getMeltdownLogsByProfile('profile_001')), isEmpty);
    });

    test('resolution strategy enum mapping', () {
      expect(testMeltdown.resolutionStrategyEnum, ResolutionStrategy.deepBreathing);
      expect(testMeltdown.resolutionStrategyLabel, 'Deep Breathing');

      final unknown = testMeltdown.copyWith(resolutionStrategy: 'unknown');
      expect(unknown.resolutionStrategyEnum, ResolutionStrategy.unknown);
    });

    test('duration display formatting', () {
      expect(testMeltdown.durationDisplay, '5m 0s');

      final short = testMeltdown.copyWith(durationSeconds: 45);
      expect(short.durationDisplay, '45s');
    });
  });

  // ─────────────────────────────────────────────
  // Group: Bluetooth Share Queue CRUD
  // ─────────────────────────────────────────────

  group('Bluetooth Share Queue CRUD', () {
    test('insert and retrieve pending items', () async {
      await db.insertShareQueueItem(
        id: 'share_001',
        profileId: 'profile_001',
        payloadJson: '{"test": "data"}',
      );
      await db.insertShareQueueItem(
        id: 'share_002',
        profileId: 'profile_001',
        payloadJson: '{"test": "data2"}',
        status: 'sent',
      );

      final pending = await db.getPendingShareItems();
      expect(pending.length, 1);
      expect(pending.first['id'], 'share_001');
    });

    test('update share status', () async {
      await db.insertShareQueueItem(
        id: 'share_001',
        profileId: 'profile_001',
        payloadJson: '{"test": "data"}',
      );

      await db.updateShareStatus('share_001', 'sent');

      final pending = await db.getPendingShareItems();
      expect(pending.where((i) => i['id'] == 'share_001'), isEmpty);
    });

    test('delete share item', () async {
      await db.insertShareQueueItem(
        id: 'share_001',
        profileId: 'profile_001',
        payloadJson: '{"test": "data"}',
      );

      await db.deleteShareItem('share_001');
      expect(await db.getPendingShareItems(), isEmpty);
    });
  });

  // ─────────────────────────────────────────────
  // Group: Stats
  // ─────────────────────────────────────────────

  group('Database Stats', () {
    test('getStats returns counts for all tables', () async {
      // Insert data across all tables
      await db.insertSymbol(SymbolModel(
        id: 'stats_sym',
        labelEn: 'Test',
        labelSi: 'පරීක්ෂණ',
        labelTa: 'சோதனை',
        category: SymbolCategory.basicNeeds,
        imagePath: '/test.png',
        gridX: 0,
        gridY: 0,
        createdAt: 1700000000,
      ));
      await db.insertProfile(ProfileModel(
        id: 'stats_prof',
        childName: 'Test',
        crisisTextEn: 'Test crisis',
        createdAt: 1700000000,
      ));
      await db.insertDailyLog(DailyLogModel(
        id: 'stats_log',
        profileId: 'stats_prof',
        date: 1700000000,
        moodEmoji: '😊',
        createdAt: 1700000000,
      ));
      await db.insertFirstThen(FirstThenModel(
        id: 'stats_ft',
        profileId: 'stats_prof',
        firstSymbolId: 'a',
        thenSymbolId: 'b',
        createdAt: 1700000000,
      ));
      await db.insertMeltdownLog(MeltdownLogModel(
        id: 'stats_ml',
        profileId: 'stats_prof',
        createdAt: 1700000000,
      ));
      await db.insertShareQueueItem(
        id: 'stats_sq',
        profileId: 'stats_prof',
        payloadJson: '{}',
      );

      final stats = await db.getStats();
      expect(stats['symbols'], 1);
      expect(stats['profiles'], 1);
      expect(stats['daily_logs'], 1);
      expect(stats['first_then'], 1);
      expect(stats['meltdown_logs'], 1);
      expect(stats['share_queue'], 1);
    });
  });

  // ─────────────────────────────────────────────
  // Group: Edge Cases & Data Integrity
  // ─────────────────────────────────────────────

  group('Edge Cases', () {
    test('empty database returns empty lists', () async {
      expect(await db.getAllSymbols(), isEmpty);
      expect(await db.getAllProfiles(), isEmpty);
      expect(await db.getDailyLogsByProfile('any'), isEmpty);
      expect(await db.getFirstThenByProfile('any'), isEmpty);
      expect(await db.getMeltdownLogsByProfile('any'), isEmpty);
      expect(await db.getPendingShareItems(), isEmpty);
    });

    test('unicode text in all three languages', () async {
      final symbol = SymbolModel(
        id: 'unicode_test',
        labelEn: 'Water',
        labelSi: 'වතුර පිරිසිදු කරන්න',
        labelTa: 'தண்ணீர் குடிக்கவும்',
        category: SymbolCategory.basicNeeds,
        imagePath: '/test.png',
        gridX: 0,
        gridY: 0,
        createdAt: 1700000000,
      );

      await db.insertSymbol(symbol);
      final retrieved = await db.getSymbolById('unicode_test');

      expect(retrieved!.labelSi, 'වතුර පිරිසිදු කරන්න');
      expect(retrieved.labelTa, 'தண்ணீர் குடிக்கவும்');
    });

    test('json array serialization roundtrip', () async {
      final profile = ProfileModel(
        id: 'json_test',
        childName: 'Test',
        crisisTextEn: 'Crisis',
        sensoryTriggers: const ['a', 'b', 'c', 'd', 'e'],
        createdAt: 1700000000,
      );

      await db.insertProfile(profile);
      final retrieved = await db.getProfileById('json_test');

      expect(retrieved!.sensoryTriggers.length, 5);
      expect(retrieved.sensoryTriggers, contains('a'));
      expect(retrieved.sensoryTriggers, contains('e'));
    });

    test('empty json arrays handled correctly', () async {
      final profile = ProfileModel(
        id: 'empty_arrays',
        childName: 'Test',
        crisisTextEn: 'Crisis',
        sensoryTriggers: const [],
        createdAt: 1700000000,
      );

      await db.insertProfile(profile);
      final retrieved = await db.getProfileById('empty_arrays');

      expect(retrieved!.sensoryTriggers, isEmpty);
      expect(retrieved.isSensoryTrigger('anything'), isFalse);
    });

    test('symbol model extension methods', () {
      final symbols = [
        SymbolModel(id: 'a', labelEn: 'A', labelSi: 'අ', labelTa: 'அ', category: SymbolCategory.food, imagePath: '/a.png', gridX: 0, gridY: 0, gridPage: 0, createdAt: 1),
        SymbolModel(id: 'b', labelEn: 'B', labelSi: 'බ', labelTa: 'ப', category: SymbolCategory.food, imagePath: '/b.png', gridX: 1, gridY: 0, gridPage: 0, createdAt: 1),
        SymbolModel(id: 'c', labelEn: 'C', labelSi: 'ච', labelTa: 'ச', category: SymbolCategory.basicNeeds, imagePath: '/c.png', gridX: 0, gridY: 0, gridPage: 1, createdAt: 1),
      ];

      final byPage = symbols.groupByPage();
      expect(byPage[0]!.length, 2);
      expect(byPage[1]!.length, 1);

      final foodSymbols = symbols.byCategory(SymbolCategory.food);
      expect(foodSymbols.length, 2);

      final atPos = symbols.atPosition(0, 0, 1);
      expect(atPos!.id, 'b');
    });

    test('database closes and reopens correctly', () async {
      await db.insertSymbol(SymbolModel(
        id: 'persist_test',
        labelEn: 'Persist',
        labelSi: 'අනුගත',
        labelTa: 'தொடர்ந்து',
        category: SymbolCategory.basicNeeds,
        imagePath: '/test.png',
        gridX: 0,
        gridY: 0,
        createdAt: 1700000000,
      ));

      await db.close();

      // Re-open
      final db2 = DatabaseService();
      await db2.init();

      final retrieved = await db2.getSymbolById('persist_test');
      expect(retrieved, isNotNull);
      expect(retrieved!.labelEn, 'Persist');

      await db2.close();
    });
  });
}
