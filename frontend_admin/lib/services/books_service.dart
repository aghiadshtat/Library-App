import 'package:dio/dio.dart';

import '../models/Book.dart';
import '../models/book_details.dart';
import '../models/book_category.dart';
import '../models/book_update.dart';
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
    final request = _buildBookRequest(
      bookData,
      imageBytes: book.imageBytes,
      imageName: book.imageName,
    );

    final response = await _apiClient.post(
      '/admin/books',
      data: request.data,
      options: request.options,
    );
    final body = response.data;
    if (body is! Map || body['book'] is! Map) {
      throw const FormatException('Created book response is invalid.');
    }

    return Book.fromJson(Map<String, dynamic>.from(body['book'] as Map));
  }

  Future<BookDetails> getBookDetails(int id) async {
    final response = await _apiClient.get('/books/$id');
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Book details response is invalid.');
    }

    return BookDetails.fromJson(Map<String, dynamic>.from(body));
  }

  Future<Book> updateBook(int id, BookUpdate book) async {
    final request = _buildBookRequest(
      book.toJson(),
      imageBytes: book.imageBytes,
      imageName: book.imageName,
    );
    final response = await _apiClient.put(
      '/admin/books/$id',
      data: request.data,
      options: request.options,
    );
    final body = response.data;
    if (body is! Map || body['book'] is! Map) {
      throw const FormatException('Updated book response is invalid.');
    }

    return Book.fromJson(Map<String, dynamic>.from(body['book'] as Map));
  }

  Future<void> deleteBook(int id) async {
    await _apiClient.delete('/admin/books/$id');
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

  ({Object data, Options? options}) _buildBookRequest(
    Map<String, dynamic> bookData, {
    required List<int>? imageBytes,
    required String? imageName,
  }) {
    if (imageBytes == null) {
      return (data: bookData, options: null);
    }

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
          filename: imageName ?? 'book-cover.jpg',
        ),
      ),
    );
    return (
      data: formData,
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
  }
}
