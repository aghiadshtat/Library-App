import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/orders_provider.dart';
import 'services/api_service.dart';
import 'services/secure_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final secureStorage = SecureStorageService();
  final apiService = ApiService(secureStorage: secureStorage);
  final authProvider = AuthProvider(
    apiService: apiService,
    secureStorage: secureStorage,
  );

  final ordersProvider = OrdersProvider(apiService: apiService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: ordersProvider),
        Provider<ApiService>.value(value: apiService),
      ],
      child: const MyApp(),
    ),
  );
  authProvider.restoreSession();
}
