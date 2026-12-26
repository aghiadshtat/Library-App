import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'local_notification_service.dart';

class NotificationService {
  //  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;
  String? get platform {
    if (kIsWeb) return 'web';

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => null,
    };
  }

  Future<String?> initialize() async {
    // if(kIsWasm) return null;

    try {
      debugPrint('FCM: Requesting permission...');

      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint('FCM Permission: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('FCM: Permission denied');
        return null;
      }

      debugPrint('FCM: Getting registration token...');

      _fcmToken = await _messaging.getToken();

      if (_fcmToken == null) {
        debugPrint('FCM: Token is null');
        return null;
      }

      debugPrint('FCM TOKEN: $_fcmToken');

      return _fcmToken;
    } catch (error, stackTrace) {
      debugPrint('FCM initialization error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  void listenToForegroundMessages(LocalNotificationService localNotifications) {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint('FCM: Foreground message received');

      // if (message.data['type'] != 'return_reminder') {
      //   debugPrint('FCM: Ignored notification type');
      //   return;
      // }

      final notification = message.notification;

      if (notification == null) {
        debugPrint('FCM: Notification content is missing');
        return;
      }

      final orderId = message.data['order_id'];

      debugPrint('FCM: Showing return reminder for order $orderId');

      await localNotifications.showNotification(
        id: int.tryParse(orderId?.toString() ?? '') ?? 100,
        title: notification.title ?? 'Return Reminder',
        body: notification.body ?? 'Your borrowed books are due tomorrow.',
      );
    });
  }
}
