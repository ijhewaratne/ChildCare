// lib/screens/aac_grid_screen.dart
// AAC Grid Screen — THE CORE SCREEN
// Motor-planning grid with fixed positions, 6x4, category tabs
// Agent: ok-computer (Agent C)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/database_service.dart';
import '../services/audio_service.dart';
import '../models/symbol_model.dart';
import '../widgets/symbol_button.dart';
import '../widgets/category_tab.dart';

class AACGridScreen extends StatefulWidget {
  const AACGridScreen({super.key});

  @override
  State<AACGridScreen> createState() => _AACGridScreenState();
}

class _AACGridScreenState extends State<AACGridScreen> {
  String _selectedCategory = 'all';
  bool _isParentMode = false;

  final List<Map<String, dynamic>> _categories = [
    {'key': 'all', 'label_en': 'All', 'label_si': 'සියල්ල', 'label_ta': 'அனைத்தும்', 'color': Color(0xFF00695C)},
    {'key': 'food', 'label_en': 'Food', 'label_si': 'කෑම', 'label_ta': 'உணவு', 'color': Color(0xFF2E7D32)},
    {'key': 'actions', 'label_en': 'Actions', 'label_si': 'ක්‍රියා', 'label_ta': 'செயல்கள்', 'color': Color(0xFF1565C0)},
    {'key': 'people', 'label_en': 'People', 'label_si': 'පුද්ගලයින්', 'label_ta': 'மக்கள்', 'color': Color(0xFFEF6C00)},
    {'key': 'places', 'label_en': 'Places', 'label_si': 'ස්ථාන', 'label_ta': 'இடங்கள்', 'color': Color(0xFF6A1B9A)},
    {'key': 'feelings', 'label_en': 'Feelings', 'label_si': 'හැඟීම්', 'label_ta': 'உணர்வுகள்', 'color': Color(0xFFF9A825)},
    {'key': 'descriptors', 'label_en': 'Descriptors', 'label_si': 'විශේෂණ', 'label_ta': 'விளக்கங்கள்', 'color': Color(0xFF00838F)},
    {'key': 'emergency', 'label_en': 'Emergency', 'label_si': 'හදිසි', 'label_ta': 'அவசரம்', 'color': Color(0xFFD84315)},
  ];

  List<AACSymbol> _symbols = [];

  @override
  void initState() {
    super.initState();
    _loadSymbols();
  }

  Future<void> _loadSymbols() async {
    final db = Provider.of<DatabaseService>(context, listen: false);
    final symbols = await db.getSymbols();
    setState(() {
      _symbols = symbols;
    });
  }

  List<AACSymbol> get _filteredSymbols {
    if (_selectedCategory == 'all') return _symbols;
    return _symbols.where((s) => s.category == _selectedCategory).toList();
  }

  void _onSymbolTap(AACSymbol symbol) {
    final audioService = Provider.of<AudioService>(context, listen: false);
    audioService.playSymbolAudio(symbol);
    _showSymbolOverlay(symbol);
  }

  void _showSymbolOverlay(AACSymbol symbol) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(24),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Symbol image
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: symbol.imagePath != null
                        ? Image.asset(
                            symbol.imagePath!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.image, size: 120, color: Colors.grey),
                          )
                        : const Icon(Icons.image, size: 120, color: Colors.grey),
                  ),
                ),
                // Labels in all 3 languages
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Text(
                        symbol.labelSinhala,
                        style: const TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        symbol.labelTamil,
                        style: const TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 20,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        symbol.labelEnglish,
                        style: const TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 18,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Play button
                IconButton(
                  iconSize: 56,
                  icon: const Icon(Icons.volume_up, color: Color(0xFF00695C)),
                  onPressed: () {
                    final audioService = Provider.of<AudioService>(context, listen: false);
                    audioService.playSymbolAudio(symbol);
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Tap anywhere to close',
                  style: TextStyle(
                    fontFamily: 'NotoSans',
                    fontSize: 14,
                    color: Colors.black38,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onSymbolLongPress() {
    _showParentMenu();
  }

  void _showParentMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Parent Menu',
                style: TextStyle(
                  fontFamily: 'NotoSans',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              _buildParentMenuButton(
                icon: Icons.support,
                label: 'Meltdown Helper',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/meltdown_helper');
                },
              ),
              const SizedBox(height: 12),
              _buildParentMenuButton(
                icon: Icons.mood,
                label: 'Mood Logger',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/mood_logger');
                },
              ),
              const SizedBox(height: 12),
              _buildParentMenuButton(
                icon: Icons.view_agenda,
                label: 'First-Then Builder',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/first_then');
                },
              ),
              const SizedBox(height: 12),
              _buildParentMenuButton(
                icon: Icons.settings,
                label: 'Parent Dashboard',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/parent_dashboard');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParentMenuButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: const Color(0xFF00695C)),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'NotoSans',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sahaya Voice'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning, color: Colors.white),
            tooltip: 'Crisis Card',
            onPressed: () => Navigator.of(context).pushNamed('/crisis_card'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category tabs
          CategoryTabBar(
            categories: _categories,
            selectedCategory: _selectedCategory,
            onCategorySelected: (category) {
              setState(() {
                _selectedCategory = category;
              });
            },
          ),
          // Symbol grid
          Expanded(
            child: GestureDetector(
              onLongPress: _onSymbolLongPress,
              child: _symbols.isEmpty
                  ? const Center(
                      child: Text(
                        'Loading symbols...',
                        style: TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 18,
                          color: Colors.black54,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 6,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: _filteredSymbols.length,
                      itemBuilder: (context, index) {
                        final symbol = _filteredSymbols[index];
                        return SymbolButton(
                          symbol: symbol,
                          onTap: () => _onSymbolTap(symbol),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      // Parent mode indicator
      floatingActionButton: GestureDetector(
        onLongPress: _onSymbolLongPress,
        child: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: Color(0xFF00695C),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.lock_outline, color: Colors.white),
        ),
      ),
    );
  }
}
