import 'package:flutter/material.dart';

import '../../generated/l10n.dart';
import '../../theme/app_colors.dart';

class CartFloatingActionButton extends StatelessWidget {
  const CartFloatingActionButton({
    required this.itemCount,
    required this.onPressed,
    super.key,
  });

  final int itemCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      tooltip: S.of(context).openCart,
      onPressed: onPressed,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.surface,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shopping_cart_outlined),
          if (itemCount > 0)
            Positioned(
              right: -11,
              top: -10,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: AppColors.error,
                child: Text(
                  '$itemCount',
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
