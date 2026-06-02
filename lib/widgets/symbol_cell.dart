// /lib/widgets/symbol_cell.dart
// Agent C: Individual AAC symbol button. 80x80dp minimum tap target.
// Shows ARASAAC image (placeholder), trilingual label, category border.

import 'package:flutter/material.dart';

import '../models/symbol_model.dart';
import '../utils/constants.dart';

/// A single AAC grid cell. Fixed position — never auto-sorts.
/// 80x80dp minimum tap target per PRD accessibility requirement.
class SymbolCell extends StatelessWidget {
  final SymbolModel symbol;
  final String language;
  final bool isHighlighted;
  final VoidCallback onTap;

  const SymbolCell({
    super.key,
    required this.symbol,
    required this.language,
    this.isHighlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = _hexToColor(symbol.categoryColor ?? '#607D8B');
    final primaryLabel = symbol.labelFor(language);

    return Material(
      color: isHighlighted ? borderColor.withOpacity(0.15) : AppColors.surface,
      borderRadius: BorderRadius.circular(8),
      elevation: isHighlighted ? 4 : 1,
      shadowColor: isHighlighted ? borderColor.withOpacity(0.4) : Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        splashColor: borderColor.withOpacity(0.2),
        child: Container(
          constraints: const BoxConstraints(
            minWidth: GridConfig.cellMinSize,
            minHeight: GridConfig.cellMinSize,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isHighlighted ? borderColor : borderColor.withOpacity(0.3),
              width: isHighlighted ? 3 : 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Symbol image placeholder.
              // In production, loads from assets/symbols/{symbol.id}.png
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Center(
                      child: Text(
                        symbol.arasaacKeyword,
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary.withOpacity(0.5),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),

              // Labels.
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Primary language label.
                      Text(
                        primaryLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isHighlighted ? borderColor : AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Secondary language label (smaller).
                      if (_showSecondaryLabel())
                        Text(
                          _secondaryLabel(),
                          style: TextStyle(
                            fontSize: 9,
                            color: AppColors.textSecondary.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _showSecondaryLabel() {
    // Show a secondary label if it's different from primary.
    return _secondaryLabel() != symbol.labelFor(language);
  }

  String _secondaryLabel() {
    // Show English if primary is Sinhala/Tamil, else show Sinhala.
    if (language != 'en') return symbol.labelEn;
    return symbol.labelSi;
  }

  static Color _hexToColor(String hex) {
    final hexCode = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }
}
