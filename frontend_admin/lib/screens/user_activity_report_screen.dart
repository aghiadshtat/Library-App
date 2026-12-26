import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../models/auth_user.dart';
import '../models/order.dart';
import '../models/order_status.dart';
import '../providers/orders_provider.dart';
import '../theme/app_colors.dart';

class UserActivityReportScreen extends StatefulWidget {
  const UserActivityReportScreen({super.key, required this.selectedUser});

  final AuthUser? selectedUser;

  @override
  State<UserActivityReportScreen> createState() =>
      _UserActivityReportScreenState();
}

class _UserActivityReportScreenState extends State<UserActivityReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.selectedUser != null) {
        context.read<OrdersProvider>().loadUserOrders(
          userId: widget.selectedUser!.id,
        );
      }
    });
  }

  @override
  void didUpdateWidget(covariant UserActivityReportScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selectedUser = widget.selectedUser;
    if (selectedUser != null && selectedUser.id != oldWidget.selectedUser?.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<OrdersProvider>().loadUserOrders(
            userId: selectedUser.id,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final compact = MediaQuery.sizeOf(context).width < 760;

    return Consumer<OrdersProvider>(
      builder: (context, ordersProvider, _) {
        final selectedUser = widget.selectedUser;
        return Padding(
          padding: EdgeInsets.all(compact ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                localizations.userActivityReport,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              if (selectedUser != null) ...[
                const SizedBox(height: 10),
                _UserIdentity(
                  user: selectedUser,
                  ordersProvider: ordersProvider,
                ),
                const SizedBox(height: 12),
                _HistorySection(provider: ordersProvider, compact: compact),
              ] else
                Expanded(
                  child: Center(
                    child: Text(
                      localizations.chooseUserPrompt,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 26,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _UserIdentity extends StatelessWidget {
  const _UserIdentity({required this.user, required this.ordersProvider});

  final AuthUser user;
  final OrdersProvider ordersProvider;
  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.primaryTransparent,
            foregroundColor: AppColors.primaryDark,
            child: Icon(Icons.person_outline),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${localizations.userName}: ${user.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              '${localizations.phoneNumber}: ${user.phone}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              '${localizations.walletBalance}: ${user.balance}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({required this.provider, required this.compact});

  final OrdersProvider provider;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final error = provider.userOrdersError;
    final empty = provider.userOrders.isEmpty;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  localizations.userBorrowHistory,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (provider.userOrdersTotal > 0)
                Text(
                  '${localizations.total}: ${provider.userOrdersTotal}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (provider.isLoadingUserOrders && !empty)
            const LinearProgressIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.background,
            ),
          if (error != null && !empty)
            _HistoryError(
              message: _ordersErrorMessage(localizations, error),
              onRetry: provider.retryUserOrders,
            ),
          if (provider.isLoadingUserOrders && empty)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (error != null && empty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _ordersErrorMessage(localizations, error),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                    TextButton(
                      onPressed: provider.retryUserOrders,
                      child: Text(localizations.retry),
                    ),
                  ],
                ),
              ),
            )
          else if (empty)
            Expanded(
              child: Center(
                child: Text(
                  localizations.noUserOrders,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            Expanded(
              child: compact
                  ? _CompactOrderList(orders: provider.userOrders)
                  : _DesktopOrderTable(
                      orders: provider.userOrders,
                      provider: provider,
                    ),
            ),
          if (compact && provider.userOrdersLastPage > 1)
            _HistoryPagination(provider: provider),
        ],
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(localizations.retry)),
        ],
      ),
    );
  }
}

class _DesktopOrderTable extends StatelessWidget {
  const _DesktopOrderTable({
    required this.orders,
    required this.provider,
  });

  final List<Order> orders;
  final OrdersProvider provider;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth < 1040
              ? 1040.0
              : constraints.maxWidth;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  Container(
                    height: 48,
                    color: AppColors.background,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        _TableHeader(localizations.requestColumn, flex: 1),
                        _TableHeader(localizations.borrowingDate, flex: 2),
                        _TableHeader(localizations.returnDate, flex: 2),
                        _TableHeader(localizations.borrowDuration, flex: 1),
                        _TableHeader(localizations.fees, flex: 2),
                        _TableHeader(localizations.paymentStatus, flex: 2),
                        _TableHeader(localizations.requestStatus, flex: 2),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: orders.length,
                      itemBuilder: (context, index) =>
                          _OrderTableRow(order: orders[index], index: index),
                    ),
                  ),
                  if (provider.userOrdersLastPage > 1)
                    Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.border),
                        ),
                      ),
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: _HistoryPagination(provider: provider),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader(this.label, {required this.flex});

  final String label;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _OrderTableRow extends StatelessWidget {
  const _OrderTableRow({required this.order, required this.index});

  final Order order;
  final int index;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Container(
      height: 58,
      color: index.isEven ? AppColors.surface : AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text('#${order.id}')),
          Expanded(flex: 2, child: Text(_formatDate(context, order.createdAt))),
          Expanded(
            flex: 2,
            child: Text(
              _formatDate(context, order.returnedAt ?? order.dueDate),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(localizations.daysCount(order.borrowDays)),
          ),
          Expanded(
            flex: 2,
            child: Text(_formatAmount(context, order.totalPrice)),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _paymentStatusLabel(localizations, order.paymentStatus),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _OrderStatusBadge(status: order.status),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactOrderList extends StatelessWidget {
  const _CompactOrderList({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _CompactOrderCard(order: orders[index]),
    );
  }
}

class _CompactOrderCard extends StatelessWidget {
  const _CompactOrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orderCardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  localizations.orderNumber(order.id),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 12),
          _OrderDetail(
            label: localizations.borrowingDate,
            value: _formatDate(context, order.createdAt),
          ),
          _OrderDetail(
            label: localizations.returnDate,
            value: _formatDate(context, order.returnedAt ?? order.dueDate),
          ),
          _OrderDetail(
            label: localizations.borrowDuration,
            value: localizations.daysCount(order.borrowDays),
          ),
          _OrderDetail(
            label: localizations.fees,
            value: _formatAmount(context, order.totalPrice),
          ),
          _OrderDetail(
            label: localizations.paymentStatus,
            value: _paymentStatusLabel(localizations, order.paymentStatus),
          ),
        ],
      ),
    );
  }
}

class _OrderDetail extends StatelessWidget {
  const _OrderDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _OrderStatusBadge extends StatelessWidget {
  const _OrderStatusBadge({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final (label, background, foreground) = switch (status) {
      OrderStatus.preparing => (
        localizations.preparing,
        AppColors.primaryTransparent,
        AppColors.primaryDark,
      ),
      OrderStatus.sent => (
        localizations.sent,
        AppColors.accentTransparent,
        AppColors.accentDark,
      ),
      OrderStatus.received => (
        localizations.received,
        AppColors.secondaryTransparent,
        AppColors.primaryDark,
      ),
      OrderStatus.returned => (
        localizations.returned,
        AppColors.cardBackground,
        AppColors.primaryDark,
      ),
      OrderStatus.canceled => (
        localizations.canceled,
        AppColors.error.withValues(alpha: 0.12),
        AppColors.error,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _HistoryPagination extends StatelessWidget {
  const _HistoryPagination({required this.provider});

  final OrdersProvider provider;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final page = provider.userOrdersCurrentPage;
    final userId = provider.userOrdersUserId;
    if (userId == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          IconButton(
            tooltip: localizations.previousPage,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            onPressed: page > 1 && !provider.isLoadingUserOrders
                ? () => provider.loadUserOrders(userId: userId, page: page - 1)
                : null,
            icon: const Icon(Icons.chevron_left, size: 19),
          ),
          Text(
            '$page / ${provider.userOrdersLastPage}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          IconButton(
            tooltip: localizations.nextPage,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            onPressed:
                page < provider.userOrdersLastPage &&
                    !provider.isLoadingUserOrders
                ? () => provider.loadUserOrders(userId: userId, page: page + 1)
                : null,
            icon: const Icon(Icons.chevron_right, size: 19),
          ),
        ],
      ),
    );
  }
}

String _formatDate(BuildContext context, DateTime? date) {
  if (date == null) {
    return S.of(context).notAvailable;
  }
  final locale = Localizations.localeOf(context).toString();
  return intl.DateFormat.yMd(locale).format(date.toLocal());
}

String _formatAmount(BuildContext context, double amount) {
  final locale = Localizations.localeOf(context).toString();
  final formatted = intl.NumberFormat('#,##0.##', locale).format(amount);
  return S.of(context).formattedBalance(formatted);
}

String _paymentStatusLabel(S localizations, String? status) {
  return switch (status) {
    'paid' => localizations.paid,
    'unpaid' => localizations.unpaid,
    'partially_paid' => localizations.partially_paid,
    _ => localizations.notAvailable,
  };
}

String _ordersErrorMessage(S localizations, AppException error) {
  return switch (error.type) {
    AppExceptionType.unauthorized ||
    AppExceptionType.sessionExpired => localizations.sessionExpired,
    AppExceptionType.forbidden => localizations.adminAccessDenied,
    AppExceptionType.network => localizations.networkError,
    AppExceptionType.timeout => localizations.timeoutError,
    AppExceptionType.server => localizations.serverError,
    AppExceptionType.validation ||
    AppExceptionType.conflict ||
    AppExceptionType.unknown => localizations.ordersLoadFailed,
  };
}
