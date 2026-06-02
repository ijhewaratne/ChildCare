import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/first_then_provider.dart';
import 'providers/mood_log_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/sharing_provider.dart';
import 'providers/symbol_provider.dart';
import 'screens/aac_board_screen.dart';
import 'screens/crisis_card_screen.dart';
import 'screens/first_then_screen.dart';
import 'screens/meltdown_helper_screen.dart';
import 'screens/mood_log_screen.dart';
import 'screens/parent_dashboard_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/sharing_screen.dart';
import 'screens/splash_screen.dart';
import 'services/audio_service.dart';
import 'services/bluetooth_share_service.dart';
import 'services/caption_service.dart';
import 'services/database_service.dart';
import 'services/rule_based_caption_service.dart';
import 'services/sharing_service.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbService = DatabaseService.instance;
  await dbService.initialize();

  runApp(SahayaApp(dbService: dbService));
}

class SahayaApp extends StatelessWidget {
  final DatabaseService dbService;
  final AudioService audioService;
  final RuleBasedCaptionService captionService;
  final BluetoothShareService bluetoothShareService;
  final SharingService sharingService;

  SahayaApp({
    super.key,
    required this.dbService,
  })  : audioService = AudioService(),
        captionService = RuleBasedCaptionService(),
        bluetoothShareService = BluetoothShareService(dbService),
        sharingService = SharingService(dbService);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DatabaseService>.value(value: dbService),
        Provider<AudioService>.value(value: audioService),
        Provider<CaptionService>.value(value: captionService),
        Provider<RuleBasedCaptionService>.value(value: captionService),
        Provider<BluetoothShareService>.value(value: bluetoothShareService),
        Provider<SharingService>.value(value: sharingService),
        ChangeNotifierProvider(
          create: (ctx) =>
              SettingsProvider(ctx.read<DatabaseService>())..initialize(),
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              SymbolProvider(ctx.read<DatabaseService>())..initialize(),
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              ProfileProvider(ctx.read<DatabaseService>())..initialize(),
        ),
        ChangeNotifierProvider(
          create: (ctx) => MoodLogProvider(ctx.read<DatabaseService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => FirstThenProvider(ctx.read<DatabaseService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              SharingProvider(ctx.read<SharingService>())..initialize(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'Sahaya Voice',
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(settings),
            initialRoute: '/',
            routes: {
              '/': (_) => const SplashScreen(),
              '/profile_setup': (_) => const ProfileSetupScreen(),
              '/aac': (_) => const AACBoardScreen(),
              '/aac_grid': (_) => const AACBoardScreen(),
              '/first_then': (_) => const FirstThenScreen(),
              '/meltdown': (_) => const MeltdownHelperScreen(),
              '/meltdown_helper': (_) => const MeltdownHelperScreen(),
              '/crisis_card': (_) => const CrisisCardScreen(),
              '/mood_log': (_) => const MoodLogScreen(),
              '/mood_logger': (_) => const MoodLogScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/sharing': (_) => const SharingScreen(),
              '/parent_dashboard': (_) => const ParentDashboardScreen(),
            },
          );
        },
      ),
    );
  }

  ThemeData _buildTheme(SettingsProvider settings) {
    final highContrast = settings.highContrast;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
    );
    final colorScheme = baseScheme.copyWith(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.textPrimary,
      outline: highContrast
          ? AppColors.textPrimary.withValues(alpha: 0.5)
          : AppColors.textSecondary.withValues(alpha: 0.25),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      fontFamily: 'NotoSans',
      textTheme: ThemeData.light().textTheme.copyWith(
            headlineLarge: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            headlineMedium: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            headlineSmall: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            bodyLarge: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
            bodyMedium: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            labelLarge: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 1.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(80, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}
