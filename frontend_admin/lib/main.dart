import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'generated/l10n.dart';
import 'providers/auth_provider.dart';
import 'providers/book_form_provider.dart';
import 'providers/books_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/users_provider.dart';
import 'routing/auth_gate.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/books_service.dart';
import 'services/orders_service.dart';
import 'services/notification_service.dart';
import 'services/notifications_api_service.dart';
import 'services/secure_storage_service.dart';
import 'services/users_service.dart';
import 'theme/app_theme.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final secureStorage = SecureStorageService();
    final apiClient = ApiClient(secureStorage: secureStorage);
    final authService = AuthService(apiClient);
    final notificationService = NotificationService();
    final notificationsApiService = NotificationsApiService(apiClient);
    final booksService = BooksService(apiClient);
    final ordersService = OrdersService(apiClient);
    final usersService = UsersService(apiClient);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(
          create: (_) {
            final authProvider = AuthProvider(
              authService: authService,
              secureStorage: secureStorage,
              notificationService: notificationService,
            );
            unawaited(authProvider.restoreSession());
            return authProvider;
          },
        ),
        ChangeNotifierProvider(create: (_) => BooksProvider(booksService)),
        ChangeNotifierProvider(create: (_) => BookFormProvider(booksService)),
        ChangeNotifierProvider(create: (_) => OrdersProvider(ordersService)),
        ChangeNotifierProvider(create: (_) => UsersProvider(usersService)),
        ChangeNotifierProvider(
          create: (context) => NotificationsProvider(
            notificationsApiService,
            notificationService,
            context.read<AuthProvider>(),
          ),
        ),
      ],
      child: const _AdminApplication(),
    );
  }
}

class _AdminApplication extends StatelessWidget {
  const _AdminApplication();

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      onGenerateTitle: (context) => S.of(context).adminAppTitle,
      theme: AppTheme.light,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: const AuthGate(),
    );
  }
}
