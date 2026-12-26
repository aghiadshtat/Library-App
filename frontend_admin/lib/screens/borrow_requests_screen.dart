import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../models/borrowing_dashboard_statistics.dart';
import '../models/order.dart';
import '../models/order_status.dart';
import '../providers/orders_provider.dart';
import '../theme/app_colors.dart';

class BorrowRequestsScreen extends StatefulWidget {
  const BorrowRequestsScreen({super.key});

  @override
  State<BorrowRequestsScreen> createState() => _BorrowRequestsScreenState();
}

class _BorrowRequestsScreenState extends State<BorrowRequestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<OrdersProvider>().loadOrders();
        context.read<OrdersProvider>().loadDashboardStatistics();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final locale = Localizations.localeOf(context).toString();

    return Consumer<OrdersProvider>(
      builder: (context, provider, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;
            return Padding(
              padding: EdgeInsets.zero,
              child: ListView(
                padding: EdgeInsets.all(compact ? 16 : 28),
                children: [
                  Text(
                    localizations.borrowRequests,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 18),
                  _Statistics(
                    provider: provider,
                    compact: compact,
                    locale: locale,
                  ),
                  const SizedBox(height: 16),
                  _OrderFilters(provider: provider, locale: locale),
                  const SizedBox(height: 12),
                  if (provider.error != null && provider.orders.isNotEmpty)
                    _ErrorBanner(
                      message: _errorMessage(localizations, provider.error!),
                      retryLabel: localizations.retry,
                      onRetry: provider.retry,
                    ),
                  if (provider.updateError != null)
                    _ErrorBanner(
                      message: _errorMessage(
                        localizations,
                        provider.updateError!,
                        isUpdate: true,
                      ),
                      retryLabel: localizations.dismiss,
                      onRetry: () {
                        ScaffoldMessenger.of(context).clearSnackBars();
                        provider.clearUpdateError();
                      },
                    ),
                  if (provider.isLoading && provider.orders.isNotEmpty)
                    const LinearProgressIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.background,
                    ),
                  if (provider.isLoading && provider.orders.isEmpty)
                    SizedBox(
                      height: 240,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 12),
                            Text(localizations.loadingOrders),
                          ],
                        ),
                      ),
                    )
                  else if (provider.error != null && provider.orders.isEmpty)
                    SizedBox(
                      height: 240,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppColors.error,
                              size: 40,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _errorMessage(localizations, provider.error!),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: provider.retry,
                              child: Text(localizations.retry),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (provider.orders.isEmpty)
                    SizedBox(
                      height: 180,
                      child: Center(child: Text(localizations.noOrdersToShow)),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.orders.length,
                      itemBuilder: (context, index) {
                        final order = provider.orders[index];
                        return _OrderCard(
                          order: order,
                          locale: locale,
                          provider: provider,
                          onAction: _runOrderAction,
                        );
                      },
                    ),
                  if (provider.lastPage > 1)
                    _OrdersPagination(provider: provider),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _runOrderAction(
    Order order,
    Future<void> Function(int id) action,
    String title,
    String confirmation,
    String confirmLabel,
    String successMessage,
  ) async {
    final localizations = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(confirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(localizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final provider = context.read<OrdersProvider>();
    await action(order.id);
    if (!mounted) {
      return;
    }

    final error = provider.updateError;
    final message = error == null
        ? successMessage
        : _errorMessage(S.of(context), error, isUpdate: true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _errorMessage(
    S localizations,
    AppException error, {
    bool isUpdate = false,
  }) {
    if (error.message.trim().isNotEmpty &&
        error.message != 'Unexpected error' &&
        (error.type == AppExceptionType.validation ||
            error.type == AppExceptionType.unknown ||
            error.type == AppExceptionType.conflict ||
            error.type == AppExceptionType.server)) {
      final fieldMessages = error.fieldErrors.values
          .expand((messages) => messages)
          .where((message) => message.trim().isNotEmpty)
          .toList();
      if (fieldMessages.isNotEmpty) {
        return fieldMessages.join('\n');
      }
      return error.message;
    }
    return switch (error.type) {
      AppExceptionType.unauthorized ||
      AppExceptionType.sessionExpired => localizations.sessionExpired,
      AppExceptionType.forbidden => localizations.adminAccessDenied,
      AppExceptionType.conflict =>
        isUpdate
            ? localizations.orderUpdateFailed
            : localizations.ordersLoadFailed,
      AppExceptionType.network => localizations.networkError,
      AppExceptionType.timeout => localizations.timeoutError,
      AppExceptionType.server => localizations.serverError,
      AppExceptionType.validation || AppExceptionType.unknown =>
        isUpdate
            ? localizations.orderUpdateFailed
            : localizations.ordersLoadFailed,
    };
  }
}

class _Statistics extends StatelessWidget {
  const _Statistics({
    required this.provider,
    required this.compact,
    required this.locale,
  });

  final OrdersProvider provider;
  final bool compact;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final statistics = provider.dashboardStatistics;
    if (statistics == null) {
      return Card(
        color: AppColors.cardBackground,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              provider.isLoadingDashboardStatistics ||
                  provider.dashboardStatisticsError == null
              ? Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Text(localizations.loadingBorrowStatistics),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(localizations.borrowStatisticsLoadFailed),
                    TextButton.icon(
                      onPressed: provider.loadDashboardStatistics,
                      icon: const Icon(Icons.refresh),
                      label: Text(localizations.retry),
                    ),
                  ],
                ),
        ),
      );
    }

    final content = [
      _BorrowedBooksCountCard(
        currentlyBorrowed: statistics.currentlyBorrowedBooks,
        thisMonth: statistics.borrowedBooksThisMonth,
      ),
      _TopBorrowedBooksCard(
        books: statistics.topBorrowedBooksThisMonth,
        locale: locale,
      ),
    ];
    const statisticsHeight = 196.0;
    final summary = compact
        ? Column(
            children: [
              SizedBox(height: statisticsHeight, child: content[0]),
              const SizedBox(height: 10),
              SizedBox(height: statisticsHeight, child: content[1]),
            ],
          )
        : SizedBox(
            height: statisticsHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: content[0]),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: content[1]),
              ],
            ),
          );
    if (provider.dashboardStatisticsError != null) {
      return Column(
        children: [
          summary,
          const SizedBox(height: 8),
          _ErrorBanner(
            message: localizations.borrowStatisticsLoadFailed,
            retryLabel: localizations.retry,
            onRetry: provider.loadDashboardStatistics,
          ),
        ],
      );
    }
    return summary;
  }
}

class _BorrowedBooksCountCard extends StatelessWidget {
  const _BorrowedBooksCountCard({
    required this.currentlyBorrowed,
    required this.thisMonth,
  });

  final int currentlyBorrowed;
  final int thisMonth;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(9)),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: Icon(
                      Icons.menu_book_outlined,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: Icon(
                      Icons.library_books_sharp,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BorrowCountLine(
                    label: localizations.currentlyBorrowedBooks,
                    count: currentlyBorrowed,
                  ),
                  const SizedBox(height: 10),
                  _BorrowCountLine(
                    label: localizations.borrowedBooksThisMonth,
                    count: thisMonth,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BorrowCountLine extends StatelessWidget {
  const _BorrowCountLine({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          '$count',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

class _TopBorrowedBooksCard extends StatelessWidget {
  const _TopBorrowedBooksCard({required this.books, required this.locale});

  final List<TopBorrowedBook> books;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.topBorrowedBooksThisMonth,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (books.isEmpty)
              Text(localizations.noBorrowedBooksThisMonth)
            else
              for (var index = 0; index < books.length; index++)
                Padding(
                  padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: AppColors.cardBackground,
                        child: Text('${index + 1}'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _bookTitle(books[index]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        localizations.borrowedCount(books[index].totalBorrowed),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }

  String _bookTitle(TopBorrowedBook book) {
    final localizedTitle = locale.startsWith('ar')
        ? book.titleAr
        : book.titleEn;
    return localizedTitle.isNotEmpty
        ? localizedTitle
        : (book.titleEn.isNotEmpty ? book.titleEn : book.titleAr);
  }
}

class _OrderFilters extends StatelessWidget {
  const _OrderFilters({required this.provider, required this.locale});

  final OrdersProvider provider;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Card(
      color: AppColors.cardBackground,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _DateFilterButton(
                  label: localizations.fromDate,
                  date: provider.fromDate,
                  locale: locale,
                  onPressed: () => _selectDate(context, provider, true),
                ),
                _DateFilterButton(
                  label: localizations.toDate,
                  date: provider.toDate,
                  locale: locale,
                  onPressed: () => _selectDate(context, provider, false),
                ),
                TextButton(
                  onPressed:
                      provider.fromDate == null && provider.toDate == null
                      ? null
                      : provider.clearDateRange,
                  child: Text(localizations.clear),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final filter in OrderStatusFilter.values)
                  FilterChip(
                    label: Text(_filterLabel(localizations, filter)),
                    selected: provider.statusFilter == filter,
                    selectedColor:
                        AppColors.primary, // لون الخلفية عند الاختيار
                    checkmarkColor: AppColors.surface, // لون علامة الصح
                    backgroundColor:
                        AppColors.surface, // لون الخلفية قبل الاختيار
                    labelStyle: TextStyle(
                      color: provider.statusFilter == filter
                          ? AppColors.surface
                          : AppColors.textPrimary,
                    ),
                    onSelected: (_) => provider.setStatusFilter(filter),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    OrdersProvider provider,
    bool isFrom,
  ) async {
    final selectedDate = isFrom ? provider.fromDate : provider.toDate;
    final firstDate = isFrom
        ? DateTime(2000)
        : provider.fromDate ?? DateTime(2000);
    final lastDate = isFrom
        ? provider.toDate ?? DateTime(2100)
        : DateTime(2100);
    final selectedOrToday = selectedDate ?? DateTime.now();
    final initialDate = selectedOrToday.isBefore(firstDate)
        ? firstDate
        : selectedOrToday.isAfter(lastDate)
        ? lastDate
        : selectedOrToday;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (date == null) {
      return;
    }
    await provider.setDateRange(
      from: isFrom ? date : provider.fromDate,
      to: isFrom ? provider.toDate : date,
    );
  }

  String _filterLabel(S localizations, OrderStatusFilter filter) {
    return switch (filter) {
      OrderStatusFilter.all => localizations.all,
      OrderStatusFilter.preparing => localizations.preparing,
      OrderStatusFilter.sent => localizations.sent,
      OrderStatusFilter.received => localizations.received,
      OrderStatusFilter.returned => localizations.returned,
      OrderStatusFilter.canceled => localizations.canceled,
    };
  }
}

class _DateFilterButton extends StatelessWidget {
  const _DateFilterButton({
    required this.label,
    required this.date,
    required this.locale,
    required this.onPressed,
  });

  final String label;
  final DateTime? date;
  final String locale;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final dateLabel = date == null
        ? label
        : '$label: ${DateFormat.yMMMd(locale).format(date!)}';
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.calendar_today_outlined, size: 17),
      label: Text(dateLabel),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.locale,
    required this.provider,
    required this.onAction,
  });

  final Order order;
  final String locale;
  final OrdersProvider provider;
  final Future<void> Function(
    Order order,
    Future<void> Function(int id) action,
    String title,
    String confirmation,
    String confirmLabel,
    String successMessage,
  )
  onAction;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final isArabic = locale.startsWith('ar');
    final dateFormat = DateFormat.yMMMd(locale).add_jm();
    final moneyFormat = NumberFormat('#,##0.##', locale);

    return Card(
      color: AppColors.orderCardBackground,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        localizations.orderNumber(order.id),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        dateFormat.format(order.createdAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      _OrderStatusBadge(status: order.status),
                    ],
                  ),
                ),
                if (order.paymentStatus != null) ...[
                  const SizedBox(width: 10),
                  _PaymentStatusBadge(paymentStatus: order.paymentStatus),
                ],
              ],
            ),
            const Divider(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final columnWidth = constraints.maxWidth < 720
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 32) / 3;
                return Wrap(
                  spacing: 16,
                  runSpacing: 18,
                  children: [
                    SizedBox(
                      width: columnWidth,
                      child: _OrderInfoSection(
                        title: localizations.borrower,
                        lines: [
                          (Icons.person_outline, order.userId.toString()),
                          // (Icons.phone_outlined, order.userPhone),
                          (Icons.location_on_outlined, order.deliveryAddress),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: columnWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizations.books,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 5),
                          for (final item in order.items)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text(
                                '${isArabic ? item.bookTitleAr ?? item.bookTitleEn ?? localizations.unknownBook : item.bookTitleEn ?? item.bookTitleAr ?? localizations.unknownBook} × ${item.quantity}',
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: columnWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailLine(
                            label: localizations.borrowDuration,
                            value: localizations.daysCount(order.borrowDays),
                          ),
                          const SizedBox(height: 8),
                          _DetailLine(
                            label: localizations.dueDate,
                            value: order.dueDate == null
                                ? localizations.notAvailable
                                : DateFormat.yMMMd(
                                    locale,
                                  ).format(order.dueDate!),
                          ),
                          const SizedBox(height: 8),
                          _DetailLine(
                            label: localizations.total,
                            value:
                                '${moneyFormat.format(order.totalPrice)} SYP',
                          ),
                          if (order.remainingAmount != null &&
                              order.remainingAmount! > 0) ...[
                            const SizedBox(height: 8),
                            _DetailLine(
                              label: localizations.remainingAmount,
                              value:
                                  '${moneyFormat.format(order.remainingAmount)} SYP',
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            if (order.status != OrderStatus.returned &&
                order.status != OrderStatus.canceled) ...[
              const Divider(height: 24),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _actionButtons(context, localizations),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _actionButtons(BuildContext context, S localizations) {
    final isUpdating = provider.updatingOrderIds.contains(order.id);
    switch (order.status) {
      case OrderStatus.preparing:
        return [
          OutlinedButton(
            onPressed: isUpdating
                ? null
                : () => onAction(
                    order,
                    provider.cancelOrder,
                    localizations.cancelOrderTitle,
                    localizations.cancelOrderConfirmation(order.id),
                    localizations.cancelOrderAction,
                    localizations.orderCanceled,
                  ),
            child: _actionChild(
              localizations.cancelOrderAction,
              provider.isUpdatingAction(order.id, OrderStatus.canceled),
            ),
          ),
          FilledButton(
            onPressed: isUpdating
                ? null
                : () => onAction(
                    order,
                    provider.sendOrder,
                    localizations.sendOrderTitle,
                    localizations.sendOrderConfirmation(order.id),
                    localizations.send,
                    localizations.orderSent,
                  ),
            child: _actionChild(
              localizations.send,
              provider.isUpdatingAction(order.id, OrderStatus.sent),
            ),
          ),
        ];
      case OrderStatus.sent:
        return [
          OutlinedButton(
            onPressed: isUpdating
                ? null
                : () => onAction(
                    order,
                    provider.receiveOrder,
                    localizations.markReceivedTitle,
                    localizations.markReceivedConfirmation(order.id),
                    localizations.markReceived,
                    localizations.orderMarkedReceived,
                  ),
            child: _actionChild(
              localizations.markReceived,
              provider.isUpdatingAction(order.id, OrderStatus.received),
            ),
          ),
        ];
      case OrderStatus.received:
        return [
          FilledButton(
            onPressed: isUpdating
                ? null
                : () => onAction(
                    order,
                    provider.returnOrder,
                    localizations.markReturnedTitle,
                    localizations.markReturnedConfirmation(order.id),
                    localizations.markReturned,
                    localizations.orderMarkedReturned,
                  ),
            child: _actionChild(
              localizations.markReturned,
              provider.isUpdatingAction(order.id, OrderStatus.returned),
            ),
          ),
        ];
      case OrderStatus.returned:
      case OrderStatus.canceled:
        return [];
    }
  }

  Widget _actionChild(String label, bool isLoading) {
    return isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          )
        : Text(label);
  }
}

class _OrderInfoSection extends StatelessWidget {
  const _OrderInfoSection({required this.title, required this.lines});

  final String title;
  final List<(IconData, String)> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 5),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(line.$1, size: 17, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(child: Text(line.$2)),
              ],
            ),
          ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _OrderStatusBadge extends StatelessWidget {
  const _OrderStatusBadge({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final (label, color) = switch (status) {
      OrderStatus.preparing => (
        localizations.preparing,
        const Color(0xFFEED6A9),
      ),
      OrderStatus.sent => (localizations.sent, const Color(0xFFD8B17A)),
      OrderStatus.received => (localizations.received, const Color(0xFFB88C68)),
      OrderStatus.returned => (localizations.returned, const Color(0xFFE0D2C0)),
      OrderStatus.canceled => (localizations.canceled, const Color(0xFFC98D7C)),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PaymentStatusBadge extends StatelessWidget {
  const _PaymentStatusBadge({required this.paymentStatus});

  final String? paymentStatus;

  @override
  Widget build(BuildContext context) {
    final normalized = paymentStatus?.trim().toLowerCase();
    final isPaid = normalized == 'paid';
    final localizations = S.of(context);

    final (label, color) = isPaid
        ? (localizations.paid, const Color(0xFFD4E4D1))
        : normalized == 'unpaid'
        ? (localizations.unpaid, const Color(0xFFF0C9C2))
        : (localizations.partially_paid, const Color(0xFFF2E2B6));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _OrdersPagination extends StatelessWidget {
  const _OrdersPagination({required this.provider});

  final OrdersProvider provider;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            localizations.pageIndicator(
              provider.currentPage,
              provider.lastPage,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: localizations.previousPage,
            onPressed: provider.isLoading || provider.currentPage <= 1
                ? null
                : () => provider.loadOrders(page: provider.currentPage - 1),
            icon: const Icon(Icons.arrow_back),
          ),
          IconButton(
            tooltip: localizations.nextPage,
            onPressed:
                provider.isLoading || provider.currentPage >= provider.lastPage
                ? null
                : () => provider.loadOrders(page: provider.currentPage + 1),
            icon: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.error.withValues(alpha: 0.08),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            TextButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}
