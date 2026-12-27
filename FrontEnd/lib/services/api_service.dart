import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../models/auth_user.dart';
import '../models/borrowing_order.dart';
import 'secure_storage_service.dart';
import '../models/book.dart';
import '../models/notifications_page.dart';

class ApiService {
  Future<void> Function()? onUnauthorized;
  ApiService({required SecureStorageService secureStorage})
    : _secureStorage = secureStorage,
      _dio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout: ApiConfig.connectTimeout,
          receiveTimeout: ApiConfig.receiveTimeout,
          sendTimeout: ApiConfig.sendTimeout,
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Accept-Language': 'en',
          },
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] == true) {
            handler.next(options);
            return;
          }

          final token = await _secureStorage.readToken();

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final skipAuth = error.requestOptions.extra['skipAuth'] == true;

          if (statusCode == 401 && !skipAuth) {
            await onUnauthorized?.call();
          }

          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final SecureStorageService _secureStorage;
  String getErrorMessage(Object error) {
    const serverError = 'A server error occurred. Please try again later.';
    const unexpectedError =
        'An internal error occurred. Please try again later.';

    if (error is! DioException) {
      return unexpectedError;
    }

    final statusCode = error.response?.statusCode;
    if (statusCode != null && statusCode >= 500) {
      return serverError;
    }

    if (statusCode != null && statusCode >= 400) {
      final response = error.response?.data;
      if (response is Map) {
        final errors = response['errors'];
        if (errors is Map) {
          for (final value in errors.values) {
            final message = _firstErrorMessage(value);
            if (message != null) return message;
          }
        }

        final message = _firstErrorMessage(
          response['message'] ?? response['error'],
        );
        if (message != null) return message;
      }

      return 'The request could not be completed (HTTP $statusCode).';
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'The request timed out. Check your connection and try again.',
      DioExceptionType.connectionError =>
        'Could not connect to the server. Check your internet connection.',
      DioExceptionType.cancel => 'The request was cancelled.',
      _ => unexpectedError,
    };
  }

  String? _firstErrorMessage(Object? value) {
    if (value is Iterable) {
      for (final item in value) {
        final message = _firstErrorMessage(item);
        if (message != null) return message;
      }
      return null;
    }

    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }

    return null;
  }

  Future<AuthSession> login({
    required String login,
    required String password,
  }) async {
    final response = await _dio.post(
      '/login',
      data: {'login': login, 'password': password},
      options: Options(extra: {'skipAuth': true}),
    );

    return AuthSession.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthSession> register({
    required String name,
    required String username,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _dio.post(
      '/register',
      data: {
        'name': name,
        'username': username,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      options: Options(extra: {'skipAuth': true}),
    );

    return AuthSession.fromJson(response.data as Map<String, dynamic>);
  }

  // Extract the success message returned by Laravel.
  String _getResponseMessage(Response response) {
    final data = Map<String, dynamic>.from(response.data as Map);
    return data['message'] as String;
  }

  // 1. Forgot Password
  Future<String> forgotPassword({required String phone}) async {
    final response = await _dio.post(
      '/forgot-password',
      data: {'phone': phone},
      options: Options(extra: {'skipAuth': true}),
    );

    return _getResponseMessage(response);
  }

  // 2. Resend Password Reset OTP
  Future<String> resendPasswordResetOtp({required String phone}) async {
    final response = await _dio.post(
      '/forgot-password/resend-otp',
      data: {'phone': phone},
      options: Options(extra: {'skipAuth': true}),
    );

    return _getResponseMessage(response);
  }

  // 3. Reset Password
  Future<String> resetPassword({
    required String phone,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _dio.post(
      '/reset-password',
      data: {
        'phone': phone,
        'otp': otp,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      options: Options(extra: {'skipAuth': true}),
    );

    return _getResponseMessage(response);
  }

  // 4. Verify Phone
  Future<String> verifyPhone({required String otp}) async {
    final response = await _dio.post('/otp/verify', data: {'otp': otp});

    return _getResponseMessage(response);
  }

  // 5. Resend Registration OTP
  Future<String> resendRegistrationOtp() async {
    final response = await _dio.post('/phone/resend-otp');

    return _getResponseMessage(response);
  }

  // 6. Change Password
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final response = await _dio.patch(
      '/change-password',
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
    );

    return _getResponseMessage(response);
  }

  Future<AuthUser> getCurrentUser() async {
    final response = await _dio.get('/me');
    final body = response.data as Map<String, dynamic>;
    return AuthUser.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _dio.post('/logout');
  }

  Future<void> registerDeviceToken(
    String token, {
    required String platform,
  }) async {
    await _dio.post(
      '/device-tokens',
      data: {'token': token, 'platform': platform},
    );
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year.$month.$day';
  }

  Future<BorrowingOrdersPage> getMyOrders({
    required int page,
    DateTime? from,
    DateTime? to,
  }) async {
    final queryParameters = <String, dynamic>{'page': page};

    if (from != null) {
      queryParameters['from'] = _formatDate(
        from,
      ).split(' ').first.split('.').join('-');
      print('from: ${queryParameters['from']}');
    }

    if (to != null) {
      queryParameters['to'] = _formatDate(
        to,
      ).split(' ').first.split('.').join('-');
      print('to: ${queryParameters['to']}');
    }

    final response = await _dio.get(
      '/my-orders',
      queryParameters: queryParameters,
    );

    return BorrowingOrdersPage.fromJson(response.data, page: page);
  }

  Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    required int borrowDays,
    required String addressType,
    String? deliveryAddress,
    bool saveAddress = false,
  }) async {
    final data = <String, dynamic>{
      'items': items,
      'borrow_days': borrowDays,
      'address_type': addressType,
    };

    // Send the address only when the user chooses a custom address.
    if (addressType == 'custom') {
      data['delivery_address'] = deliveryAddress?.trim();
      data['save_address'] = saveAddress;
    }

    final response = await _dio.post('/orders', data: data);

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<NotificationsPage> getNotifications({required int page}) async {
    final response = await _dio.get(
      '/notifications',
      queryParameters: {'page': page},
    );

    return NotificationsPage.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<List<BookCategory>> getHomeCategories() async {
    final response = await _dio.get('/categories/books');

    final categories = response.data['categories'] as List;

    return categories
        .map(
          (category) => BookCategory.fromJson(category as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<Book>> getBooksByCategory(int categoryId) async {
    final response = await _dio.get('/categories/$categoryId/books');
    final books = response.data['data'] as List;

    return books
        .map(
          (book) => Book.fromJson(
            book as Map<String, dynamic>,
            categoryId: categoryId,
          ),
        )
        .toList();
  }

  Future<List<Book>> getFavorites() async {
    final response = await _dio.get('/favorites');

    final favorites = response.data['data'] as List;

    return favorites
        .map((book) => Book.fromJson(book as Map<String, dynamic>))
        .toList();
  }

  Future<void> addFavorite(int bookId) async {
    await _dio.post('/books/$bookId/favorite');
  }

  Future<void> deleteFavorite(int bookId) async {
    await _dio.delete('/books/$bookId/favorite');
  }

  Future<List<Book>> searchBooks(String query) async {
    final response = await _dio.get(
      '/books',
      queryParameters: {'search': query},
    );

    print(response.data);

    final books = response.data['data'] as List;

    return books
        .map((book) => Book.fromJson(book as Map<String, dynamic>))
        .toList();
  }

  Future<List<Book>> searchBooksInCategory({
    required int categoryId,
    required String categoryName,
    required String bookName,
  }) async {
    final response = await _dio.get(
      '/categories',
      queryParameters: {'category': categoryName, 'bookname': bookName},
    );

    final categories = (response.data['data'] as List)
        .map(
          (category) => BookCategory.fromJson(category as Map<String, dynamic>),
        )
        .toList();

    for (final category in categories) {
      if (category.id == categoryId) {
        return category.books;
      }
    }

    return [];
  }
}
