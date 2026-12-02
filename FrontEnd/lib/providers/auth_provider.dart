import 'package:flutter/foundation.dart';

import '../models/app_exception.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';

enum AuthStatus { initializing, idle, loading, authenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required SecureStorageService secureStorage,
  }) : _authService = authService,
       _secureStorage = secureStorage;

  final AuthService _authService;
  final SecureStorageService _secureStorage;

  AuthStatus _status = AuthStatus.initializing;
  AuthUser? _user;
  AppException? _error;
  bool _isInitialized = false;

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  AppException? get error => _error;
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

      _user = await _authService.me();
      _status = AuthStatus.authenticated;
      _isInitialized = true;
    } on AppException catch (error) {
      if (error.type == AppExceptionType.unauthorized) {
        await _secureStorage.clearToken();
        _user = null;
        _error = null;
        _status = AuthStatus.idle;
        _isInitialized = true;
      } else {
        _error = error;
        _status = AuthStatus.error;
      }
    } catch (error) {
      _error = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
      _status = AuthStatus.error;
    }

    notifyListeners();
  }

  Future<bool> login({required String login, required String password}) {
    return _authenticate(
      () => _authService.login(login: login, password: password),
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
      () => _authService.register(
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
      notifyListeners();
      return true;
    } on AppException catch (error) {
      _error = error;
      _status = AuthStatus.error;
    } catch (error) {
      _error = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
      _status = AuthStatus.error;
    }

    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } finally {
      await _secureStorage.clearToken();
      _user = null;
      _error = null;
      _status = AuthStatus.idle;
      _isInitialized = true;
      notifyListeners();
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
