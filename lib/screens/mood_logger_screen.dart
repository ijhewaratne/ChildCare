// lib/screens/mood_logger_screen.dart
// Mood Logger — 3-step flow: Mood → Trigger → Resolution
// No typing required. Weekly summary shown.
// Agent: ok-computer (Agent C)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/database_service.dart';
import '../models/mood_log_model.dart';

class MoodLoggerScreen extends StatefulWidget {
  const MoodLoggerScreen({super.key});

  @override
  State<MoodLoggerScreen> createState() => _MoodLoggerScreenState();
}

class _MoodLoggerScreenState extends State<MoodLoggerScreen> {
  int _currentStep = 0;
  String? _selectedMood;
  String? _selectedTrigger;
  String? _selectedResolution;
  List<MoodLog> _recentLogs = [];

  final List<Map<String, dynamic>> _moods = [
    {'key': 'very_happy', 'emoji': '😊', 'label_en': 'Very Happy', 'label_si': 'බොහෝ සතුටුයි', 'label_ta': 'மிகவும் மகிழ்ச்சி'},
    {'key': 'happy', 'emoji': '🙂', 'label_en': 'Happy', 'label_si': 'සතුටුයි', 'label_ta': 'மகிழ்ச்சி'},
    {'key': 'neutral', 'emoji': '😐', 'label_en': 'Okay', 'label_si': 'සාමාන්‍යයි', 'label_ta': 'சரி'},
    {'key': 'sad', 'emoji': '😢', 'label_en': 'Sad', 'label_si': 'දුක්', 'label_ta': 'வருத்தம்'},
    {'key': 'distressed', 'emoji': '😰', 'label_en': 'Distressed', 'label_si': 'තරහින්', 'label_ta': 'அதிருப்தி'},
  ];

  final List<Map<String, String>> _triggers = [
    {'key': 'noise', 'label_en': 'Noise', 'label_si': 'ශබ්දය', 'label_ta': 'சத்தம்'},
    {'key': 'light', 'label_en': 'Light', 'label_si': 'ආලෝකය', 'label_ta': 'ஒளி'},
    {'key': 'change', 'label_en': 'Change', 'label_si': 'වෙනස', 'label_ta': 'மாற்றம்'},
    {'key': 'people', 'label_en': 'People', 'label_si': 'මිනිස්සු', 'label_ta': 'மக்கள்'},
    {'key': 'hunger', 'label_en': 'Hunger', 'label_si': 'බඩගිනි', 'label_ta': 'பசி'},
    {'key': 'tired', 'label_en': 'Tired', 'label_si': 'අඳුරු', 'label_ta': 'சோர்வு'},
    {'key': 'pain', 'label_en': 'Pain', 'label_si': 'වේදනාව', 'label_ta': 'வலி'},
    {'key': 'unknown', 'label_en': 'Not sure', 'label_si': 'නොදනී', 'label_ta': 'தெரியவில்லை'},
  ];

  final List<Map<String, String>> _resolutions = [
    {'key': 'quiet', 'label_en': 'Quiet time', 'label_si': 'නිශ්ශබ්ද වේලාව', 'label_ta': 'அமைதி நேரம்'},
    {'key': 'walk', 'label_en': 'Walk', 'label_si': 'ඇවිදීම', 'label_ta': 'நடைப்பயிற்சி'},
    {'key': 'hug', 'label_en': 'Deep pressure', 'label_si': 'බර දැනීම', 'label_ta': 'ஆழமான அழுத்தம்'},
    {'key': 'water', 'label_en': 'Water play', 'label_si': 'වතුර', 'label_ta': 'தண்ணீர் விளையாட்டு'},
    {'key': 'toy', 'label_en': 'Favorite toy', 'label_si': 'ප්‍රියතම සෙල්ලම් බඩුව', 'label_ta': 'விருப்பமான விளையாட்டு'},
    {'key': 'blanket', 'label_en': 'Weighted blanket', 'label_si': 'බර ඇඳුම', 'label_ta': 'கனமான விரிப்பு'},
    {'key': 'sleep', 'label_en': 'Nap', 'label_si': 'නිදාගැනීම', 'label_ta': 'உறக்கம்'},
    {'key': 'unknown', 'label_en': 'Not sure', 'label_si': 'නොදනී', 'label_ta': 'தெரியவில்லை'},
  ];

  @override
  void initState() {
    super.initState();
    _loadRecentLogs();
  }

  Future<void> _loadRecentLogs() async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    final logs = await db.getRecentMoodLogs(days: 7);
    setState(() {
      _recentLogs = logs;
    });
  }

  Future<void> _saveLog() async {
    if (_selectedMood == null || _selectedTrigger == null || _selectedResolution == null) {
      return;
    }

    final db = Provider.of<DatabaseService>(context, listen: false);
    final log = MoodLog(
      mood: _selectedMood!,
      trigger: _selectedTrigger!,
      resolution: _selectedResolution!,
      timestamp: DateTime.now(),
    );

    await db.insertMoodLog(log);
    await _loadRecentLogs();

    if (!mounted) return;

    // Show summary and return
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mood log saved'),
        backgroundColor: Color(0xFF00695C),
      ),
    );

    setState(() {
      _currentStep = 3; // Show summary
    });
  }

  String _getWeeklySummary() {
    if (_recentLogs.isEmpty) return 'No logs this week yet.';

    final beforeLunch = _recentLogs.where((log) {
      final hour = log.timestamp.hour;
      return hour < 12;
    }).length;

    return 'This week, $beforeLunch/${_recentLogs.length} logs were before lunch.';
  }

  void _reset() {
    setState(() {
      _currentStep = 0;
      _selectedMood = null;
      _selectedTrigger = null;
      _selectedResolution = null;
    });
  }

  void _goHome() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Logger'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _currentStep == 3 ? _buildSummaryView() : _buildStepView(),
    );
  }

  Widget _buildStepView() {
    return Column(
      children: [
        // Step progress
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildStepDot(0, 'Mood'),
              _buildStepLine(0),
              _buildStepDot(1, 'Trigger'),
              _buildStepLine(1),
              _buildStepDot(2, 'Fix'),
            ],
          ),
        ),
        const Divider(),
        // Step content
        Expanded(
          child: _buildCurrentStepContent(),
        ),
      ],
    );
  }

  Widget _buildStepDot(int step, String label) {
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? const Color(0xFF00695C) : Colors.grey.shade300,
              border: isCurrent ? Border.all(color: const Color(0xFFFFB300), width: 3) : null,
            ),
            child: Center(
              child: isActive
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : Text(
                      '${step + 1}',
                      style: const TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 12,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isActive ? const Color(0xFF00695C) : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine(int step) {
    final isActive = _currentStep > step;
    return Container(
      width: 40,
      height: 2,
      color: isActive ? const Color(0xFF00695C) : Colors.grey.shade300,
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildMoodStep();
      case 1:
        return _buildTriggerStep();
      case 2:
        return _buildResolutionStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMoodStep() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'How is your child feeling?',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              itemCount: _moods.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final mood = _moods[index];
                final isSelected = _selectedMood == mood['key'];
                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedMood = mood['key'] as String;
                    });
                    Future.delayed(const Duration(milliseconds: 200), () {
                      if (mounted) setState(() => _currentStep = 1);
                    });
                  },
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 100),
                    opacity: isSelected ? 1.0 : 0.85,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFE0F2F1) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF00695C) : Colors.black12,
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            mood['emoji'] as String,
                            style: const TextStyle(fontSize: 40),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mood['label_en'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'NotoSans',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${mood['label_si']} · ${mood['label_ta']}',
                                  style: const TextStyle(
                                    fontFamily: 'NotoSans',
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(Icons.check_circle, color: Color(0xFF00695C)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTriggerStep() {
    return _buildChipStep(
      title: 'What triggered this?',
      subtitle: 'මෙයට හේතුව කුමක්ද? / இதற்கு காரணம் என்ன?',
      items: _triggers,
      selectedKey: _selectedTrigger,
      onSelect: (key) {
        setState(() {
          _selectedTrigger = key;
        });
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) setState(() => _currentStep = 2);
        });
      },
      onBack: () => setState(() => _currentStep = 0),
    );
  }

  Widget _buildResolutionStep() {
    return _buildChipStep(
      title: 'What helped?',
      subtitle: 'උදව්ව කුමක්ද? / எது உதவியது?',
      items: _resolutions,
      selectedKey: _selectedResolution,
      onSelect: (key) {
        setState(() {
          _selectedResolution = key;
        });
        _saveLog();
      },
      onBack: () => setState(() => _currentStep = 1),
      showSave: true,
    );
  }

  Widget _buildChipStep({
    required String title,
    required String subtitle,
    required List<Map<String, String>> items,
    required String? selectedKey,
    required Function(String) onSelect,
    required VoidCallback onBack,
    bool showSave = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = selectedKey == item['key'];
                return InkWell(
                  onTap: () => onSelect(item['key']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFE0F2F1) : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF00695C) : Colors.black12,
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['label_en']!,
                                style: const TextStyle(
                                  fontFamily: 'NotoSans',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item['label_si']} · ${item['label_ta']}',
                                style: const TextStyle(
                                  fontFamily: 'NotoSans',
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(Icons.check_circle, color: Color(0xFF00695C)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onBack,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade300,
                foregroundColor: Colors.black87,
              ),
              child: const Text('Back'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryView() {
    final moodLabel = _moods.firstWhere(
      (m) => m['key'] == _selectedMood,
      orElse: () => _moods[2],
    );

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle,
            size: 80,
            color: Color(0xFF00695C),
          ),
          const SizedBox(height: 24),
          const Text(
            'Log Saved',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getWeeklySummary(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 32),
          // Recent logs
          if (_recentLogs.isNotEmpty) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Last 7 days:',
                style: TextStyle(
                  fontFamily: 'NotoSans',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _recentLogs.length,
                itemBuilder: (context, index) {
                  final log = _recentLogs[index];
                  return Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _moodColor(log.mood),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _moodEmoji(log.mood),
                          style: const TextStyle(fontSize: 28),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${log.timestamp.day}/${log.timestamp.month}',
                          style: const TextStyle(
                            fontFamily: 'NotoSans',
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _reset,
              child: const Text(
                'Log Another',
                style: TextStyle(
                  fontFamily: 'NotoSans',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton(
              onPressed: _goHome,
              child: const Text(
                'Back to AAC Grid',
                style: TextStyle(
                  fontFamily: 'NotoSans',
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _moodEmoji(String mood) {
    final found = _moods.firstWhere(
      (m) => m['key'] == mood,
      orElse: () => _moods[2],
    );
    return found['emoji'] as String;
  }

  Color _moodColor(String mood) {
    switch (mood) {
      case 'very_happy':
      case 'happy':
        return const Color(0xFFE8F5E9);
      case 'neutral':
        return const Color(0xFFF5F5F5);
      case 'sad':
        return const Color(0xFFE3F2FD);
      case 'distressed':
        return const Color(0xFFFFF3E0);
      default:
        return Colors.grey.shade200;
    }
  }
}
