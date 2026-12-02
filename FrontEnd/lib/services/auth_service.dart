import 'package:dio/dio.dart';

import '../models/auth_user.dart';
import 'api_client.dart';

class AuthService {
  const AuthService(this._apiClient);

  final ApiClient _apiClient;

  Future<AuthSession> login({
    required String login,
    required String password,
  }) async {
    final response = await _apiClient.post(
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
    final response = await _apiClient.post(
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

  Future<AuthUser> me() async {
    final response = await _apiClient.get('/me');
    final body = response.data as Map<String, dynamic>;
    return AuthUser.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _apiClient.post('/logout');
  }
}
