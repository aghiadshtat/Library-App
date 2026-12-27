import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart'; 

import 'firebase_options.dart';
import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/orders_provider.dart';
import 'services/api_service.dart';
import 'services/notification_service.dart';
import 'services/local_notification_service.dart';
import 'services/secure_storage_service.dart';
import 'providers/notifications_provider.dart';
// import 'package:flutter/foundation.dart' show kIsWeb;
import 'providers/cart_provider.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();


// داخل دالة main() استبدل سطر Firebase.initializeApp بالتالي:
// if (!kIsWeb) {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
// }

  final secureStorage = SecureStorageService();
  final apiService = ApiService(secureStorage: secureStorage);
  final ordersProvider = OrdersProvider(apiService: apiService);

  final notificationService = NotificationService();
  final localNotificationService = LocalNotificationService();

  CartProvider cartProvider = CartProvider();
    // تفعيل الإشعارات فقط على الموبايل وليس الويب
  // if (!kIsWeb) {
    await localNotificationService.initialize();
    notificationService.listenToForegroundMessages(localNotificationService);

  final authProvider = AuthProvider(
    apiService: apiService,
    secureStorage: secureStorage,
    notificationService: notificationService,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),

        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: ordersProvider),
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider(
          create: (context) =>
              NotificationsProvider(apiService: context.read<ApiService>()),
        ),

        Provider<NotificationService>.value(value: notificationService),
        Provider<LocalNotificationService>.value(
          value: localNotificationService,
        ),
      ],
      child: const MyApp(),
    ),
  );

  authProvider.restoreSession();
}
