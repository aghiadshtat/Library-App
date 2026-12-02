import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/secure_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final secureStorage = SecureStorageService();
  final authProvider = AuthProvider(
    authService: AuthService(ApiClient(secureStorage: secureStorage)),
    secureStorage: secureStorage,
  );

  runApp(
    ChangeNotifierProvider.value(value: authProvider, child: const MyApp()),
  );
  authProvider.restoreSession();
}
