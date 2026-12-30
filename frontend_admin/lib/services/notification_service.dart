import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService() : _messaging = FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;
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
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return null;
      }
      final token = await _messaging.getToken();
      print('FCM token: $token');
      return token;
    } catch (error, stackTrace) {
      debugPrint('FCM initialization error: $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }
}
