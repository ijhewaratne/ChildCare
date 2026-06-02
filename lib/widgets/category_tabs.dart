// /lib/widgets/category_tabs.dart
// Agent C: Horizontal scrollable category tabs above the symbol grid.

import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Horizontal category tab bar. Each tab is 120dp wide, 64dp tall.
/// Highlights selected category with accent color.
class CategoryTabs extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;
  final String language;

  const CategoryTabs({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: GridConfig.categoryTabHeight,
      color: AppColors.surface,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: Categories.orderedKeys.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final category = Categories.orderedKeys[index];
          final isSelected = category == selectedCategory;
          final color = Categories.color(category);
          final label = Categories.label(category, language);

          return InkWell(
            onTap: () => onCategorySelected(category),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 100,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: isSelected ? color.withOpacity(0.15) : AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? color : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
