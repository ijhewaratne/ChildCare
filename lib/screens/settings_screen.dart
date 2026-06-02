// /lib/screens/settings_screen.dart
// Agent C: Parent settings — language, recording, PIN, profile editing.
// Protected by PIN if set.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/symbol_provider.dart';
import '../services/audio_service.dart';
import '../models/child_profile_model.dart';
import '../models/symbol_model.dart';
import '../utils/constants.dart';

import 'sharing_screen.dart';
import 'video_player_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pinVerified = false;
  String _enteredPin = '';

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final settings = context.watch<SettingsProvider>();

    // PIN gate.
    if (settings.hasPinLock && !_pinVerified) {
      return _buildPinGate(context, lang);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(Tr.settings(lang)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Language ──
          _buildSectionTitle(context, 'Language / භාෂා / மொழி'),
          _buildLanguageSelector(context, settings),

          const SizedBox(height: 24),

          // ── Profile ──
          _buildSectionTitle(context, 'Child Profile'),
          _buildProfileEditor(context, lang),

          const SizedBox(height: 24),

          // ── Voice Recording ──
          _buildSectionTitle(context, 'Voice Recording'),
          _buildRecordingSection(context, lang),

          const SizedBox(height: 24),

          // ── Security ──
          _buildSectionTitle(context, 'Security'),
          _buildPinSettings(context, settings, lang),

          const SizedBox(height: 24),

          // ── Training Videos ──
          _buildSectionTitle(context, 'Parent Training'),
          _buildVideoSection(context, lang),

          const SizedBox(height: 24),

          // ── Sharing ──
          _buildSectionTitle(context, 'Share Profile'),
          ListTile(
            leading: const Icon(Icons.share, color: AppColors.primary),
            title: const Text('Send profile to another device'),
            subtitle: const Text('Wi-Fi Direct or Bluetooth'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SharingScreen()),
            ),
          ),

          const SizedBox(height: 32),

          // ── About ──
          Center(
            child: Text(
              'Sahaya Voice v1.0.0\nBuilt with love for Sri Lankan families',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  // ── PIN Gate ──

  Widget _buildPinGate(BuildContext context, String lang) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Enter PIN'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 48, color: AppColors.textSecondary),
              const SizedBox(height: 16),
              Text(
                'Enter 4-digit PIN',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              // PIN display dots.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _enteredPin.length
                          ? AppColors.primary
                          : AppColors.textSecondary.withOpacity(0.3),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              // Numpad.
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                childAspectRatio: 1.5,
                children: [
                  ...List.generate(9, (i) => _numpadButton('${i + 1}')),
                  _numpadButton('', enabled: false),
                  _numpadButton('0'),
                  _numpadButton('DEL', isDelete: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numpadButton(String label, {bool isDelete = false, bool enabled = true}) {
    return InkWell(
      onTap: enabled
          ? () {
              setState(() {
                if (isDelete) {
                  if (_enteredPin.isNotEmpty) {
                    _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
                  }
                } else if (_enteredPin.length < 4) {
                  _enteredPin += label;
                  if (_enteredPin.length == 4) {
                    final settings = context.read<SettingsProvider>();
                    if (settings.validatePin(_enteredPin)) {
                      setState(() => _pinVerified = true);
                    } else {
                      _enteredPin = '';
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Incorrect PIN')),
                      );
                    }
                  }
                }
              });
            }
          : null,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: isDelete
              ? const Icon(Icons.backspace_outlined)
              : Text(label, style: const TextStyle(fontSize: 24)),
        ),
      ),
    );
  }

  // ── Language Selector ──

  Widget _buildLanguageSelector(BuildContext context, SettingsProvider settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            _langButton('English', 'en', settings),
            _langButton('සිංහල', 'si', settings),
            _langButton('தமிழ்', 'ta', settings),
          ],
        ),
      ),
    );
  }

  Widget _langButton(String label, String code, SettingsProvider settings) {
    final isSelected = settings.language == code;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => settings.setLanguage(code),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? AppColors.primary : Colors.transparent,
          foregroundColor: isSelected ? Colors.white : AppColors.textPrimary,
          elevation: 0,
        ),
        child: Text(label, style: const TextStyle(fontSize: 14)),
      ),
    );
  }

  // ── Profile Editor ──

  Widget _buildProfileEditor(BuildContext context, String lang) {
    final profile = context.watch<ProfileProvider>().profile;

    if (profile == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.person_add, color: AppColors.primary),
          title: const Text('Create child profile'),
          onTap: () => _showCreateProfileDialog(context),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.child_care, color: AppColors.primary),
            title: Text(profile.name),
            subtitle: Text(profile.preferredName ?? ''),
            trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditProfileDialog(context, profile),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.phone, color: AppColors.primary),
            title: Text(profile.emergencyContactName ?? 'No emergency contact'),
            subtitle: Text(profile.emergencyContactPhone ?? 'Tap to set'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showEditProfileDialog(context, profile),
          ),
        ],
      ),
    );
  }

  // ── Voice Recording ──

  Widget _buildRecordingSection(BuildContext context, String lang) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.mic, color: AppColors.primary),
        title: Text(Tr.recordVoice(lang)),
        subtitle: const Text('Record your voice for each symbol'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showSymbolPickerForRecording(context),
      ),
    );
  }

  void _showSymbolPickerForRecording(BuildContext context) {
    final symbols = context.read<SymbolProvider>();
    final lang = context.read<SettingsProvider>().language;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        expand: false,
        builder: (_, controller) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Select symbol to record', style: Theme.of(context).textTheme.titleLarge),
            ),
            Expanded(
              child: FutureBuilder(
                future: symbols.setCategory('food_drink'),
                builder: (c, s) => GridView.builder(
                  controller: controller,
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 1,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: symbols.currentSymbols.length,
                  itemBuilder: (ctx, i) {
                    final sym = symbols.currentSymbols[i];
                    return InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        _showRecordingDialog(context, sym);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Categories.color(sym.category).withOpacity(0.4)),
                        ),
                        child: Center(child: Text(sym.labelFor(lang), textAlign: TextAlign.center)),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRecordingDialog(BuildContext context, SymbolModel symbol) {
    final audioService = context.read<AudioService>();
    final lang = context.read<SettingsProvider>().language;
    bool isRecording = false;
    String? recordedPath;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Record: ${symbol.labelFor(lang)}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(Tr.holdToRecord(lang)),
              const SizedBox(height: 20),
              GestureDetector(
                onTapDown: (_) async {
                  setState(() => isRecording = true);
                  final path = await audioService.startRecording(symbol.id, lang);
                  if (path != null) recordedPath = path;
                },
                onTapUp: (_) async {
                  setState(() => isRecording = false);
                  await audioService.stopRecording();
                },
                onTapCancel: () async {
                  if (isRecording) {
                    setState(() => isRecording = false);
                    await audioService.cancelRecording();
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isRecording ? const Color(0xFFF44336) : AppColors.primary,
                  ),
                  child: Icon(
                    isRecording ? Icons.stop : Icons.mic,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
              if (recordedPath != null) ...[
                const SizedBox(height: 16),
                const Text('Recording saved!', style: TextStyle(color: AppColors.success)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (recordedPath != null) {
                  context.read<SymbolProvider>().updateSymbolAudio(symbol.id, lang, recordedPath);
                }
                Navigator.pop(ctx);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  // ── PIN Settings ──

  Widget _buildPinSettings(BuildContext context, SettingsProvider settings, String lang) {
    return Card(
      child: ListTile(
        leading: Icon(
          settings.hasPinLock ? Icons.lock : Icons.lock_open,
          color: AppColors.primary,
        ),
        title: Text(settings.hasPinLock ? 'Change PIN' : 'Set PIN'),
        subtitle: Text(settings.hasPinLock ? 'PIN is active' : 'No PIN set'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showPinSetupDialog(context, settings),
      ),
    );
  }

  void _showPinSetupDialog(BuildContext context, SettingsProvider settings) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set 4-digit PIN'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: '0000',
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              settings.clearPin();
              Navigator.pop(ctx);
            },
            child: const Text('Remove PIN'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.length == 4) {
                settings.setPinCode(controller.text);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  // ── Video Section ──

  Widget _buildVideoSection(BuildContext context, String lang) {
    final videos = [
      ('01: Getting Started', 'getting_started.mp4'),
      ('02: Recording Your Voice', 'recording_voice.mp4'),
      ('03: First-Then for Transitions', 'first_then.mp4'),
    ];

    return Card(
      child: Column(
        children: videos.map((v) {
          return ListTile(
            leading: const Icon(Icons.play_circle_outline, color: AppColors.primary),
            title: Text(v.$1),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => VideoPlayerScreen(title: v.$1, fileName: v.$2)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 1,
        ),
      ),
    );
  }

  void _showCreateProfileDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final contactNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Child Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Child Name'),
              ),
              TextField(
                controller: contactNameController,
                decoration: const InputDecoration(labelText: 'Emergency Contact Name'),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Emergency Phone'),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final profile = ChildProfileModel(
                name: nameController.text,
                primaryLanguage: context.read<SettingsProvider>().language,
                emergencyContactName: contactNameController.text,
                emergencyContactPhone: phoneController.text,
                crisisTriggers: const ['Loud noises', 'Crowded spaces'],
                dateCreated: DateTime.now(),
                dateModified: DateTime.now(),
              );
              context.read<ProfileProvider>().createProfile(profile);
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, ChildProfileModel profile) {
    // Simplified — full impl would pre-fill all fields.
    _showCreateProfileDialog(context); // Reuse for now.
  }
}
