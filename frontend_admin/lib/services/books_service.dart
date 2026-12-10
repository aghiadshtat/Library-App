import '../models/books_page.dart';
import 'api_client.dart';

class BooksService {
  const BooksService(this._apiClient);

  final ApiClient _apiClient;

  Future<BooksPage> getBooks({required int page}) async {
    final response = await _apiClient.get(
      '/books',
      queryParameters: {'page': page},
    );
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Books response is invalid.');
    }

    return BooksPage.fromJson(Map<String, dynamic>.from(body));
  }
}
