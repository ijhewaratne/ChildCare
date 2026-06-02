// /lib/screens/aac_board_screen.dart
// Agent C: Main AAC communication board. 4x3 fixed grid, category tabs, caption bar.
// This is the screen the child spends 90% of their time on.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/symbol_provider.dart';
import '../providers/profile_provider.dart';
import '../services/audio_service.dart';
import '../services/caption_service.dart';
import '../models/symbol_model.dart';
import '../utils/constants.dart';

import '../widgets/symbol_cell.dart';
import '../widgets/caption_bar.dart';
import '../widgets/category_tabs.dart';
import '../widgets/crisis_card_button.dart';

import 'meltdown_helper_screen.dart';
import 'mood_log_screen.dart';
import 'settings_screen.dart';

class AACBoardScreen extends StatelessWidget {
  const AACBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;

    return Scaffold(
      backgroundColor: AppColors.background,
      // Crisis card button floats on top of all content.
      floatingActionButton: const CrisisCardButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      body: SafeArea(
        child: Column(
          children: [
            // ── Caption Bar ──
            const CaptionBar(),

            // ── Category Tabs ──
            CategoryTabs(
              selectedCategory: context.watch<SymbolProvider>().currentCategory,
              onCategorySelected: (cat) => context.read<SymbolProvider>().setCategory(cat),
              language: lang,
            ),

            // ── Symbol Grid ──
            Expanded(
              child: _buildGrid(context, lang),
            ),

            // ── Bottom Navigation ──
            _buildBottomNav(context, lang),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context, String lang) {
    final symbolProvider = context.watch<SymbolProvider>();

    if (symbolProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final symbols = symbolProvider.currentSymbols;

    if (symbols.isEmpty) {
      return Center(
        child: Text(
          'No symbols on this page',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(GridConfig.cellSpacing),
      child: Column(
        children: [
          // Page indicator.
          if (symbolProvider.maxPage > 1)
            _buildPageIndicator(context, symbolProvider),

          // Grid.
          Expanded(
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(), // No scroll within page.
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: GridConfig.columns,
                childAspectRatio: 1.0,
                crossAxisSpacing: GridConfig.cellSpacing,
                mainAxisSpacing: GridConfig.cellSpacing,
              ),
              itemCount: symbols.length,
              itemBuilder: (context, index) {
                final symbol = symbols[index];
                final isInSentence = symbolProvider.sentence.contains(symbol);
                final isLastPlayed = symbolProvider.lastPlayedSymbolId == symbol.id;

                return SymbolCell(
                  symbol: symbol,
                  language: lang,
                  isHighlighted: isInSentence || isLastPlayed,
                  onTap: () => _onSymbolTap(context, symbol),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator(BuildContext context, SymbolProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: provider.currentPage > 1 ? provider.prevPage : null,
            iconSize: 32,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
          Text(
            '${provider.currentPage} / ${provider.maxPage}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: provider.currentPage < provider.maxPage ? provider.nextPage : null,
            iconSize: 32,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ],
      ),
    );
  }

  void _onSymbolTap(BuildContext context, SymbolModel symbol) {
    final symbolProvider = context.read<SymbolProvider>();
    final audioService = context.read<AudioService>();
    final lang = context.read<SettingsProvider>().language;

    // Add to sentence.
    symbolProvider.tapSymbol(symbol);

    // Play audio for this symbol.
    final audioPath = symbol.audioPathFor(lang);
    if (audioPath != null) {
      audioService.play(audioPath);
    } else {
      // Fallback: try other languages or play silent beep.
      final fallbackPath = symbol.audioSiPath ?? symbol.audioTaPath ?? symbol.audioEnPath;
      if (fallbackPath != null) {
        audioService.play(fallbackPath);
      }
    }
  }

  Widget _buildBottomNav(BuildContext context, String lang) {
    return Container(
      height: GridConfig.bottomNavHeight,
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _navButton(
            context: context,
            icon: Icons.cleaning_services,
            label: Tr.clear(lang),
            onTap: () => context.read<SymbolProvider>().clearSentence(),
          ),
          _navButton(
            context: context,
            icon: Icons.help_outline,
            label: Tr.meltdownHelper(lang),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MeltdownHelperScreen()),
            ),
            color: AppColors.warning,
          ),
          _navButton(
            context: context,
            icon: Icons.play_circle_filled,
            label: Tr.play(lang),
            onTap: () => _playFullSentence(context),
            color: AppColors.primary,
            isLarge: true,
          ),
          _navButton(
            context: context,
            icon: Icons.bookmark_border,
            label: Tr.moodLog(lang),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MoodLogScreen()),
            ),
          ),
          _navButton(
            context: context,
            icon: Icons.settings,
            label: Tr.settings(lang),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
    bool isLarge = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: isLarge ? 88 : 64,
        height: GridConfig.bottomNavHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: isLarge ? 36 : 24,
              color: color ?? AppColors.textSecondary,
            ),
            if (!isLarge)
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: color ?? AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }

  void _playFullSentence(BuildContext context) async {
    final symbolProvider = context.read<SymbolProvider>();
    final audioService = context.read<AudioService>();
    final lang = context.read<SettingsProvider>().language;

    final sentence = symbolProvider.sentence;
    if (sentence.isEmpty) return;

    // Play each symbol's audio sequentially.
    final paths = sentence
        .map((s) => s.audioPathFor(lang) ?? s.audioSiPath ?? s.audioTaPath ?? s.audioEnPath)
        .whereType<String>()
        .toList();

    if (paths.isNotEmpty) {
      await audioService.playSequence(paths);
    }
  }
}
