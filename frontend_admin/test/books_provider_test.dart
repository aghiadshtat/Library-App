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
import 'package:frontend_admin/providers/book_form_provider.dart';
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

  test(
    'uses the search query and accepts the unpaginated search response',
    () async {
      final adapter = _BooksAdapter();
      final provider = _createProvider(adapter);

      await provider.loadPage(1);
      await provider.searchBooks('  Sample  ');

      expect(adapter.requestedMethods.last, 'GET');
      expect(adapter.requestedPaths.last, '/api/books');
      expect(adapter.requestedParameters.last, {'search': 'Sample'});
      expect(provider.searchQuery, 'Sample');
      expect(provider.books.single.titleEn, 'Found: Sample');
      expect(provider.total, 1);
      expect(provider.lastPage, 1);
      expect(provider.isSearchActive, isTrue);

      final requestCount = adapter.requestedParameters.length;
      await provider.searchBooks('Sample');
      expect(adapter.requestedParameters, hasLength(requestCount));

      await provider.searchBooks('');
      expect(adapter.requestedParameters.last, {'page': 1});
      expect(provider.searchQuery, isEmpty);
      expect(provider.total, 2);
      expect(provider.lastPage, 2);
      expect(provider.hasPagination, isTrue);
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

  test('deletes a book through the API and refreshes its copy count', () async {
    final adapter = _BooksAdapter();
    final provider = _createProvider(adapter);
    await provider.loadPage(1);

    expect(await provider.deleteBook(1), isTrue);
    expect(adapter.requestedMethods, ['GET', 'DELETE', 'GET']);
    expect(adapter.requestedPaths, [
      '/api/books',
      '/api/admin/books/1',
      '/api/books',
    ]);
    expect(provider.books.single.availableCopies, 0);
    expect(provider.deleteError, isNull);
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
              onAddBook: _doNothing,
              onEditBook: _doNothingWithBook,
              onDeleteBook: _doNothingWithBook,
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
    final bookFormProvider = BookFormProvider(BooksService(apiClient));
    final localeProvider = LocaleProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authProvider),
          ChangeNotifierProvider.value(value: booksProvider),
          ChangeNotifierProvider.value(value: bookFormProvider),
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

    await tester.longPress(find.byType(AdminBookCard));
    await tester.pumpAndSettle();
    expect(find.text('Delete book?'), findsOneWidget);
    expect(
      find.text(
        'Delete "First book" by setting its copy counts to zero? '
        'Books with borrowed copies cannot be deleted.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Book copy counts were set to zero.'), findsOneWidget);
    expect(find.text('Out of Stock'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Sample');
    await tester.pump(const Duration(milliseconds: 801));
    await tester.pumpAndSettle();
    expect(find.text('Found: Sample'), findsOneWidget);
    expect(adapter.requestedParameters.last, {'search': 'Sample'});
    expect(find.byTooltip('Clear search'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('First book'), findsOneWidget);
    expect(adapter.requestedParameters.last, {'page': 1});
    expect(find.byTooltip('Clear search'), findsNothing);

    await tester.tap(find.byType(AdminBookCard));
    await tester.pumpAndSettle();
    expect(find.text('Edit Book'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('copies-input')))
          .controller!
          .text,
      '0',
    );

    await tester.tap(find.byIcon(Icons.notifications_none_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Notifications will be added later.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    bookFormProvider.dispose();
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
  final List<String> requestedMethods = [];
  final List<String> requestedPaths = [];
  final List<Map<String, dynamic>> requestedParameters = [];
  final Set<int> deletedBookIds = {};
  final Completer<void> requestStarted = Completer<void>();
  Completer<void>? requestGate;
  bool shouldFail = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedMethods.add(options.method);
    requestedPaths.add(options.uri.path);
    if (options.method == 'DELETE') {
      deletedBookIds.add(int.parse(options.uri.path.split('/').last));
      return ResponseBody.fromString(
        '',
        204,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }

    final parameters = Map<String, dynamic>.from(options.queryParameters);
    requestedParameters.add(parameters);
    final page = int.tryParse(parameters['page']?.toString() ?? '') ?? 1;
    final search = parameters['search']?.toString();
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

    if (options.uri.path == '/api/categories') {
      return ResponseBody.fromString(
        jsonEncode({
          'categories': [
            {'id': 3, 'name_en': 'History', 'name_ar': 'تاريخ'},
          ],
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }

    if (options.uri.path == '/api/books/1') {
      return ResponseBody.fromString(
        jsonEncode({
          'id': 1,
          'title_en': 'First book',
          'title_ar': 'الكتاب الأول',
          'author': 'Author 1',
          'description_en': 'First book description',
          'description_ar': 'وصف الكتاب الأول',
          'total_copies': 8,
          'rent_price': '12.50',
          'available_copies': deletedBookIds.contains(page) ? 0 : 8,
          'image_url': null,
          'categories': [
            {'id': 3, 'name_en': 'History', 'name_ar': 'تاريخ'},
          ],
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }

    final title = search == null
        ? page == 1
              ? 'First book'
              : 'Second book'
        : 'Found: $search';
    final response = <String, dynamic>{
      'data': [
        {
          'id': page,
          'title_en': title,
          'title_ar': 'الكتاب $page',
          'author': 'Author $page',
          'rent_price': '12.50',
          'available_copies': deletedBookIds.contains(page) ? 0 : 8,
          'image_url': null,
        },
      ],
    };
    if (search == null) {
      response['links'] = {
        'prev': page == 1 ? null : 'https://library.test/api/books?page=1',
      };
      response['meta'] = {'current_page': page, 'last_page': 2, 'total': 2};
    }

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
