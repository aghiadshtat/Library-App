import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/borrowing_order.dart';
import '../../theme/app_colors.dart';
import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({required this.order, required this.onTap, super.key});

  final BorrowingOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = order.createdAt;
    final totalCopies = order.items.fold<int>(0, (total, item) => total + 1);
    final summary = totalCopies == 1 && order.items.isNotEmpty
        ? (order.items.first.bookTitle ?? 'Book details unavailable')
        : '$totalCopies books';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Order #${order.id}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  OrderStatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 8),
              if (date != null)
                Text(
                  'Ordered: ${DateFormat.yMMMd().format(date)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
              if (order.dueDate != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Return by: ${DateFormat.yMMMd().format(order.dueDate!)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Total: ${order.totalPrice.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
