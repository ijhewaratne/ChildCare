// lib/screens/splash_screen.dart
// Splash Screen — Static hold, profile check, route decision
// Agent: ok-computer (Agent C)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/database_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkProfileAndNavigate();
  }

  Future<void> _checkProfileAndNavigate() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final databaseService = Provider.of<DatabaseService>(context, listen: false);
    final hasProfile = await databaseService.hasProfile();

    if (!mounted) return;

    if (hasProfile) {
      Navigator.of(context).pushReplacementNamed('/aac_grid');
    } else {
      Navigator.of(context).pushReplacementNamed('/profile_setup');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo placeholder — replace with actual asset when available
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFF00695C),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.record_voice_over,
                size: 64,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Sahaya Voice',
              style: TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Every voice matters',
              style: TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 18,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
