import 'package:flutter/material.dart';

import '../../generated/l10n.dart';
import '../../models/book_category.dart';
import '../../theme/app_colors.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    required this.categories,
    required this.selectedCategoryIds,
    required this.onClear,
    required this.onCategoryToggled,
    super.key,
  });

  final List<BookCategory> categories;
  final Set<String> selectedCategoryIds;
  final VoidCallback onClear;
  final ValueChanged<BookCategory> onCategoryToggled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        children: [
          _buildChip(
            label: S.of(context).all,
            selected: selectedCategoryIds.isEmpty,
            onTap: onClear,
          ),
          for (final category in categories) ...[
            const SizedBox(width: 10),
            _buildChip(
              label: category.name,
              selected: selectedCategoryIds.contains(category.id),
              onTap: () => onCategoryToggled(category),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: AppColors.cardBackground,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: selected ? AppColors.surface : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
    );
  }
}
