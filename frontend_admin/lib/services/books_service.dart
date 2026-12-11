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
