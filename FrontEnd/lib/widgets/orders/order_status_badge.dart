import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status.toLowerCase()) {
      'preparing' => ('Preparing', AppColors.secondary),
      'sent' => ('Sent', AppColors.primary),
      'received' || 'recieved' => ('Received', AppColors.success),
      'returned' => ('Returned', AppColors.success),
      'canceled' => ('Canceled', AppColors.error),
      _ => ('Unknown status', AppColors.textSecondary),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
