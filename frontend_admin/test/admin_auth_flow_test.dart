import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_admin/generated/l10n.dart';
import 'package:frontend_admin/models/app_exception.dart';
import 'package:frontend_admin/models/auth_user.dart';
import 'package:frontend_admin/providers/auth_provider.dart';
import 'package:frontend_admin/providers/locale_provider.dart';
import 'package:frontend_admin/screens/admin_login_screen.dart';
import 'package:frontend_admin/services/api_client.dart';
import 'package:frontend_admin/services/auth_service.dart';
import 'package:frontend_admin/services/secure_storage_service.dart';
import 'package:frontend_admin/theme/app_theme.dart';
import 'package:provider/provider.dart';

void main() {
  test(
    'an expired protected session is cleared and returns to signed-out state',
    () async {
      final storage = _MemorySecureStorage()..token = 'expired-token';
      final dio = Dio(BaseOptions(baseUrl: 'https://admin.test/api'));
      dio.httpClientAdapter = _ExpiredSessionAdapter();
      final apiClient = ApiClient(secureStorage: storage, dio: dio);
      final provider = AuthProvider(
        authService: AuthService(apiClient),
        secureStorage: storage,
      );

      await provider.restoreSession();
      expect(provider.isAuthenticated, isTrue);

      await expectLater(apiClient.get('/books'), throwsA(isA<AppException>()));

      expect(provider.isAuthenticated, isFalse);
      expect(provider.status, AuthStatus.idle);
      expect(provider.error?.type, AppExceptionType.sessionExpired);
      expect(storage.token, isNull);
    },
  );

  testWidgets('admin login screen switches to Arabic', (tester) async {
    final storage = _MemorySecureStorage();
    final localeProvider = LocaleProvider();
    final authProvider = AuthProvider(
      authService: _UnusedAuthService(storage),
      secureStorage: storage,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: localeProvider),
          ChangeNotifierProvider.value(value: authProvider),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.watch<LocaleProvider>().locale,
            theme: AppTheme.light,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: const AdminLoginScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Administrator sign in'), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('تسجيل دخول المسؤول'), findsOneWidget);
  });
}

class _ExpiredSessionAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.endsWith('/me')) {
      return ResponseBody.fromString(
        jsonEncode({
          'user': {
            'id': 1,
            'name': 'Admin',
            'username': 'admin',
            'phone': '123',
            'role': 'admin',
          },
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }

    return ResponseBody.fromString(
      jsonEncode({'message': 'Unauthenticated.'}),
      401,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MemorySecureStorage implements SecureStorageService {
  String? token;

  @override
  Future<void> clearToken() async {
    token = null;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }
}

class _UnusedAuthService extends AuthService {
  _UnusedAuthService(SecureStorageService storage)
    : super(ApiClient(secureStorage: storage));

  @override
  Future<AuthSession> login({
    required String login,
    required String password,
  }) async {
    return const AuthSession(
      user: AuthUser(
        id: 1,
        name: 'Admin',
        username: 'admin',
        phone: '123',
        role: 'admin',
      ),
      token: 'admin-token',
    );
  }
}
