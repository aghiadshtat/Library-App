import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../models/app_exception.dart';
import 'secure_storage_service.dart';

class ApiClient {
  ApiClient({required this.secureStorage, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConfig.baseUrl,
              connectTimeout: ApiConfig.connectTimeout,
              receiveTimeout: ApiConfig.receiveTimeout,
              sendTimeout: ApiConfig.sendTimeout,
              headers: const {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] != true &&
              options.headers['Authorization'] == null) {
            final token = await secureStorage.readToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final SecureStorageService secureStorage;
  Future<void> Function()? _sessionExpiredHandler;

  void setSessionExpiredHandler(Future<void> Function()? handler) {
    _sessionExpiredHandler = handler;
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) => _send(() => _dio.get(path, queryParameters: queryParameters));

  Future<Response<dynamic>> post(
    String path, {
    Object? data,
    Options? options,
  }) => _send(() => _dio.post(path, data: data, options: options));

  Future<Response<dynamic>> put(
    String path, {
    Object? data,
    Options? options,
  }) => _send(() => _dio.put(path, data: data, options: options));

  Future<Response<dynamic>> patch(
    String path, {
    Object? data,
    Options? options,
  }) => _send(() => _dio.patch(path, data: data, options: options));

  Future<Response<dynamic>> delete(
    String path, {
    Object? data,
    Options? options,
  }) => _send(() => _dio.delete(path, data: data, options: options));

  Future<Response<dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 &&
          error.requestOptions.headers['Authorization'] != null) {
        await _sessionExpiredHandler?.call();
      }
      throw _mapDioException(error);
    }
  }

  AppException _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;
    final body = responseData is Map
        ? Map<String, dynamic>.from(responseData)
        : null;
    final fieldErrors = _readFieldErrors(body?['errors']);
    final serverMessage = body?['message']?.toString();

    if (statusCode == 401) {
      return AppException(
        type: AppExceptionType.unauthorized,
        message: serverMessage ?? 'Unauthorized',
      );
    }
    if (statusCode == 403) {
      return AppException(
        type: AppExceptionType.forbidden,
        message: serverMessage ?? 'Forbidden',
      );
    }
    if (statusCode == 422) {
      return AppException(
        type: AppExceptionType.validation,
        message: serverMessage ?? 'Validation failed',
        fieldErrors: fieldErrors,
      );
    }
    if (statusCode == 409) {
      return AppException(
        type: AppExceptionType.conflict,
        message:
            serverMessage ??
            'The requested change conflicts with current data.',
      );
    }
    if (statusCode != null && statusCode >= 500) {
      return AppException(
        type: AppExceptionType.server,
        message: serverMessage ?? 'Server error',
      );
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return AppException(
        type: AppExceptionType.timeout,
        message: 'Request timed out',
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.unknown) {
      return AppException(
        type: AppExceptionType.network,
        message: 'Could not connect to the server',
      );
    }

    return AppException(
      type: AppExceptionType.unknown,
      message: serverMessage ?? error.message ?? 'Unexpected error',
    );
  }

  Map<String, List<String>> _readFieldErrors(Object? value) {
    if (value is! Map) {
      return const {};
    }

    return value.map((key, messages) {
      final parsedMessages = messages is List
          ? messages.map((message) => message.toString()).toList()
          : [messages.toString()];
      return MapEntry(key.toString(), parsedMessages);
    });
  }
}
