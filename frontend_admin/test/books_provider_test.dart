import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_admin/generated/l10n.dart';
import 'package:frontend_admin/models/app_exception.dart';
import 'package:frontend_admin/models/Book.dart';
import 'package:frontend_admin/providers/books_provider.dart';
import 'package:frontend_admin/providers/auth_provider.dart';
import 'package:frontend_admin/providers/locale_provider.dart';
import 'package:frontend_admin/screens/books_screen.dart';
import 'package:frontend_admin/screens/dashboard_shell.dart';
import 'package:frontend_admin/services/api_client.dart';
import 'package:frontend_admin/services/auth_service.dart';
import 'package:frontend_admin/services/books_service.dart';
import 'package:frontend_admin/services/secure_storage_service.dart';
import 'package:frontend_admin/widgets/admin_book_card.dart';
import 'package:provider/provider.dart';

void main() {
  test(
    'loads Laravel pages and does not request the current page twice',
    () async {
      final adapter = _BooksAdapter();
      final provider = _createProvider(adapter);

      await provider.loadPage(1);

      expect(provider.status, BooksStatus.loaded);
      expect(provider.books.single.titleEn, 'First book');
      expect(provider.currentPage, 1);
      expect(provider.lastPage, 2);
      expect(provider.total, 2);

      await provider.loadPage(1);
      expect(adapter.requestedPages, [1]);

      await provider.loadPage(2);
      expect(provider.books.single.titleEn, 'Second book');
      expect(provider.currentPage, 2);
      expect(adapter.requestedPages, [1, 2]);
    },
  );

  test(
    'keeps the previous page when loading fails and retries failed page',
    () async {
      final adapter = _BooksAdapter();
      final provider = _createProvider(adapter);

      await provider.loadPage(1);
      adapter.shouldFail = true;
      await provider.loadPage(2);

      expect(provider.status, BooksStatus.error);
      expect(provider.currentPage, 1);
      expect(provider.books.single.titleEn, 'First book');
      expect(provider.error?.type, AppExceptionType.server);

      adapter.shouldFail = false;
      await provider.retry();

      expect(provider.status, BooksStatus.loaded);
      expect(provider.currentPage, 2);
      expect(provider.books.single.titleEn, 'Second book');
    },
  );

  test('ignores another request while a page is still loading', () async {
    final adapter = _BooksAdapter();
    final requestGate = Completer<void>();
    adapter.requestGate = requestGate;
    final provider = _createProvider(adapter);

    final firstRequest = provider.loadPage(1);
    await adapter.requestStarted.future;
    await provider.loadPage(1);

    expect(adapter.requestedPages, [1]);

    requestGate.complete();
    await firstRequest;
    provider.dispose();
  });

  testWidgets('shows catalog cards and moves to the next page', (tester) async {
    final adapter = _BooksAdapter();
    final provider = _createProvider(adapter);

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
          home: const Scaffold(
            body: BooksCatalogScreen(
              searchQuery: '',
              onAddBook: _doNothing,
              onEditBook: _doNothingWithBook,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('First book'), findsOneWidget);
    expect(find.text('Available copies: 8'), findsOneWidget);
    expect(find.byType(AdminBookCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AdminBookCard),
        matching: find.byIcon(Icons.add),
      ),
      findsNothing,
    );
    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();

    expect(find.text('Second book'), findsOneWidget);
    expect(adapter.requestedPages, [1, 2]);

    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });

  testWidgets('dashboard keeps its navigation and opens the book form', (
    tester,
  ) async {
    final adapter = _BooksAdapter();
    final storage = _MemorySecureStorage();
    final apiClient = ApiClient(
      secureStorage: storage,
      dio: _createDio(adapter),
    );
    final authProvider = AuthProvider(
      authService: AuthService(apiClient),
      secureStorage: storage,
    );
    final booksProvider = BooksProvider(BooksService(apiClient));
    final localeProvider = LocaleProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider.value(value: booksProvider),
          ChangeNotifierProvider.value(value: localeProvider),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          home: const DashboardShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catalog Management'), findsOneWidget);
    expect(find.text('First book'), findsOneWidget);

    await tester.tap(find.byType(AdminBookCard));
    await tester.pumpAndSettle();
    expect(find.text('Add / Edit Book'), findsOneWidget);
    expect(find.text('First book'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_none_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Notifications will be added later.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    booksProvider.dispose();
    authProvider.dispose();
    localeProvider.dispose();
  });
}

BooksProvider _createProvider(_BooksAdapter adapter) {
  final apiClient = ApiClient(
    secureStorage: _MemorySecureStorage(),
    dio: _createDio(adapter),
  );
  return BooksProvider(BooksService(apiClient));
}

Dio _createDio(_BooksAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://library.test/api'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void _doNothing() {}

void _doNothingWithBook(Book book) {}

class _BooksAdapter implements HttpClientAdapter {
  final List<int> requestedPages = [];
  final Completer<void> requestStarted = Completer<void>();
  Completer<void>? requestGate;
  bool shouldFail = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final page = int.parse(options.queryParameters['page'].toString());
    requestedPages.add(page);
    if (!requestStarted.isCompleted) {
      requestStarted.complete();
    }
    final gate = requestGate;
    if (gate != null) {
      await gate.future;
    }

    if (shouldFail) {
      return ResponseBody.fromString(
        jsonEncode({'message': 'Server error'}),
        500,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }

    final title = page == 1 ? 'First book' : 'Second book';
    final response = {
      'data': [
        {
          'id': page,
          'title_en': title,
          'title_ar': 'الكتاب $page',
          'author': 'Author $page',
          'rent_price': '12.50',
          'available_copies': 8,
          'image_url': null,
        },
      ],
      'links': {
        'prev': page == 1 ? null : 'https://library.test/api/books?page=1',
      },
      'meta': {'current_page': page, 'last_page': 2, 'total': 2},
    };

    return ResponseBody.fromString(
      jsonEncode(response),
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
