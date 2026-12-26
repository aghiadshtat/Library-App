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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrdersProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ordersProvider = context.watch<OrdersProvider>();
    final orders = ordersProvider.orders;
    final hasDates = _createdAt != null || _returnedAt != null;

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<OrdersProvider>().loadOrders(
              from: _createdAt,
              to: _returnedAt,
            );
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'My orders',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
              child: IconButton(
                tooltip: 'Notifications',
                onPressed: () => context.push(AppRoutes.notifications),
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
        ),
        body: Column(
          children: [
            OrdersDateFilter(
              createdAt: _createdAt,
              returnedAt: _returnedAt,
              hasDates: hasDates,
              onCreatedAtPressed: () => _pickDate(selectingCreatedAt: true),
              onReturnedAtPressed: () => _pickDate(selectingCreatedAt: false),
              onApply: _applyDateFilter,
              onClear: () {
                setState(() {
                  _createdAt = null;
                  _returnedAt = null;
                });
                context.read<OrdersProvider>().loadOrders();
              },
            ),
            Expanded(child: _buildOrdersList(ordersProvider, orders)),
          ],
        ),
        bottomNavigationBar: const MainBottomNavigationBar(selectedIndex: 1),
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

    if (provider.error != null && orders.isEmpty && orders.isEmpty) {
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

  Future<void> _applyDateFilter() async {
    if (_createdAt != null &&
        _returnedAt != null &&
        _createdAt!.isAfter(_returnedAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('From date cannot be after To date.')),
      );
      return;
    }

    await context.read<OrdersProvider>().loadOrders(
      from: _createdAt,
      to: _returnedAt,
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
      builder: (context, child) => TextButtonTheme(
        data: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        ),
        child: DatePickerTheme(
          data: DatePickerThemeData(
            backgroundColor: AppColors.surface,
            headerBackgroundColor: AppColors.primary,
            headerForegroundColor: AppColors.surface,
            dayForegroundColor: WidgetStateProperty.resolveWith((states) {
              return states.contains(WidgetState.selected)
                  ? AppColors.surface
                  : AppColors.textPrimary;
            }),
            dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
              return states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : null;
            }),
            todayForegroundColor: WidgetStatePropertyAll(AppColors.primary),
            todayBackgroundColor: WidgetStatePropertyAll(
              AppColors.primaryTransparent,
            ),
          ),
          child: child!,
        ),
      ),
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
