
import 'app_notification.dart';

class NotificationsPage {
  final List<AppNotification> notifications;
  final int currentPage;
  final int lastPage;
  final int total;

  const NotificationsPage({
    required this.notifications,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory NotificationsPage.fromJson(Map<String, dynamic> json) {
    final items = json['data'] as List<dynamic>;

    return NotificationsPage(
      notifications: items
          .map(
            (item) => AppNotification.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      total: json['total'] ?? 0,
    );
  }

  bool get hasMore => currentPage < lastPage;
}
