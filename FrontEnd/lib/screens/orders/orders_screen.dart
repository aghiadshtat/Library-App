import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/borrowing_order.dart';
import '../../providers/orders_provider.dart';
import '../../routing/routes.dart';
import '../../theme/app_colors.dart';
import '../../widgets/main/bottom_navigation_bar.dart';
import '../../widgets/orders/order_card.dart';
import '../../widgets/orders/order_details_sheet.dart';
import '../../widgets/orders/orders_date_filter.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  DateTime? _createdAt;
  DateTime? _returnedAt;

  @override
  void initState() {
    super.initState();
    context.read<OrdersProvider>().loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final ordersProvider = context.watch<OrdersProvider>();
    final orders = ordersProvider.orders;
    final hasDates = _createdAt != null || _returnedAt != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My orders'),
        actions: [
          IconButton(
            tooltip: 'Refresh orders',
            onPressed: ordersProvider.isLoading
                ? null
                : () {
                    setState(() {
                      _createdAt = null;
                      _returnedAt = null;
                    });
                    ordersProvider.loadOrders();
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          OrdersDateFilter(
            createdAt: _createdAt,
            returnedAt: _returnedAt,
            hasDates: hasDates,
            onCreatedAtPressed: () =>
                _pickDate(selectingCreatedAt: true),
            onReturnedAtPressed: () =>
                _pickDate(selectingCreatedAt: false),
            onApply: _showBackendFilterNotice,
            onClear: () {
              setState(() {
                _createdAt = null;
                _returnedAt = null;
              });
            },
          ),
          Expanded(
            child: _buildOrdersList(ordersProvider, orders),
          ),
        ],
      ),
      bottomNavigationBar: MainBottomNavigationBar(
        selectedIndex: 1,
        onDestinationSelected: (index) {
          if (index == 0) {
            context.go(AppRoutes.home);
          } else if (index != 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('This page will be added in a later step.'),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildOrdersList(
    OrdersProvider provider,
    List<BorrowingOrder> orders,
  ) {
    if (provider.isLoading && orders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if ((provider.status == OrdersStatus.error || provider.error != null) &&
        orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.error ?? 'Could not load your orders.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => provider.loadOrders(),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (orders.isEmpty) {
      return Center(
        child: Text(
          'You have no borrowing orders yet.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      itemCount:
          orders.length +
          (provider.hasMore ? 1 : 0) +
          (provider.error != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (provider.error != null && index == 0) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(provider.error!, textAlign: TextAlign.center),
                TextButton(
                  onPressed: () => provider.loadOrders(),
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }

        final lastOrderIndex = index - (provider.error != null ? 1 : 0);
        if (lastOrderIndex == orders.length) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: OutlinedButton(
              onPressed: provider.isLoadingMore
                  ? null
                  : () => provider.loadMore(),
              child: provider.isLoadingMore
                  ? const Text('Loading more orders...')
                  : const Text('Load more orders'),
            ),
          );
        }

        final order = orders[lastOrderIndex];
        return OrderCard(
          order: order,
          onTap: () => _showOrderDetails(context, order),
        );
      },
    );
  }

  void _showBackendFilterNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Backend date filtering is not connected yet.'),
      ),
    );
  }

  Future<void> _pickDate({required bool selectingCreatedAt}) async {
    final now = DateTime.now();
    final currentDate = selectingCreatedAt ? _createdAt : _returnedAt;
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDate ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
    );

    if (selectedDate == null || !mounted) {
      return;
    }

    setState(() {
      if (selectingCreatedAt) {
        _createdAt = selectedDate;
      } else {
        _returnedAt = selectedDate;
      }
    });
  }

  void _showOrderDetails(BuildContext context, BorrowingOrder order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => OrderDetailsSheet(order: order),
    );
  }
}
