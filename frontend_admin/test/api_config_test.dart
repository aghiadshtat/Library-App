import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_admin/config/api_config.dart';

void main() {
  test('normalizes localhost image URLs without adding the API path', () {
    final apiUri = Uri.parse(ApiConfig.baseUrl);
    final imageUri = Uri.parse(
      ApiConfig.normalizeImageUrl(
        'http://localhost:8000/storage/books/cover.png',
      ),
    );

    expect(imageUri.scheme, apiUri.scheme);
    expect(imageUri.host, apiUri.host);
    expect(imageUri.port, apiUri.port);
    expect(imageUri.path, '/storage/books/cover.png');
  });

  test('preserves image URLs that do not use localhost', () {
    const imageUrl = 'https://cdn.example.com/books/cover.png';

    expect(ApiConfig.normalizeImageUrl(imageUrl), imageUrl);
  });
}
