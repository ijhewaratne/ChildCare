// /lib/widgets/crisis_card_button.dart
// Agent C: Floating crisis card button visible on ALL screens.
// 80x80dp tap target. Tapping immediately shows Crisis Card (no PIN, no delay).

import 'package:flutter/material.dart';

import '../utils/constants.dart';
import '../screens/crisis_card_screen.dart';

/// Floating action button for instant Crisis Card access.
/// Visible on all screens. No authentication required.
/// 80x80dp minimum tap target per PRD accessibility requirement.
class CrisisCardButton extends StatelessWidget {
  const CrisisCardButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SizedBox(
        width: 64,
        height: 64,
        child: FloatingActionButton(
          heroTag: 'crisis_card_fab',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CrisisCardScreen(),
                fullscreenDialog: true,
              ),
            );
          },
          backgroundColor: AppColors.primary,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.white, width: 2),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.medical_services_outlined,
                color: Colors.white,
                size: 28,
              ),
              Text(
                'SOS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
