// lib/screens/meltdown_helper_screen.dart
// Meltdown Helper — parent-facing de-escalation guide with breathing support.
// Merged from the provider-based copy onto the live service/model stack.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/profile_model.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

class MeltdownHelperScreen extends StatefulWidget {
  const MeltdownHelperScreen({super.key});

  @override
  State<MeltdownHelperScreen> createState() => _MeltdownHelperScreenState();
}

class _MeltdownHelperScreenState extends State<MeltdownHelperScreen>
    with SingleTickerProviderStateMixin {
  static const int _breathCycleMs = 19000; // 4-7-8 breathing cycle.

  late final AnimationController _breathController;
  int _currentStep = 0;
  ProfileModel? _profile;
  bool _loading = true;

  final List<_StepCard> _steps = const [
    _StepCard(
      icon: Icons.shield_outlined,
      title: 'Ensure safety first',
      siTitle: 'මුලින් ආරක්ෂාව තහවුරු කරන්න',
      taTitle: 'முதலில் பாதுகாப்பை உறுதி செய்யவும்',
      body:
          'Move sharp objects away. Block stairs. Keep the area clear and calm.',
      siBody:
          'කෘත්‍ය ආයුධ ඉවත් කරන්න. පෙඩි අවහිර කරන්න. ප්‍රදේශය හිස්ව හා සන්සුන්ව තබන්න.',
      taBody:
          'கூர்மையான பொருட்களை அகற்றவும். படிகளைத் தடுக்கவும். இடத்தை காலியாகவும் அமைதியாகவும் வைத்திருக்கவும்.',
      color: Color(0xFFFF9800),
    ),
    _StepCard(
      icon: Icons.volume_off_outlined,
      title: 'Lower demands and words',
      siTitle: 'ඉල්ලීම් සහ කථා අඩු කරන්න',
      taTitle: 'கோரிக்கைகளையும் பேச்சையும் குறைக்கவும்',
      body: 'Stop asking questions. Use very few words. Give the child space.',
      siBody:
          'ප්‍රශ්න අසීම නවත්වන්න. ඉතා අඩු වචන භාවිතා කරන්න. දරුවාට ඉඩ දෙන්න.',
      taBody:
          'கேள்விகளை நிறுத்துங்கள். மிகக் குறைந்த சொற்களைப் பயன்படுத்துங்கள். குழந்தைக்கு இடம் கொடுங்கள்.',
      color: Color(0xFFFF9800),
      showBreathing: true,
    ),
    _StepCard(
      icon: Icons.wb_sunny_outlined,
      title: 'Reduce sensory input',
      siTitle: 'සංවේදක ආදානය අඩු කරන්න',
      taTitle: 'உணர்வு உள்ளீட்டை குறைக்கவும்',
      body:
          'Dim lights. Lower noise. Reduce touch. Keep one calm adult nearby.',
      siBody:
          'ආලෝකය අඩු කරන්න. ශබ්දය අඩු කරන්න. ස්පර්ශය අඩු කරන්න. සන්සුන් වැඩිහිටියෙකු ලඟ තබන්න.',
      taBody:
          'விளக்கை மங்கச் செய்யவும். சத்தத்தை குறைக்கவும். தொடுதலை குறைக்கவும். அமைதியான பெரியவரை அருகில் வைத்திருக்கவும்.',
      color: Color(0xFFFF9800),
      showTriggers: true,
    ),
    _StepCard(
      icon: Icons.self_improvement_outlined,
      title: 'Offer a familiar calm anchor',
      siTitle: 'හුරුපුරුදු සන්සුන් ආධාරයක් ලබා දෙන්න',
      taTitle: 'பரிச்சயமான அமைதி ஆதாரத்தை வழங்கவும்',
      body:
          'Offer only what usually helps. Do not introduce new demands or surprises.',
      siBody:
          'සාමාන්‍යයෙන් උපකාරී වන දේ පමණක් ලබා දෙන්න. අලුත් ඉල්ලීම් හෝ අසමන්‍ය දේ නොදෙන්න.',
      taBody:
          'பொதுவாக உதவும் பொருள்களை மட்டும் வழங்கவும். புதிய கோரிக்கைகளையோ அதிர்ச்சிகளையோ கொடுக்க வேண்டாம்.',
      color: Color(0xFF00897B),
      showCalmStrategy: true,
    ),
    _StepCard(
      icon: Icons.hourglass_bottom_outlined,
      title: 'Wait for intensity to drop',
      siTitle: 'තීව්‍රතාව අඩුවෙන තුරු රැඳී සිටින්න',
      taTitle: 'தீவிரம் குறையும் வரை காத்திருக்கவும்',
      body:
          'Stay nearby without crowding. Watch for slower breathing and softer body tension.',
      siBody:
          'අධිකව ලං නොවී ළඟ සිටින්න. හුස්ම ගැනීම මන්දගාමී වීම සහ ශරීර ආතතිය අඩුවීම නිරීක්ෂණය කරන්න.',
      taBody:
          'அழுத்தம் கொடுக்காமல் அருகில் இருங்கள். மூச்சு மெதுவாகவும் உடல் விறைப்புத்தன்மை குறைவதையும் கவனிக்கவும்.',
      color: Color(0xFF00897B),
    ),
    _StepCard(
      icon: Icons.favorite_outline,
      title: 'Recovery first, discussion later',
      siTitle: 'පළමුව සුවය, පසුව කතාබහ',
      taTitle: 'முதலில் மீட்பு, பின்னர் உரையாடல்',
      body:
          'Return gently. Offer water, rest, or comfort. Do not debrief immediately.',
      siBody:
          'මෘදුව ආපසු යන්න. වතුර, විවේකය හෝ සැනසීම ලබා දෙන්න. වහාම විශ්ලේෂණය නොකරන්න.',
      taBody:
          'மெதுவாக திரும்புங்கள். தண்ணீர், ஓய்வு அல்லது ஆறுதல் கொடுங்கள். உடனே விவாதிக்க வேண்டாம்.',
      color: Color(0xFF00897B),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _breathCycleMs),
    )..repeat();
    _loadProfile();
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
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

  Future<void> _sendSos() async {
    final profile = _profile;
    final phone = profile?.emergencyContactPhone?.trim();
    final childName = profile?.displayName.isNotEmpty == true
        ? profile!.displayName
        : 'My child';

    if (phone == null || phone.isEmpty) {
      _showNoContactDialog();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.primaryDark,
        title: const Text(
          'Send SOS?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Send emergency SMS to ${profile?.emergencyContactName ?? 'emergency contact'}?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'SEND',
              style: TextStyle(
                color: Color(0xFFFFC107),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final message = Uri.encodeComponent(
      'SAHAYA SOS: $childName is having a difficult time. Please come help if you can.',
    );
    final smsUri = Uri.parse('sms:$phone?body=$message');

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open SMS app.'),
        backgroundColor: Color(0xFFD84315),
      ),
    );
  }

  void _goToStep(int index) {
    if (index < 0 || index >= _steps.length) return;
    setState(() {
      _currentStep = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_currentStep];

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              _buildStepIndicator(),
              const SizedBox(height: 18),
              _buildBreathingAnimation(),
              const SizedBox(height: 18),
              Expanded(
                child: _buildStepCard(step),
              ),
              if (_profile?.hasEmergencyContact == true) ...[
                const SizedBox(height: 12),
                Text(
                  'Emergency contact: ${_profile!.emergencyContactSummary}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'NotoSans',
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _buildSosButton(),
              const SizedBox(height: 12),
              _buildNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Close',
        ),
        const Expanded(
          child: Text(
            'Meltdown Helper',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'NotoSans',
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_steps.length, (index) {
        final isActive = index == _currentStep;
        final isPast = index < _currentStep;
        return Container(
          width: 12,
          height: 12,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? Colors.white
                : isPast
                    ? Colors.white.withValues(alpha: 0.55)
                    : Colors.white.withValues(alpha: 0.22),
          ),
        );
      }),
    );
  }

  Widget _buildBreathingAnimation() {
    return AnimatedBuilder(
      animation: _breathController,
      builder: (context, child) {
        final t = _breathController.value;
        double scale;
        String phase;

        if (t < 0.21) {
          final progress = t / 0.21;
          scale = 1.0 + 0.3 * progress;
          phase = 'Inhale';
        } else if (t < 0.58) {
          scale = 1.3;
          phase = 'Hold';
        } else {
          final progress = (t - 0.58) / 0.42;
          scale = 1.3 - 0.3 * progress;
          phase = 'Exhale';
        }

        return Column(
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(
                    alpha: 0.28 + (scale - 1.0) * 0.45,
                  ),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.65),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    phase,
                    style: const TextStyle(
                      fontFamily: 'NotoSans',
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Breathe with the circle',
              style: TextStyle(
                fontFamily: 'NotoSans',
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStepCard(_StepCard step) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(step.icon, size: 54, color: step.color),
            const SizedBox(height: 16),
            Text(
              'Step ${_currentStep + 1} of ${_steps.length}',
              style: TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: step.color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              step.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              step.siTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              step.taTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 22),
            _buildGuidanceBlock(step.body, step.siBody, step.taBody),
            if (step.showTriggers) ...[
              const SizedBox(height: 16),
              _buildContextCard(
                title: 'Known triggers',
                content: _triggerSummary(),
              ),
            ],
            if (step.showCalmStrategy) ...[
              const SizedBox(height: 16),
              _buildContextCard(
                title: 'Preferred calm support',
                content: _calmStrategySummary(),
              ),
            ],
            if (step.showBreathing) ...[
              const SizedBox(height: 16),
              _buildContextCard(
                title: 'Breathing cue',
                content:
                    'Match your breathing to the circle first, then guide the child only if they are receptive.',
              ),
            ],
            if (_loading) ...[
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGuidanceBlock(String en, String si, String ta) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2F1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB2DFDB)),
      ),
      child: Column(
        children: [
          Text(
            en,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            si,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 14,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ta,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 14,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContextCard({
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 15,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSosButton() {
    return SizedBox(
      width: double.infinity,
      height: 70,
      child: ElevatedButton(
        onPressed: _sendSos,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.warning,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 4,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber_rounded, size: 28),
            SizedBox(width: 12),
            Text(
              'SOS - Send Help',
              style: TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigation() {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            child: ElevatedButton(
              onPressed: () => _goToStep(_currentStep - 1),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 56),
              ),
              child: const Text('Back'),
            ),
          ),
        if (_currentStep > 0) const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _currentStep < _steps.length - 1
                ? () => _goToStep(_currentStep + 1)
                : () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
              minimumSize: const Size(0, 56),
            ),
            child: Text(_currentStep < _steps.length - 1 ? 'Next' : 'Done'),
          ),
        ),
      ],
    );
  }

  String _triggerSummary() {
    final triggers = _profile?.sensoryTriggers ?? const <String>[];
    if (triggers.isEmpty) {
      return 'No specific triggers saved yet. Reduce noise, light, touch, and crowding.';
    }

    return triggers
        .map((trigger) => _triggerLabels[trigger] ?? trigger)
        .join(', ');
  }

  String _calmStrategySummary() {
    final strategy = _profile?.preferredCalmStrategy ?? 'unknown';
    return _calmStrategyLabels[strategy] ??
        'Use the calm support that is most familiar and least demanding.';
  }

  void _showNoContactDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('No Emergency Contact'),
        content: const Text(
          'Please set an emergency contact in the parent profile first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static const Map<String, String> _triggerLabels = {
    'noise': 'Loud noises',
    'light': 'Bright lights',
    'touch': 'Unexpected touch',
    'smell': 'Strong smells',
    'change': 'Sudden changes',
    'hunger': 'Hunger',
    'loud_noise': 'Loud noises',
    'bright_lights': 'Bright lights',
    'crowded_place': 'Crowded spaces',
  };

  static const Map<String, String> _calmStrategyLabels = {
    'deep_breathing': 'Deep breathing',
    'weighted_blanket': 'Weighted blanket',
    'quiet_space': 'Quiet space',
    'movement_break': 'Movement break',
    'water_play': 'Water play',
    'music': 'Music',
    'hug': 'Hug or close comfort',
    'unknown': 'Use the calm support that is already familiar.',
  };
}

class _StepCard {
  final IconData icon;
  final String title;
  final String siTitle;
  final String taTitle;
  final String body;
  final String siBody;
  final String taBody;
  final Color color;
  final bool showBreathing;
  final bool showTriggers;
  final bool showCalmStrategy;

  const _StepCard({
    required this.icon,
    required this.title,
    required this.siTitle,
    required this.taTitle,
    required this.body,
    required this.siBody,
    required this.taBody,
    required this.color,
    this.showBreathing = false,
    this.showTriggers = false,
    this.showCalmStrategy = false,
  });
}
