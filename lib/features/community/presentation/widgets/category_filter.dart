/// KisanForge AI - Category Filter Widget
/// Horizontal scrollable category filter for community

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/community_post.dart';

class CategoryFilter extends StatelessWidget {
  final String? selectedCategory;
  final Function(String?) onCategorySelected;

  const CategoryFilter({
    super.key,
    this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          // All filter
          _buildChip(
            label: 'All',
            labelLocal: 'सर्व',
            icon: Icons.dashboard_rounded,
            isSelected: selectedCategory == null,
            onTap: () => onCategorySelected(null),
          ),
          // Category chips
          ...PostCategory.all.map((category) {
            return _buildChip(
              label: PostCategory.getDisplayName(category),
              labelLocal: PostCategory.getLocalName(category),
              icon: _getCategoryIcon(category),
              isSelected: selectedCategory == category,
              onTap: () => onCategorySelected(category),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required String labelLocal,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryGreen
                : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? AppTheme.primaryGreen
                  : AppTheme.slate200,
              width: 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.primaryGreen.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : AppTheme.slate600,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppTheme.slate700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case PostCategory.cropCare:
        return Icons.grass_rounded;
      case PostCategory.pestControl:
        return Icons.bug_report_rounded;
      case PostCategory.irrigation:
        return Icons.water_drop_rounded;
      case PostCategory.marketing:
        return Icons.storefront_rounded;
      case PostCategory.equipment:
        return Icons.agriculture_rounded;
      case PostCategory.weather:
        return Icons.cloud_rounded;
      case PostCategory.government:
        return Icons.account_balance_rounded;
      case PostCategory.success:
        return Icons.emoji_events_rounded;
      case PostCategory.question:
        return Icons.help_outline_rounded;
      case PostCategory.tip:
        return Icons.lightbulb_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
