import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../models/auth_user.dart';
import '../models/borrowing_order.dart';
import 'secure_storage_service.dart';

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

  Future<BorrowingOrdersPage> getMyOrders({required int page}) async {
    final response = await _dio.get(
      '/my-orders',
      queryParameters: {'page': page},
    );
    return BorrowingOrdersPage.fromJson(response.data, page: page);
  }

  Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    required int borrowDays,
    required String addressType,
    String? deliveryAddress,
  }) async {
    final data = <String, dynamic>{
      'items': items,
      'borrow_days': borrowDays,
      'address_type': addressType,
    };

    // Send the address only when the user chooses a custom address.
    if (addressType == 'custom') {
      data['delivery_address'] = deliveryAddress?.trim();
    }

    final response = await _dio.post('/orders', data: data);

    return Map<String, dynamic>.from(response.data as Map);
  }
}
