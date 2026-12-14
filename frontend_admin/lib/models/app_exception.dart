enum AppExceptionType {
  validation,
  unauthorized,
  sessionExpired,
  forbidden,
  conflict,
  server,
  timeout,
  network,
  unknown,
}

class AppException implements Exception {
  const AppException({
    required this.type,
    required this.message,
    this.fieldErrors = const {},
  });

  final AppExceptionType type;
  final String message;
  final Map<String, List<String>> fieldErrors;

  bool get isRetryable =>
      type == AppExceptionType.network ||
      type == AppExceptionType.timeout ||
      type == AppExceptionType.server;
}
