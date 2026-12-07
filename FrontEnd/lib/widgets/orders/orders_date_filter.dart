import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme/app_colors.dart';

class OrdersDateFilter extends StatelessWidget {
  const OrdersDateFilter({
    required this.createdAt,
    required this.returnedAt,
    required this.hasDates,
    required this.onCreatedAtPressed,
    required this.onReturnedAtPressed,
    required this.onApply,
    required this.onClear,
    super.key,
  });
  final DateTime? createdAt;
  final DateTime? returnedAt;
  final bool hasDates;
  final VoidCallback onCreatedAtPressed;
  final VoidCallback onReturnedAtPressed;
  final VoidCallback onApply;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final createdAtText = createdAt == null
        ? 'From'
        : DateFormat('yyyy-MM-dd').format(createdAt!);
    final returnedAtText = returnedAt == null
        ? 'To'
        : DateFormat('yyyy-MM-dd').format(returnedAt!);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onCreatedAtPressed,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    createdAtText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: onReturnedAtPressed,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    returnedAtText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              ElevatedButton(onPressed: onApply, child: const Text('Apply')),
              if (hasDates)
                TextButton(onPressed: onClear, child: const Text('Clear')),
            ],
          ),
        ],
      ),
    );
  }
}
