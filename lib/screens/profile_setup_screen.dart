// lib/screens/profile_setup_screen.dart
// Profile Setup — 5-step wizard for initial child profile creation
// Agent: ok-computer (Agent C)

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../services/database_service.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  int _currentStep = 0;
  final _nameController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _crisisSinhalaController = TextEditingController();
  final _crisisTamilController = TextEditingController();
  final _crisisEnglishController = TextEditingController();
  
  File? _childPhoto;
  final List<String> _selectedTriggers = [];

  final List<String> _triggerOptions = [
    'noise',
    'light',
    'touch',
    'smell',
    'change',
    'hunger',
  ];

  final Map<String, Map<String, String>> _triggerLabels = {
    'noise': {'en': 'Noise', 'si': 'ශබ්දය', 'ta': 'சத்தம்'},
    'light': {'en': 'Bright Light', 'si': 'දීප්ත ආලෝකය', 'ta': 'பிரகாசமான ஒளி'},
    'touch': {'en': 'Touch', 'si': 'ස්පර්ශය', 'ta': 'தொடுதல்'},
    'smell': {'en': 'Smell', 'si': 'ගඳ', 'ta': 'மணம்'},
    'change': {'en': 'Change', 'si': 'වෙනස', 'ta': 'மாற்றம்'},
    'hunger': {'en': 'Hunger', 'si': 'බඩගිනි', 'ta': 'பசி'},
  };

  final Map<String, Map<String, String>> _crisisTemplates = {
    'si': {
      'title': 'අර්ථවත් සන්නිවේදන උපකාරක යෙදුම',
      'body': 'මෙම දරුවාට කථනයෙන් තොරව සන්නිවේදනය කිරීමට අපහසු විය හැක. කරුණාකර ඉවසීමෙන් සහ ගෞරවයෙන් සලකන්න. හදිසි අවස්ථාවකදී ඉහත සම්බන්ධතා අංකයට කථා කරන්න.',
    },
    'ta': {
      'title': 'பேச்சு ஊக்குவிப்பு செயலி',
      'body': 'இந்த குழந்தைக்கு பேச்சின்றி தகவல்தொடர்பு கொள்ள சிரமமாக இருக்கலாம். தயவுசெய்து பொறுமையாகவும் மரியாதையுடனும் நடந்து கொள்ளுங்கள். அவசரநிலையில் மேலே உள்ள தொடர்பு எண்ணை அழைக்கவும்.',
    },
    'en': {
      'title': 'Augmentative Communication App',
      'body': 'This child may have difficulty communicating without speech. Please be patient and respectful. In an emergency, call the contact number above.',
    },
  };

  @override
  void initState() {
    super.initState();
    _crisisSinhalaController.text = _crisisTemplates['si']!['body']!;
    _crisisTamilController.text = _crisisTemplates['ta']!['body']!;
    _crisisEnglishController.text = _crisisTemplates['en']!['body']!;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _crisisSinhalaController.dispose();
    _crisisTamilController.dispose();
    _crisisEnglishController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (pickedFile != null) {
      setState(() {
        _childPhoto = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    final databaseService = Provider.of<DatabaseService>(context, listen: false);

    final profile = {
      'name': _nameController.text.trim(),
      'photoPath': _childPhoto?.path,
      'emergencyContactName': _emergencyNameController.text.trim(),
      'emergencyContactPhone': _emergencyPhoneController.text.trim(),
      'crisisTextSinhala': _crisisSinhalaController.text.trim(),
      'crisisTextTamil': _crisisTamilController.text.trim(),
      'crisisTextEnglish': _crisisEnglishController.text.trim(),
      'sensoryTriggers': _selectedTriggers.join(','),
    };

    await databaseService.insertProfile(profile);

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/aac_grid');
  }

  bool _isStepValid() {
    switch (_currentStep) {
      case 0:
        return _nameController.text.trim().isNotEmpty;
      case 1:
        return true; // Photo is optional
      case 2:
        return _emergencyNameController.text.trim().isNotEmpty &&
               _emergencyPhoneController.text.trim().isNotEmpty;
      case 3:
        return _crisisEnglishController.text.trim().isNotEmpty;
      case 4:
        return true; // Triggers are optional
      default:
        return false;
    }
  }

  void _nextStep() {
    if (!_isStepValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in the required fields'),
          backgroundColor: Color(0xFF00695C),
        ),
      );
      return;
    }
    if (_currentStep < 4) {
      setState(() => _currentStep++);
    } else {
      _saveProfile();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Profile'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Progress indicator
          Padding(
            padding: const EdgeInsets.all(16),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / 5,
              backgroundColor: Colors.grey.shade300,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00695C)),
              minHeight: 8,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Step ${_currentStep + 1} of 5',
              style: const TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Step content
          Expanded(child: _buildStepContent()),
          // Navigation buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _previousStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade400,
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    child: Text(_currentStep == 4 ? 'Finish' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildNameStep();
      case 1:
        return _buildPhotoStep();
      case 2:
        return _buildEmergencyContactStep();
      case 3:
        return _buildCrisisTextStep();
      case 4:
        return _buildTriggersStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildNameStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'What is your child\'s name?',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'ඔබේ දරුවාගේ නම කුමක්ද? / உங்கள் குழந்தையின் பெயர் என்ன?',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 14,
              color: Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _nameController,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 20,
            ),
            decoration: const InputDecoration(
              hintText: 'Enter name...',
              hintStyle: TextStyle(fontFamily: 'NotoSans', fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Add a photo',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'ඡායාරූපයක් එකතු කරන්න / புகைப்படத்தைச் சேர்க்கவும் (optional)',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 14,
              color: Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: _pickPhoto,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black26, width: 2),
              ),
              child: _childPhoto != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(_childPhoto!, fit: BoxFit.cover),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, size: 64, color: Colors.black45),
                        SizedBox(height: 8),
                        Text(
                          'Tap to select photo',
                          style: TextStyle(
                            fontFamily: 'NotoSans',
                            fontSize: 16,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyContactStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Emergency Contact',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'හදිසි සම්බන්ධතාව / அவசர தொடர்பு',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _emergencyNameController,
            decoration: const InputDecoration(
              labelText: 'Contact Name',
              hintText: 'Mother, Father, etc.',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emergencyPhoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '+94 7X XXX XXXX',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCrisisTextStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Crisis Card Text',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'This text will be shown to bystanders during a crisis. Edit if needed.',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'English',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _crisisEnglishController,
            maxLines: 4,
          ),
          const SizedBox(height: 24),
          const Text(
            'සිංහල',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _crisisSinhalaController,
            maxLines: 4,
          ),
          const SizedBox(height: 24),
          const Text(
            'தமிழ்',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _crisisTamilController,
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  Widget _buildTriggersStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sensory Triggers',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select what commonly triggers distress (tap to select multiple)',
            style: TextStyle(
              fontFamily: 'NotoSans',
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _triggerOptions.map((trigger) {
              final isSelected = _selectedTriggers.contains(trigger);
              return FilterChip(
                label: Text(
                  _triggerLabels[trigger]!['en']!,
                  style: const TextStyle(
                    fontFamily: 'NotoSans',
                    fontSize: 16,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedTriggers.add(trigger);
                    } else {
                      _selectedTriggers.remove(trigger);
                    }
                  });
                },
                selectedColor: const Color(0xFF00695C).withOpacity(0.2),
                checkmarkColor: const Color(0xFF00695C),
                backgroundColor: Colors.grey.shade200,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              );
            }).toList(),
          ),
          const Spacer(),
          Center(
            child: Text(
              '${_selectedTriggers.length} selected',
              style: const TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
