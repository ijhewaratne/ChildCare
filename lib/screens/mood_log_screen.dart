// /lib/screens/mood_log_screen.dart
// Agent C: 3-tap mood/trigger/resolution logger for parents.
// No typing required. 3 taps maximum to log an incident.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/mood_log_provider.dart';
import '../providers/profile_provider.dart';
import '../models/mood_log_model.dart';
import '../utils/constants.dart';

class MoodLogScreen extends StatelessWidget {
  const MoodLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final provider = context.watch<MoodLogProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(Tr.moodLog(lang)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            provider.reset();
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: _buildContent(context, lang, provider),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String lang, MoodLogProvider provider) {
    if (provider.currentStep == 0) {
      return _buildMoodStep(context, lang, provider);
    } else if (provider.currentStep == 1) {
      return _buildTriggerStep(context, lang, provider);
    } else if (provider.currentStep == 2) {
      return _buildResolutionStep(context, lang, provider);
    } else {
      return _buildDoneStep(context, lang, provider);
    }
  }

  // ── Step 1: Mood ──

  Widget _buildMoodStep(BuildContext context, String lang, MoodLogProvider provider) {
    final moods = MoodCategory.values;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            Tr.selectMood(lang),
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              childAspectRatio: 1.0,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: moods.map((mood) => _moodButton(context, lang, mood, provider)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodButton(BuildContext context, String lang, MoodCategory mood, MoodLogProvider provider) {
    final color = _hexToColor(mood.colorHex);

    return ElevatedButton(
      onPressed: () => provider.selectMood(mood),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.15),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withOpacity(0.4), width: 2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_moodIcon(mood), size: 36, color: color),
          const SizedBox(height: 6),
          Text(
            mood.label(lang),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ── Step 2: Trigger ──

  Widget _buildTriggerStep(BuildContext context, String lang, MoodLogProvider provider) {
    final triggers = TriggerCategory.values;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStepHeader(context, lang, provider, Tr.selectTrigger(lang)),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: triggers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final trigger = triggers[index];
                return ElevatedButton(
                  onPressed: () => provider.selectTrigger(trigger),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 1,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    alignment: Alignment.centerLeft,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    trigger.label(lang),
                    style: const TextStyle(fontSize: 16),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 3: Resolution ──

  Widget _buildResolutionStep(BuildContext context, String lang, MoodLogProvider provider) {
    final resolutions = ResolutionCategory.values;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStepHeader(context, lang, provider, Tr.selectResolution(lang)),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: resolutions.map((res) {
                return ElevatedButton(
                  onPressed: () => provider.selectResolution(res),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                    ),
                  ),
                  child: Text(
                    res.label(lang),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Done / Summary ──

  Widget _buildDoneStep(BuildContext context, String lang, MoodLogProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.check_circle, size: 64, color: AppColors.success),
          const SizedBox(height: 16),
          Text(
            'Saved!',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              provider.getSummary(lang),
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: provider.isSaving
                  ? null
                  : () async {
                      final profileId = context.read<ProfileProvider>().profile?.id;
                      await provider.saveLog(profileId: profileId);
                      provider.reset();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(Tr.save(lang), style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => provider.reset(),
            child: Text(Tr.clear(lang)),
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader(BuildContext context, String lang, MoodLogProvider provider, String title) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => provider.goBack(),
        ),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(width: 48), // Balance.
      ],
    );
  }

  // ── Helpers ──

  Color _hexToColor(String hex) {
    final hexCode = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }

  IconData _moodIcon(MoodCategory mood) {
    switch (mood) {
      case MoodCategory.calm: return Icons.spa;
      case MoodCategory.happy: return Icons.sentiment_satisfied;
      case MoodCategory.anxious: return Icons.sentiment_neutral;
      case MoodCategory.upset: return Icons.sentiment_dissatisfied;
      case MoodCategory.angry: return Icons.sentiment_very_dissatisfied;
      case MoodCategory.inPain: return Icons.medication;
    }
  }
}
