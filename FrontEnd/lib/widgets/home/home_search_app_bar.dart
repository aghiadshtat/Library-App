import 'package:flutter/material.dart';

import '../../generated/l10n.dart';
import '../../theme/app_colors.dart';

class HomeSearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeSearchAppBar({
    required this.controller,
    required this.onSearchChanged,
    required this.onNotificationsPressed,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onNotificationsPressed;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: preferredSize.height,
      titleSpacing: 16,
      title: TextField(
        controller: controller,
        onChanged: onSearchChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: S.of(context).searchBooks,
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        IconButton(
          tooltip: S.of(context).notifications,
          onPressed: onNotificationsPressed,
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
