import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../models/auth_user.dart';
import '../models/borrowing_order.dart';
import 'secure_storage_service.dart';
import '../models/book.dart';
import '../models/notifications_page.dart';

class ApiService {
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
          final token = await _secureStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final SecureStorageService _secureStorage;

  String getErrorMessage(Object error) {
    // if (error is DioException) {
    //   final response = error.response?.data;
    //   if (response is Map) {
    //     final errors = response['errors'];
    //     if (errors is Map) {
    //       for (final value in errors.values) {
    //         if (value is List && value.isNotEmpty) {
    //           return value.first.toString();
    //         }
    //         if (value != null) {
    //           return value.toString();
    //         }
    //       }
    //     }

    //     final message = response['message'] ?? response['error'];
    //     if (message != null) {
    //       return message.toString();
    //     }
    //   }

    //   if (error.message != null && error.message!.isNotEmpty) {
    //     return error.message!;
    //   }
    //   return 'Could not connect to the server.';
    // }
    return "there is internal problem in this app.";
    // return error.toString();
  }

  Future<AuthSession> login({
    required String login,
    required String password,
  }) async {
    final response = await _dio.post(
      '/login',
      data: {'login': login, 'password': password},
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
    );
    return AuthSession.fromJson(response.data as Map<String, dynamic>);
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
}
