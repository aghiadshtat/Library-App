import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/borrowing_order.dart';
import '../../theme/app_colors.dart';
import 'order_status_badge.dart';

class OrderDetailsSheet extends StatelessWidget {
  const OrderDetailsSheet({required this.order, super.key});

  final BorrowingOrder order;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: ListView(
          shrinkWrap: true,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${order.id}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                OrderStatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Order details',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.textPrimary),
            ),
            if (order.createdAt != null)
              _DetailLine(
                label:
                    'Ordered: ${DateFormat.yMMMd().format(order.createdAt!)}',
              ),
            if (order.dueDate != null)
              _DetailLine(
                label:
                    'Return by: ${DateFormat.yMMMd().format(order.dueDate!)}',
              ),
            if (order.approvedAt != null)
              _DetailLine(
                label:
                    'Approved: ${DateFormat.yMMMd().format(order.approvedAt!)}',
              ),
            if (order.returnedAt != null)
              _DetailLine(
                label:
                    'Returned: ${DateFormat.yMMMd().format(order.returnedAt!)}',
              ),
            _DetailLine(
              label: 'Total: ${order.totalPrice.toStringAsFixed(2)}',
              isEmphasized: true,
            ),
            const SizedBox(height: 12),
            Text(
              '${order.items.fold<int>(0, (total, item) => total + item.quantity)} books',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (order.items.isEmpty)
              const Text('Book details unavailable')
            else
              for (final item in order.items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(item.bookTitle ?? 'Book details unavailable'),
                  subtitle: Text(
                    '${item.quantity} × ${item.itemPrice.toStringAsFixed(2)}',
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, this.isEmphasized = false});

  final String label;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: isEmphasized ? AppColors.primaryDark : AppColors.textSecondary,
          fontWeight: isEmphasized ? FontWeight.w700 : null,
        ),
      ),
    );
  }
}
