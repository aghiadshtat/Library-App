import 'package:flutter/material.dart';
import 'dart:async';
import '../../theme/app_colors.dart';

class HomeSearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeSearchAppBar({
    required this.controller,
    required this.onSearchChanged,
    required this.onNotificationsPressed,
    required this.walletBalance,
    required this.isLoadingWallet,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onNotificationsPressed;
  final double? walletBalance;
  final bool isLoadingWallet;

  @override
  Size get preferredSize => const Size.fromHeight(128);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 56,
      titleSpacing: 16,

      title: const Text(
        'Library',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 23,
          fontWeight: FontWeight.bold,
        ),
      ),

      actions: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.attach_money_rounded,
              color: AppColors.primary,
              size: 21,
            ),
            const SizedBox(width: 2),
            if (isLoadingWallet)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            else
              Text(
                walletBalance == null
                    ? '--'
                    : walletBalance!.toStringAsFixed(2),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
          ],
        ),

        const SizedBox(width: 8),

        IconButton(
          tooltip: 'Notifications',
          onPressed: onNotificationsPressed,
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(width: 4),
      ],

      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            controller: controller,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search books',
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.textSecondary,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
