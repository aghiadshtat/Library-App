import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_admin/generated/l10n.dart';
import 'package:frontend_admin/models/auth_user.dart';
import 'package:frontend_admin/providers/users_provider.dart';
import 'package:frontend_admin/screens/users_screen.dart';
import 'package:frontend_admin/services/api_client.dart';
import 'package:frontend_admin/services/secure_storage_service.dart';
import 'package:frontend_admin/services/users_service.dart';
import 'package:provider/provider.dart';

void main() {
  test(
    'uses the Laravel users pagination and updates a funded wallet',
    () async {
      final adapter = _UsersAdapter();
      final provider = _createProvider(adapter);

      await provider.loadPage(1);
      expect(provider.users.single, isA<AuthUser>());
      expect(provider.users.single.name, 'User 1');
      expect(provider.currentPage, 1);
      expect(provider.lastPage, 2);
      expect(provider.perPage, 10);
      expect(provider.total, 12);
      expect(provider.nextPageUrl, isNotNull);

      await provider.loadPage(2);
      expect(provider.currentPage, 2);
      expect(adapter.requestedPages, [1, 2]);

      await provider.searchUsers('  Sam  ');
      expect(provider.searchQuery, 'Sam');
      expect(provider.currentPage, 1);
      expect(provider.users.single.name, 'Matched user');
      expect(adapter.requestedParameters.last, {'page': 1, 'search': 'Sam'});

      expect(await provider.addFunds(userId: 7, amount: 25.5), isTrue);
      expect(provider.users.single.balance, 150.5);
      expect(adapter.requestedMethods.last, 'PATCH');
      expect(adapter.requestedPaths.last, '/api/admin/users/7/wallet');
      expect(adapter.fundedAmount, 25.5);
      provider.dispose();
    },
  );

  testWidgets('renders in RTL on narrow screens without overflow', (
    tester,
  ) async {
    final adapter = _UsersAdapter();
    final provider = _createProvider(adapter);
    await tester.runAsync(() => provider.loadPage(1));
    expect(provider.status, UsersStatus.loaded);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const Scaffold(body: UsersScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('User 1'), findsOneWidget);
    expect(find.text('إدارة المستخدمين والمحافظ'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(UsersScreen))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const Scaffold(body: UsersScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Users & Wallets'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(UsersScreen))),
      TextDirection.ltr,
    );
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const Scaffold(body: UsersScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Actions'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });
}

UsersProvider _createProvider(_UsersAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://library.test/api'));
  dio.httpClientAdapter = adapter;
  final apiClient = ApiClient(secureStorage: _MemorySecureStorage(), dio: dio);
  return UsersProvider(UsersService(apiClient));
}

class _UsersAdapter implements HttpClientAdapter {
  final List<int> requestedPages = [];
  final List<String> requestedMethods = [];
  final List<String> requestedPaths = [];
  final List<Map<String, dynamic>> requestedParameters = [];
  double? fundedAmount;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedMethods.add(options.method);
    requestedPaths.add(options.uri.path);
    if (options.method == 'PATCH') {
      fundedAmount = (options.data as Map<String, dynamic>)['amount'] as double;
      return ResponseBody.fromString(
        jsonEncode({
          'message': 'Wallet funded successfully.',
          'wallet': {'balance': '150.50'},
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }

    final parameters = Map<String, dynamic>.from(options.queryParameters);
    requestedParameters.add(parameters);
    final page = int.parse(parameters['page'].toString());
    requestedPages.add(page);
    final search = parameters['search']?.toString();
    final name = search == null
        ? page == 1
              ? 'User 1'
              : 'User 2'
        : 'Matched user';
    final body = <String, dynamic>{
      'data': [
        {
          'id': 7,
          'name': name,
          'username': 'user_7',
          'phone': '0991234567',
          'address': null,
          'balance': '125.00',
        },
      ],
      'links': {
        'prev': page == 1
            ? null
            : 'https://library.test/api/admin/users?page=1',
        'next': page == 2
            ? null
            : 'https://library.test/api/admin/users?page=2',
      },
      'meta': {
        'current_page': page,
        'last_page': search == null ? 2 : 1,
        'per_page': 10,
        'total': search == null ? 12 : 1,
      },
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MemorySecureStorage implements SecureStorageService {
  @override
  Future<void> clearToken() async {}

  @override
  Future<String?> readToken() async => 'admin-token';

  @override
  Future<void> saveToken(String token) async {}
}
