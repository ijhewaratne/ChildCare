// lib/widgets/category_tab.dart
// Category Tab Bar — Horizontal scrollable, color-coded, active underline
// Agent: ok-computer (Agent C)

import 'package:flutter/material.dart';

class CategoryTabBar extends StatelessWidget {
  final List<Map<String, dynamic>> categories;
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const CategoryTabBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final key = category['key'] as String;
          final isSelected = selectedCategory == key;
          final color = category['color'] as Color;

          return GestureDetector(
            onTap: () => onCategorySelected(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              curve: Curves.linear,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? color.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        category['label_en'] as String,
                        style: TextStyle(
                          fontFamily: 'NotoSans',
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? color : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  // Active underline
                  if (isSelected)
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      height: 2,
                      width: 24,
                      color: color,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
