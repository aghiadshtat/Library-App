import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../models/auth_user.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';

import '../services/notification_service.dart';


enum AuthStatus { initializing, idle, loading, authenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required ApiService apiService,
    required SecureStorageService secureStorage, 
    required NotificationService notificationService,
  }) : _apiService = apiService,
       _secureStorage = secureStorage,
        _notificationService = notificationService;

  final ApiService _apiService;
  final SecureStorageService _secureStorage;
  final NotificationService _notificationService;

  AuthStatus _status = AuthStatus.initializing;
  AuthUser? _user;
  String? _error;
  bool _isInitialized = false;

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _status == AuthStatus.loading;

  Future<void> restoreSession() async {
    _status = AuthStatus.initializing;
    _error = null;
    notifyListeners();

    try {
      final token = await _secureStorage.readToken();
      if (token == null || token.isEmpty) {
        _status = AuthStatus.idle;
        _isInitialized = true;
        notifyListeners();
        return;
      }

      _user = await _apiService.getCurrentUser();
      _status = AuthStatus.authenticated;
      _isInitialized = true;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await _secureStorage.clearToken();
        _user = null;
        _error = null;
        _status = AuthStatus.idle;
        _isInitialized = true;
        await _registerDevice();
      } else {
        _error = _apiService.getErrorMessage(error);
        _status = AuthStatus.error;
      }
    } catch (error) {
      _error = _apiService.getErrorMessage(error);
      _status = AuthStatus.error;
    }

    notifyListeners();
  }

  Future<bool> login({required String login, required String password}) {
    return _authenticate(
      () => _apiService.login(login: login, password: password),
    );
  }

  Future<bool> register({
    required String name,
    required String username,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) {
    return _authenticate(
      () => _apiService.register(
        name: name,
        username: username,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
      ),
    );
  }

  Future<bool> _authenticate(
    Future<AuthSession> Function() authenticate,
  ) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final session = await authenticate();
      await _secureStorage.saveToken(session.token);
      _user = session.user;
      _status = AuthStatus.authenticated;
      _isInitialized = true;
      await _registerDevice();
      notifyListeners();
      return true;
    } catch (error) {
      _error = _apiService.getErrorMessage(error);
      _status = AuthStatus.error;
    }

    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } finally {
      await _secureStorage.clearToken();
      _user = null;
      _error = null;
      _status = AuthStatus.idle;
      _isInitialized = true;
      notifyListeners();
    }
  }

Future<void> _registerDevice() async {
  try {
    final fcmToken = await _notificationService.initialize();

    if (fcmToken == null) {
      return;
    }

    await _apiService.registerDeviceToken(fcmToken);
  } catch (error) {
    debugPrint('Device registration failed: $error');
  }
}

  void clearError() {
    if (_error == null) {
      return;
    }
    _error = null;
    _status = _user == null ? AuthStatus.idle : AuthStatus.authenticated;
    notifyListeners();
  }
}
