import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/orders_provider.dart';
import 'services/api_service.dart';
import 'services/notification_service.dart';
import 'services/secure_storage_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final secureStorage = SecureStorageService();
  final apiService = ApiService(secureStorage: secureStorage);
  final ordersProvider = OrdersProvider(apiService: apiService);
  final notificationService = NotificationService();

  final authProvider = AuthProvider(
    apiService: apiService,
    secureStorage: secureStorage,
    notificationService: notificationService,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: ordersProvider),
        Provider<ApiService>.value(value: apiService),
        Provider<NotificationService>.value(
          value: notificationService,
        ),
      ],
      child: const MyApp(),
    ),
  );

  authProvider.restoreSession();
}
