import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../theme/app_colors.dart';

class DashboardTopBar extends StatelessWidget {
  const DashboardTopBar({
    required this.searchController,
    required this.onSearchChanged,
    required this.onNotificationsPressed,
    required this.unreadNotificationsCount,
    this.searchHint,
    this.onSearchTap,
    this.searchReadOnly = false,
    super.key,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onNotificationsPressed;
  final int unreadNotificationsCount;
  final String? searchHint;
  final VoidCallback? onSearchTap;
  final bool searchReadOnly;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Container(
      height: 76,
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                onTap: onSearchTap,
                readOnly: searchReadOnly,
                decoration: InputDecoration(
                  hintText: searchHint ?? localizations.searchBooks,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: searchController,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return IconButton(
                        tooltip: localizations.clearSearch,
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.primaryDark,
                        ),
                      );
                    },
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: localizations.notifications,
            onPressed: onNotificationsPressed,
            icon: Badge(
              isLabelVisible: unreadNotificationsCount > 0,
              label: Text(
                unreadNotificationsCount > 99
                    ? '99+'
                    : '$unreadNotificationsCount',
              ),
              child: const Icon(Icons.notifications_none_outlined),
            ),
            color: AppColors.primaryDark,
          ),
        ],
      ),
    );
  }
}
