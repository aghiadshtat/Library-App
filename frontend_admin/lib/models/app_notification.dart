class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.readAt,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isRead => readAt != null;

  AppNotification copyWith({DateTime? readAt}) => AppNotification(
    id: id,
    title: title,
    body: body,
    data: data,
    readAt: readAt ?? this.readAt,
    createdAt: createdAt,
  );

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final id = _readNotificationInteger(json['id'], 'id');
    final rawData = json['data'];
    final rawReadAt = json['read_at'];
    final rawCreatedAt = json['created_at'];
    if (rawData != null && rawData is! Map) {
      throw const FormatException('Notification data is invalid.');
    }
    if (rawReadAt != null && rawReadAt is! String) {
      throw const FormatException('Notification read timestamp is invalid.');
    }
    if (rawCreatedAt is! String) {
      throw const FormatException(
        'Notification creation timestamp is invalid.',
      );
    }

    return AppNotification(
      id: id,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      data: rawData == null
          ? const {}
          : Map<String, dynamic>.from(rawData as Map),
      readAt: rawReadAt == null ? null : DateTime.parse(rawReadAt),
      createdAt: DateTime.parse(rawCreatedAt),
    );
  }
}

int _readNotificationInteger(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Notification $fieldName is invalid.');
  }
  return parsed;
}

class PaginatedNotifications {
  const PaginatedNotifications({
    required this.notifications,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<AppNotification> notifications;
  final int currentPage;
  final int lastPage;
  final int total;

  factory PaginatedNotifications.fromJson(Map<String, dynamic> json) {
    final rawNotifications = json['data'];
    if (rawNotifications is! List) {
      throw const FormatException('Notifications page data is invalid.');
    }

    return PaginatedNotifications(
      notifications: rawNotifications.map((item) {
        if (item is! Map) {
          throw const FormatException('Notification entry is invalid.');
        }
        return AppNotification.fromJson(Map<String, dynamic>.from(item));
      }).toList(),
      currentPage: _readNotificationInteger(
        json['current_page'],
        'current_page',
      ),
      lastPage: _readNotificationInteger(json['last_page'], 'last_page'),
      total: _readNotificationInteger(json['total'], 'total'),
    );
  }
}
