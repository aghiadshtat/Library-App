class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static String normalizeImageUrl(String url) {
    final imageUri = Uri.tryParse(url);
    if (imageUri == null || imageUri.host != 'localhost') {
      return url;
    }

    final apiUri = Uri.parse(baseUrl);
    return imageUri
        .replace(scheme: apiUri.scheme, host: apiUri.host, port: apiUri.port)
        .toString();
  }

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 15);
  static const sendTimeout = Duration(seconds: 15);
}
