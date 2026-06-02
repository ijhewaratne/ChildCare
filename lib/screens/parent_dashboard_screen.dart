// lib/screens/parent_dashboard_screen.dart
// Parent Dashboard — Training videos, mood history, sharing, backup
// Agent: ok-computer (Agent C)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/database_service.dart';
import '../services/bluetooth_share_service.dart';
import '../models/mood_log_model.dart';
import '../models/profile_model.dart';

class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  List<MoodLog> _recentLogs = [];
  Map<String, dynamic>? _profile;
  bool _loading = true;

  final List<Map<String, dynamic>> _trainingVideos = [
    {
      'title_en': 'Getting Started with AAC',
      'title_si': 'AAC සමඟ ආරම්භ කිරීම',
      'title_ta': 'AAC இல் தொடங்குதல்',
      'icon': Icons.play_circle_fill,
      'color': Color(0xFF00695C),
    },
    {
      'title_en': 'How to Model Communication',
      'title_si': 'සන්නිවේදනය මොඩල් කරන්නේ කෙසේද',
      'title_ta': 'தொடர்பாடலை மாதிரியாக்குவது எப்படி',
      'icon': Icons.record_voice_over,
      'color': Color(0xFF1565C0),
    },
    {
      'title_en': 'Understanding Meltdowns',
      'title_si': 'අවපාත අවබෝධ කරගැනීම',
      'title_ta': 'மனச்சோர்வுகளைப் புரிந்துகொள்வது',
      'icon': Icons.psychology,
      'color': Color(0xFFEF6C00),
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    final logs = await db.getRecentMoodLogs(days: 7);
    final profile = await db.getCurrentProfile();
    setState(() {
      _recentLogs = logs;
      _profile = profile;
      _loading = false;
    });
  }

  Future<void> _shareProfile() async {
    final shareService = Provider.of<BluetoothShareService>(context, listen: false);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text(
          'Share Profile',
          style: TextStyle(fontFamily: 'NotoSans'),
        ),
        content: const Text(
          'Searching for nearby Sahaya Voice devices via Bluetooth...',
          style: TextStyle(fontFamily: 'NotoSans'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              shareService.stopDiscovery();
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    await shareService.discoverAndShareProfile();

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile shared successfully'),
          backgroundColor: Color(0xFF00695C),
        ),
      );
    }
  }

  Future<void> _exportBackup() async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    final path = await db.exportBackup();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Backup saved to: $path'),
        backgroundColor: const Color(0xFF00695C),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  void _playVideo(int index) {
    // Video playback placeholder — Agent D provides video files
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Playing: ${_trainingVideos[index]['title_en']}'),
        backgroundColor: const Color(0xFF00695C),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Dashboard'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Training Videos Section
                  _buildSectionHeader('Training Videos', Icons.school),
                  const SizedBox(height: 12),
                  ...List.generate(_trainingVideos.length, (index) {
                    final video = _trainingVideos[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: (video['color'] as Color).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            video['icon'] as IconData,
                            color: video['color'] as Color,
                            size: 28,
                          ),
                        ),
                        title: Text(
                          video['title_en'] as String,
                          style: const TextStyle(
                            fontFamily: 'NotoSans',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${video['title_si']} · ${video['title_ta']}',
                          style: const TextStyle(
                            fontFamily: 'NotoSans',
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        trailing: const Icon(Icons.play_arrow, color: Color(0xFF00695C)),
                        onTap: () => _playVideo(index),
                      ),
                    );
                  }),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Mood Log History Section
                  _buildSectionHeader('Mood Log History', Icons.mood),
                  const SizedBox(height: 12),
                  if (_recentLogs.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No mood logs yet.\nTap "Log Mood" from the parent menu on the AAC grid.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'NotoSans',
                              fontSize: 15,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Card(
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _recentLogs.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final log = _recentLogs[index];
                          return ListTile(
                            leading: _moodIcon(log.mood),
                            title: Text(
                              _formatMood(log.mood),
                              style: const TextStyle(
                                fontFamily: 'NotoSans',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Trigger: ${_formatKey(log.trigger)} · '
                              'Helped: ${_formatKey(log.resolution)}',
                              style: const TextStyle(
                                fontFamily: 'NotoSans',
                                fontSize: 13,
                              ),
                            ),
                            trailing: Text(
                              '${log.timestamp.day}/${log.timestamp.month}',
                              style: const TextStyle(
                                fontFamily: 'NotoSans',
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Actions Section
                  _buildSectionHeader('Actions', Icons.settings),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.share, color: Color(0xFF00695C)),
                          title: const Text(
                            'Share Profile',
                            style: TextStyle(
                              fontFamily: 'NotoSans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: const Text(
                            'Send to another device via Bluetooth',
                            style: TextStyle(fontFamily: 'NotoSans', fontSize: 13),
                          ),
                          trailing: const Icon(Icons.bluetooth, color: Colors.black38),
                          onTap: _shareProfile,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.backup, color: Color(0xFF1565C0)),
                          title: const Text(
                            'Export Backup',
                            style: TextStyle(
                              fontFamily: 'NotoSans',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: const Text(
                            'Save all data to device storage',
                            style: TextStyle(fontFamily: 'NotoSans', fontSize: 13),
                          ),
                          trailing: const Icon(Icons.save_alt, color: Colors.black38),
                          onTap: _exportBackup,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  // App info
                  Center(
                    child: Text(
                      'Sahaya Voice v1.0',
                      style: TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 13,
                        color: Colors.black.withOpacity(0.3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Every voice matters',
                      style: TextStyle(
                        fontFamily: 'NotoSans',
                        fontSize: 12,
                        color: Colors.black.withOpacity(0.2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00695C), size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'NotoSans',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _moodIcon(String mood) {
    final Map<String, IconData> moodIcons = {
      'very_happy': Icons.sentiment_very_satisfied,
      'happy': Icons.sentiment_satisfied,
      'neutral': Icons.sentiment_neutral,
      'sad': Icons.sentiment_dissatisfied,
      'distressed': Icons.sentiment_very_dissatisfied,
    };

    final Map<String, Color> moodColors = {
      'very_happy': Color(0xFF2E7D32),
      'happy': Color(0xFF558B2F),
      'neutral': Color(0xFF9E9E9E),
      'sad': Color(0xFF1565C0),
      'distressed': Color(0xFFEF6C00),
    };

    return Icon(
      moodIcons[mood] ?? Icons.sentiment_neutral,
      color: moodColors[mood] ?? Colors.grey,
      size: 32,
    );
  }

  String _formatMood(String mood) {
    final Map<String, String> moodNames = {
      'very_happy': 'Very Happy',
      'happy': 'Happy',
      'neutral': 'Okay',
      'sad': 'Sad',
      'distressed': 'Distressed',
    };
    return moodNames[mood] ?? mood;
  }

  String _formatKey(String key) {
    return key
        .split('_')
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
}
