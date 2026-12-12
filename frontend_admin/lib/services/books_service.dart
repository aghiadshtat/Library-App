import 'package:dio/dio.dart';

import '../models/Book.dart';
import '../models/book_category.dart';
import '../models/new_book.dart';
import '../models/books_page.dart';
import 'api_client.dart';

class BooksService {
  const BooksService(this._apiClient);

  final ApiClient _apiClient;

  Future<BooksPage> getBooks({required int page}) {
    return _getBooks({'page': page});
  }

  Future<BooksPage> searchBooks({required String search}) {
    final searchTerm = search.trim();
    if (searchTerm.isEmpty) {
      return getBooks(page: 1);
    }

    return _getBooks({'search': searchTerm});
  }

  Future<List<BookCategory>> getCategories() async {
    final response = await _apiClient.get('/categories');
    final body = response.data;
    if (body is! Map || body['categories'] is! List) {
      throw const FormatException('Categories response is invalid.');
    }

    return (body['categories'] as List).map((category) {
      if (category is! Map) {
        throw const FormatException('Category entry is invalid.');
      }
      return BookCategory.fromJson(Map<String, dynamic>.from(category));
    }).toList();
  }

  Future<Book> createBook(NewBook book) async {
    final bookData = book.toJson();
    final imageBytes = book.imageBytes;
    final Object data;
    final Options? options;

    if (imageBytes == null) {
      data = bookData;
      options = null;
    } else {
      final categoryIds = bookData.remove('category_ids') as List<int>;
      final formData = FormData.fromMap(bookData);
      for (final categoryId in categoryIds) {
        formData.fields.add(MapEntry('category_ids[]', categoryId.toString()));
      }
      formData.files.add(
        MapEntry(
          'image',
          MultipartFile.fromBytes(
            imageBytes,
            filename: book.imageName ?? 'book-cover.jpg',
          ),
        ),
      );
      data = formData;
      options = Options(contentType: Headers.multipartFormDataContentType);
    }

    final response = await _apiClient.post(
      '/admin/books',
      data: data,
      options: options,
    );
    final body = response.data;
    if (body is! Map || body['book'] is! Map) {
      throw const FormatException('Created book response is invalid.');
    }

    return Book.fromJson(Map<String, dynamic>.from(body['book'] as Map));
  }

  Future<BooksPage> _getBooks(Map<String, dynamic> queryParameters) async {
    final response = await _apiClient.get(
      '/books',
      queryParameters: queryParameters,
    );
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Books response is invalid.');
    }

    return BooksPage.fromJson(Map<String, dynamic>.from(body));
  }
}
