import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../models/app_notification.dart';
import '../providers/notifications_provider.dart';
import '../theme/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({required this.onOpenBorrowRequests, super.key});

  final VoidCallback onOpenBorrowRequests;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NotificationsProvider>().loadNotifications();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final locale = Localizations.localeOf(context).toString();

    return Consumer<NotificationsProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: EdgeInsets.zero,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      localizations.notifications,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  if (provider.unreadCount > 0)
                    TextButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : () => _markAllAsRead(provider),
                      icon: const Icon(Icons.done_all),
                      label: Text(localizations.markAllNotificationsRead),
                    ),
                ],
              ),
              if (provider.error != null && provider.notifications.isNotEmpty)
                _ErrorBanner(
                  message: _errorMessage(localizations, provider.error!),
                  retryLabel: localizations.retry,
                  onRetry: provider.retry,
                ),
              if (provider.actionError != null)
                _ErrorBanner(
                  message: _errorMessage(localizations, provider.actionError!),
                  retryLabel: localizations.dismiss,
                  onRetry: provider.clearActionError,
                ),
              if (provider.isLoading && provider.notifications.isNotEmpty)
                const LinearProgressIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.background,
                ),
              if (provider.isLoading && provider.notifications.isEmpty)
                const SizedBox(
                  height: 240,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (provider.error != null && provider.notifications.isEmpty)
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
              else if (!provider.isLoading && provider.notifications.isEmpty)
                SizedBox(
                  height: 240,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.notifications_none_outlined,
                          color: AppColors.textSecondary,
                          size: 44,
                        ),
                        const SizedBox(height: 12),
                        Text(localizations.noNotifications),
                      ],
                    ),
                  ),
                )
              else
                ...provider.notifications.map(
                  (notification) => _NotificationCard(
                    notification: notification,
                    locale: locale,
                    isUpdating: provider.updatingIds.contains(notification.id),
                    onTap: () => _openNotification(provider, notification),
                    onMarkRead: () => provider.markAsRead(notification),
                  ),
                ),
              if (provider.lastPage > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: localizations.previousPage,
                        onPressed:
                            provider.isLoading || provider.currentPage <= 1
                            ? null
                            : () => provider.loadNotifications(
                                page: provider.currentPage - 1,
                              ),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Text(
                        localizations.pageIndicator(
                          provider.currentPage,
                          provider.lastPage,
                        ),
                      ),
                      IconButton(
                        tooltip: localizations.nextPage,
                        onPressed:
                            provider.isLoading ||
                                provider.currentPage >= provider.lastPage
                            ? null
                            : () => provider.loadNotifications(
                                page: provider.currentPage + 1,
                              ),
                        icon: const Icon(Icons.arrow_forward),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _markAllAsRead(NotificationsProvider provider) async {
    final success = await provider.markAllAsRead();
    if (!success || !mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.of(context).notificationsMarkedRead)),
    );
  }

  Future<void> _openNotification(
    NotificationsProvider provider,
    AppNotification notification,
  ) async {
    if (!notification.isRead) {
      await provider.markAsRead(notification);
    }
    if (!mounted) {
      return;
    }

    if (notification.data['type'] == 'order_created') {
      widget.onOpenBorrowRequests();
    }
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.locale,
    required this.isUpdating,
    required this.onTap,
    required this.onMarkRead,
  });

  final AppNotification notification;
  final String locale;
  final bool isUpdating;
  final VoidCallback onTap;
  final VoidCallback onMarkRead;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final type = notification.data['type']?.toString();
    final typeLabel = type == 'order_created'
        ? localizations.newBorrowRequest
        : type ?? localizations.generalNotification;
    final timestamp = DateFormat.yMMMd(
      locale,
    ).add_jm().format(notification.createdAt.toLocal());

    return Card(
      margin: const EdgeInsets.only(top: 10),
      color: notification.isRead
          ? AppColors.surface
          : AppColors.primaryTransparent.withValues(alpha: 0.12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        leading: Icon(
          notification.isRead
              ? Icons.notifications_none_outlined
              : Icons.notifications_active_outlined,
          color: notification.isRead
              ? AppColors.textSecondary
              : AppColors.primary,
        ),
        title: Text(
          notification.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notification.body),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    typeLabel,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    timestamp,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  Text(
                    notification.isRead
                        ? localizations.readNotification
                        : localizations.unreadNotification,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
        trailing: notification.isRead
            ? null
            : IconButton(
                tooltip: localizations.markNotificationRead,
                onPressed: isUpdating ? null : onMarkRead,
                icon: isUpdating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.done),
              ),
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
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}

String _errorMessage(S localizations, AppException error) {
  return switch (error.type) {
    AppExceptionType.unauthorized ||
    AppExceptionType.sessionExpired => localizations.sessionExpired,
    AppExceptionType.forbidden => localizations.adminAccessDenied,
    AppExceptionType.network => localizations.networkError,
    AppExceptionType.timeout => localizations.timeoutError,
    AppExceptionType.server => localizations.serverError,
    AppExceptionType.validation ||
    AppExceptionType.conflict ||
    AppExceptionType.unknown => localizations.notificationsLoadFailed,
  };
}
