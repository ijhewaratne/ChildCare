// lib/screens/crisis_card_screen.dart
// Crisis Card — Static full-screen for bystanders
// Child photo, crisis text in 3 languages, emergency contact, triggers
// Agent: ok-computer (Agent C)

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/profile_model.dart';
import '../services/database_service.dart';

class CrisisCardScreen extends StatefulWidget {
  const CrisisCardScreen({super.key});

  @override
  State<CrisisCardScreen> createState() => _CrisisCardScreenState();
}

class _CrisisCardScreenState extends State<CrisisCardScreen> {
  ProfileModel? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    final profiles = await db.getAllProfiles();
    if (!mounted) return;

    setState(() {
      _profile = profiles.isEmpty ? null : profiles.first;
      _loading = false;
    });
  }

  Future<void> _callEmergency() async {
    if (_profile == null) return;

    final phone = _profile!.emergencyContactPhone?.trim();
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No emergency contact number available.')),
      );
      return;
    }

    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the phone app.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_profile == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Crisis Card'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(
          child: Text(
            'No profile found.\nPlease set up a profile first.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 18,
              color: Colors.black54,
            ),
          ),
        ),
      );
    }

    final profile = _profile!;
    final childName = profile.displayName.trim();
    final photoPath = profile.photoPath?.trim();
    final emergencyName =
        profile.emergencyContactName?.trim() ?? 'Emergency Contact';
    final emergencyPhone = profile.emergencyContactPhone?.trim() ?? '';
    final crisisTextEn = profile.crisisTextEn.trim().isEmpty
        ? 'I may need help'
        : profile.crisisTextEn.trim();
    final crisisTextSi = profile.getCrisisText('si').trim().isEmpty
        ? 'මට උදව්වක් අවශ්‍ය විය හැක'
        : profile.getCrisisText('si').trim();
    final crisisTextTa = profile.getCrisisText('ta').trim().isEmpty
        ? 'எனக்கு உதவி தேவைப்படலாம்'
        : profile.getCrisisText('ta').trim();
    final triggers = profile.sensoryTriggers
        .map((trigger) => trigger.trim())
        .where((trigger) => trigger.isNotEmpty)
        .toList();
    final photoFile =
        photoPath == null || photoPath.isEmpty ? null : File(photoPath);
    final hasPhoto = photoFile != null && photoFile.existsSync();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 32),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF00695C),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'MY NAME IS',
                      style: TextStyle(
                        fontFamily: 'NotoSans',
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      childName.isEmpty ? 'My child' : childName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'NotoSans',
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: hasPhoto
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          photoFile,
                          width: 150,
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF00695C).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 72,
                          color: Color(0xFF00695C),
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              _buildInfoCard(
                backgroundColor: const Color(0xFFFFF8E1),
                borderColor: const Color(0xFFFFB300),
                child: Column(
                  children: [
                    Text(
                      crisisTextEn,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      crisisTextSi,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 20,
                        color: Colors.black87,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      crisisTextTa,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 20,
                        color: Colors.black87,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildInfoCard(
                backgroundColor: const Color(0xFFE0F2F1),
                borderColor: const Color(0xFF00695C),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Emergency Contact',
                      style: TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      emergencyName,
                      style: const TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    if (emergencyPhone.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: _callEmergency,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00695C),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.phone, color: Colors.white),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  emergencyPhone,
                                  style: const TextStyle(
                                    fontFamily: 'NotoSans',
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      const Text(
                        'No phone number saved.',
                        style: TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (triggers.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildSectionCard(
                  title: 'Things that may cause distress',
                  icon: Icons.warning_amber_rounded,
                  iconColor: const Color(0xFFFF9800),
                  children: triggers
                      .map(
                        (trigger) => _buildBulletItem(
                          _triggerDisplayNames[trigger] ?? trigger,
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required Color backgroundColor,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: child,
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'NotoSans',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 18,
              color: Color(0xFFFF9800),
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 17,
                color: Colors.black87,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const Map<String, String> _triggerDisplayNames = {
    'noise': 'Loud noises',
    'light': 'Bright lights',
    'touch': 'Unexpected touch',
    'smell': 'Strong smells',
    'change': 'Sudden changes',
    'hunger': 'Hunger',
  };
}
