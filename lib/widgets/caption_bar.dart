// /lib/widgets/caption_bar.dart
// Agent C: Caption display showing current sentence being built + clear button.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/symbol_provider.dart';
import '../utils/constants.dart';

class CaptionBar extends StatelessWidget {
  const CaptionBar({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final provider = context.watch<SymbolProvider>();
    final caption = provider.getCaption(lang);

    return Container(
      height: GridConfig.captionBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.textSecondary.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          // Clear button.
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: provider.hasSentence ? () => provider.clearSentence() : null,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                child: Icon(
                  Icons.clear,
                  size: 24,
                  color: provider.hasSentence
                      ? AppColors.textSecondary
                      : AppColors.textSecondary.withOpacity(0.3),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Caption text.
          Expanded(
            child: AnimatedOpacity(
              opacity: provider.hasSentence ? 1.0 : 0.5,
              duration: const Duration(milliseconds: 150),
              child: Text(
                caption.isNotEmpty ? caption : Tr.tapToSpeak(lang),
                style: TextStyle(
                  fontSize: caption.isNotEmpty ? 18 : 14,
                  fontWeight: caption.isNotEmpty ? FontWeight.w600 : FontWeight.normal,
                  color: caption.isNotEmpty ? AppColors.textPrimary : AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),

          // Sentence dot indicators.
          if (provider.sentence.isNotEmpty)
            Row(
              children: provider.sentence.take(6).map((s) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
