import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'library_notifications',
    'Library Notifications',
    description: 'Notifications about borrowing orders and book returns.',
    importance: Importance.high,
  );

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings: settings);

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(_channel);
  }

  Future<void> showNotification({
    required String title,
    required String body,
    required int id,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'library_notifications',
      'Library Notifications',
      channelDescription: 'Reminders about returning borrowed books.',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_notification',
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notifications.show(id:id, title:title, body:body, notificationDetails: notificationDetails);
  }

//   Future<void> testNotification() async {
//     await showNotification(
//       id: 1,
//       title: 'Return Reminder',
//       body: 'Your borrowed books are due tomorrow!',
//     );
//   }
}
