
import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  Future<String?> initialize() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      print('Notification permission denied');
      return null;
    }

    final completer = Completer<String?>();

    late final StreamSubscription<String> subscription;

    // Listen before registering.
    subscription = _messaging.onRegistered.listen(
      (token) {
        _fcmToken = token;

        if (!completer.isCompleted) {
          completer.complete(token);
        }
      },
      onError: (error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
      },
    );

    try {
      await _messaging.register();

      final token = await completer.future.timeout(
        const Duration(seconds: 20),
      );

      print('FCM Token: $token');

      return token;
    } finally {
      await subscription.cancel();
    }
  }
}
