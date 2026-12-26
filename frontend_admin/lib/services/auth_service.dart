import 'package:dio/dio.dart';

import '../models/auth_user.dart';
import 'api_client.dart';

class AuthService {
  const AuthService(this._apiClient);

  final ApiClient _apiClient;

  void setSessionExpiredHandler(Future<void> Function()? handler) {
    _apiClient.setSessionExpiredHandler(handler);
  }

  Future<AuthSession> login({
    required String login,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/admin',
      data: {'login': login, 'password': password},
      options: Options(extra: {'skipAuth': true}),
    );
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Authentication response is invalid.');
    }
    return AuthSession.fromJson(Map<String, dynamic>.from(body));
  }

  Future<AuthUser> me() async {
    final response = await _apiClient.get('/me');
    final body = response.data;
    if (body is! Map || body['user'] is! Map) {
      throw const FormatException('User response is invalid.');
    }
    return AuthUser.fromJson(Map<String, dynamic>.from(body['user'] as Map));
  }

  Future<void> registerDeviceToken(
    String token, {
    required String platform,
  }) async {
    await _apiClient.post(
      '/device-tokens',
      data: {'token': token, 'platform': platform},
    );
  }

  Future<void> logout({String? token}) async {
    final options = token == null
        ? null
        : Options(headers: {'Authorization': 'Bearer $token'});
    await _apiClient.post('/logout', options: options);
  }
}
