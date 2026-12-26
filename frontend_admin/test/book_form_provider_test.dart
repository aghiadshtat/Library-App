import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_admin/generated/l10n.dart';
import 'package:frontend_admin/models/Book.dart';
import 'package:frontend_admin/models/app_exception.dart';
import 'package:frontend_admin/models/book_update.dart';
import 'package:frontend_admin/models/new_book.dart';
import 'package:frontend_admin/providers/book_form_provider.dart';
import 'package:frontend_admin/screens/book_form_screen.dart';
import 'package:frontend_admin/services/api_client.dart';
import 'package:frontend_admin/services/books_service.dart';
import 'package:frontend_admin/services/secure_storage_service.dart';
import 'package:provider/provider.dart';

void main() {
  test('loads categories and posts the expected JSON for a new book', () async {
    final adapter = _BookFormAdapter();
    final provider = _createProvider(adapter);

    await provider.loadCategories();
    expect(provider.categories.single.id, 3);
    expect(provider.categories.single.nameEn, 'History');
    expect(provider.categories.single.nameAr, 'تاريخ');

    final created = await provider.createBook(_newBook());

    expect(created, isTrue);
    expect(provider.submitError, isNull);
    expect(adapter.requestedMethods, ['GET', 'POST']);
    expect(adapter.requestedPaths, ['/api/categories', '/api/admin/books']);
    expect(adapter.postContentType, contains('application/json'));
    expect(adapter.postJson, {
      'title_en': 'A New Book',
      'title_ar': 'كتاب جديد',
      'author': 'An Author',
      'description_en': 'English description',
      'description_ar': 'وصف باللغة العربية',
      'total_copies': 5,
      'rent_price': 2.5,
      'category_ids': [3],
    });
  });

  test(
    'sends an optional cover as multipart and preserves field values',
    () async {
      final adapter = _BookFormAdapter();
      final provider = _createProvider(adapter);
      final book = _newBook().withImage(
        Uint8List.fromList([0x89, 0x50, 0x4e, 0x47]),
        'cover.png',
      );

      expect(
        await provider.createBook(book),
        isTrue,
        reason:
            '${provider.submitError?.message}; requests=${adapter.requestedMethods}; '
            'paths=${adapter.requestedPaths}; body=${adapter.postBody}',
      );
      expect(adapter.postContentType, contains('multipart/form-data'));
      expect(adapter.postContentType, contains('boundary='));
      expect(adapter.postBody, contains('name="title_en"'));
      expect(adapter.postBody, contains('name="category_ids[]"'));
      expect(adapter.postBody, contains('name="image"; filename="cover.png"'));
    },
  );

  test('keeps API validation errors on the provider', () async {
    final adapter = _BookFormAdapter()..returnValidationError = true;
    final provider = _createProvider(adapter);

    expect(await provider.createBook(_newBook()), isFalse);
    expect(provider.submitError?.type, AppExceptionType.validation);
    expect(provider.submitError?.fieldErrors['title_en'], [
      'The title en field is required.',
    ]);
  });

  test(
    'loads book details and sends copy additions as copies_change',
    () async {
      final adapter = _BookFormAdapter();
      final provider = _createProvider(adapter);
      await provider.loadCategories();
      await provider.loadBookDetails(25);

      expect(provider.bookDetails?.titleEn, 'A New Book');
      expect(provider.bookDetails?.categoryIds, [3]);
      expect(
        await provider.updateBook(
          25,
          const BookUpdate(
            titleEn: 'A New Book',
            titleAr: 'كتاب جديد',
            author: 'An Author',
            descriptionEn: 'English description',
            descriptionAr: 'وصف باللغة العربية',
            copiesChange: 0,
            rentPrice: 2.5,
            categoryIds: [3],
          ),
        ),
        isTrue,
      );

      expect(adapter.requestedMethods, ['GET', 'GET', 'PUT']);
      expect(adapter.requestedPaths, [
        '/api/categories',
        '/api/books/25',
        '/api/admin/books/25',
      ]);
      expect(adapter.putJson?['copies_change'], 0);
      expect(adapter.putJson?['category_ids'], [3]);
    },
  );

  testWidgets('prefills the edit form and defaults added copies to zero', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = _BookFormAdapter();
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
          home: Scaffold(
            body: BookFormScreen(
              book: const Book(
                id: 25,
                titleEn: '',
                titleAr: '',
                author: '',
                rentPrice: 0,
                availableCopies: 0,
                imageUrl: null,
              ),
              onBookSaved: _doNothing,
              onCancel: _doNothing,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Book'), findsOneWidget);
    expect(find.text('Choose cover image'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('copies-input')))
          .controller!
          .text,
      '0',
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextFormField && widget.controller?.text == 'A New Book',
      ),
      findsOneWidget,
    );
    expect(find.text('History'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('copies-input')), '2');
    await tester.ensureVisible(find.text('Update book'));
    await tester.tap(find.text('Update book'));
    await tester.pumpAndSettle();
    expect(adapter.putJson?['copies_change'], 2);
  });

  testWidgets(
    'searches and selects a bilingual category and edits the copy count',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final adapter = _BookFormAdapter()..includeExtraCategories = true;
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
            home: Scaffold(
              body: BookFormScreen(
                book: null,
                onBookSaved: _doNothing,
                onCancel: _doNothing,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Book title in English'), findsOneWidget);
      expect(
        tester.getRect(find.text('Book cover image')).left,
        lessThan(tester.getRect(find.text('Book title in English')).left),
      );
      final categoryField = find.byWidgetPredicate(
        (widget) => widget is InkWell && widget.child is InputDecorator,
      );
      expect(categoryField, findsOneWidget);
      await tester.ensureVisible(categoryField);
      await tester.tap(categoryField);
      await tester.pumpAndSettle();

      final searchField = find.byWidgetPredicate(
        (widget) => widget is TextField && widget.autofocus,
      );
      await tester.enterText(searchField, 'not a category');
      await tester.pumpAndSettle();
      expect(find.text('No matching categories.'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      await tester.enterText(searchField, 'hIsToRy');
      await tester.pumpAndSettle();
      expect(find.text('History — تاريخ'), findsOneWidget);

      await tester.enterText(searchField, 'تاريخ');
      await tester.pumpAndSettle();
      expect(find.text('History — تاريخ'), findsOneWidget);
      await tester.tap(find.text('History — تاريخ'));
      await tester.pumpAndSettle();
      expect(find.text('Selected: 1 / 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.enterText(searchField, 'programming');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Programming — برمجة'));
      await tester.pumpAndSettle();
      expect(find.text('Selected: 2 / 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.enterText(searchField, 'artificial');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Artificial Intelligence — ذكاء اصطناعي'));
      await tester.pumpAndSettle();
      expect(find.text('Selected: 3 / 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.enterText(searchField, 'machine learning');
      await tester.pumpAndSettle();
      final fourthCategory = find.ancestor(
        of: find.text('Machine Learning — تعلم الآلة'),
        matching: find.byType(CheckboxListTile),
      );
      expect(tester.widget<CheckboxListTile>(fourthCategory).onChanged, isNull);
      await tester.tap(find.text('Done (3)'));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Programming'), findsOneWidget);
      expect(find.text('Artificial Intelligence'), findsOneWidget);
      expect(find.text('3/3 selected'), findsOneWidget);

      await tester.ensureVisible(find.byTooltip('Increase number of copies'));
      await tester.tap(find.byTooltip('Increase number of copies'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const ValueKey('copies-input')))
            .controller!
            .text,
        '2',
      );
      await tester.enterText(find.byKey(const ValueKey('copies-input')), '15');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Decrease number of copies'));
      await tester.tap(find.byTooltip('Decrease number of copies'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const ValueKey('copies-input')))
            .controller!
            .text,
        '14',
      );

      Future<void> enterField(String label, String value) async {
        final field = find.ancestor(
          of: find.text(label),
          matching: find.byType(TextFormField),
        );
        expect(field, findsOneWidget);
        await tester.ensureVisible(field);
        await tester.enterText(field, value);
      }

      await enterField('Book title in English', 'Test book');
      await enterField('Book title in Arabic', 'كتاب تجريبي');
      await enterField('Author (English only)', 'Test author');
      await enterField('Book description in English', 'Description');
      await enterField('Book description in Arabic', 'وصف');
      final rentPriceLabel = find.byWidgetPredicate(
        (widget) => widget is Text && widget.data?.trim() == 'Rental fee',
      );
      final rentPriceField = find.ancestor(
        of: rentPriceLabel,
        matching: find.byType(TextFormField),
      );
      expect(rentPriceField, findsOneWidget);
      await tester.ensureVisible(rentPriceField);
      await tester.enterText(rentPriceField, '2.5');

      await tester.ensureVisible(find.text('Save book'));
      await tester.tap(find.text('Save book'));
      await tester.pumpAndSettle();

      expect(find.text('Choose at least one category.'), findsNothing);
      expect(adapter.requestedMethods, ['GET', 'POST']);
      expect(adapter.postJson?['category_ids'], [3, 4, 5]);
    },
  );
}

void _doNothing() {}

BookFormProvider _createProvider(_BookFormAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://library.test/api'));
  dio.httpClientAdapter = adapter;
  final apiClient = ApiClient(secureStorage: _MemorySecureStorage(), dio: dio);
  return BookFormProvider(BooksService(apiClient));
}

NewBook _newBook() => const NewBook(
  titleEn: 'A New Book',
  titleAr: 'كتاب جديد',
  author: 'An Author',
  descriptionEn: 'English description',
  descriptionAr: 'وصف باللغة العربية',
  totalCopies: 5,
  rentPrice: 2.5,
  categoryIds: [3],
);

class _BookFormAdapter implements HttpClientAdapter {
  final List<String> requestedMethods = [];
  final List<String> requestedPaths = [];
  String postContentType = '';
  String postBody = '';
  Map<String, dynamic>? postJson;
  Map<String, dynamic>? putJson;
  bool returnValidationError = false;
  bool includeExtraCategories = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedMethods.add(options.method);
    requestedPaths.add(options.uri.path);
    if (options.method == 'GET') {
      if (options.uri.path == '/api/books/25') {
        return _jsonResponse({
          'id': 25,
          'title_en': 'A New Book',
          'title_ar': 'كتاب جديد',
          'author': 'An Author',
          'description_en': 'English description',
          'description_ar': 'وصف باللغة العربية',
          'total_copies': 5,
          'rent_price': '2.50',
          'available_copies': 5,
          'image_url': null,
          'categories': [
            {'id': 3, 'name_en': 'History', 'name_ar': 'تاريخ'},
          ],
        });
      }
      final categories = [
        {'id': 3, 'name_en': 'History', 'name_ar': 'تاريخ', 'books': []},
        if (includeExtraCategories) ...[
          {'id': 4, 'name_en': 'Programming', 'name_ar': 'برمجة', 'books': []},
          {
            'id': 5,
            'name_en': 'Artificial Intelligence',
            'name_ar': 'ذكاء اصطناعي',
            'books': [],
          },
          {
            'id': 6,
            'name_en': 'Machine Learning',
            'name_ar': 'تعلم الآلة',
            'books': [],
          },
        ],
      ];
      return _jsonResponse({'data': categories});
    }

    final isUpdate = options.method == 'PUT';
    if (isUpdate) {
      postContentType = options.headers[Headers.contentTypeHeader].toString();
    } else {
      postContentType = options.headers[Headers.contentTypeHeader].toString();
    }
    if (requestStream != null) {
      final bytes = await requestStream.fold<BytesBuilder>(
        BytesBuilder(),
        (builder, chunk) => builder..add(chunk),
      );
      final bodyBytes = bytes.takeBytes();
      postBody = utf8.decode(bodyBytes, allowMalformed: true);
      if (postContentType.contains('application/json')) {
        final decoded = Map<String, dynamic>.from(jsonDecode(postBody) as Map);
        if (isUpdate) {
          putJson = decoded;
        } else {
          postJson = decoded;
        }
      }
    }

    if (returnValidationError) {
      return _jsonResponse({
        'message': 'The given data was invalid.',
        'errors': {
          'title_en': ['The title en field is required.'],
        },
      }, statusCode: 422);
    }

    return _jsonResponse({
      'message': 'Book created successfully.',
      'book': {
        'id': 25,
        'title_en': 'A New Book',
        'title_ar': 'كتاب جديد',
        'author': 'An Author',
        'rent_price': '2.50',
        'available_copies': 5,
        'image_url': null,
      },
    }, statusCode: isUpdate ? 200 : 201);
  }

  ResponseBody _jsonResponse(
    Map<String, dynamic> body, {
    int statusCode = 200,
  }) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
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
  Future<String?> readToken() async => null;

  @override
  Future<void> saveToken(String token) async {}
}

extension on NewBook {
  NewBook withImage(Uint8List bytes, String name) => NewBook(
    titleEn: titleEn,
    titleAr: titleAr,
    author: author,
    descriptionEn: descriptionEn,
    descriptionAr: descriptionAr,
    totalCopies: totalCopies,
    rentPrice: rentPrice,
    categoryIds: categoryIds,
    imageBytes: bytes,
    imageName: name,
  );
}
