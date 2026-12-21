import 'package:flutter/foundation.dart';

import '../models/app_exception.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';

enum AuthStatus { initializing, idle, loading, authenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.authService, required this.secureStorage}) {
    authService.setSessionExpiredHandler(_handleSessionExpired);
  }

  final AuthService authService;
  final SecureStorageService secureStorage;

  AuthStatus _status = AuthStatus.initializing;
  AuthUser? _user;
  AppException? _error;
  bool _isInitialized = false;

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  AppException? get error => _error;

  // bool get isAuthenticated => _user?.isAdmin ?? false;
  bool get isAuthenticated => _user != null;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _status == AuthStatus.loading;

  Future<void> restoreSession() async {
    _status = AuthStatus.initializing;
    _error = null;
    notifyListeners();

    try {
      final token = await secureStorage.readToken();
      if (token == null || token.isEmpty) {
        _status = AuthStatus.idle;
        return;
      }

      final user = await authService.me();
      // if (!user.isAdmin) {
      //   try {
      //     await authService.logout(token: token);
      //   } finally {
      //     await secureStorage.clearToken();
      //   }
      //   _error = const AppException(
      //     type: AppExceptionType.forbidden,
      //     message: 'This account does not have administrator access.',
      //   );
      //   _status = AuthStatus.error;
      //   return;
      // }

      _user = user;
      _status = AuthStatus.authenticated;
    } on AppException catch (error) {
      if (error.type == AppExceptionType.unauthorized) {
        await secureStorage.clearToken();
        _user = null;
        _error ??= const AppException(
          type: AppExceptionType.sessionExpired,
          message: 'Session expired. Please sign in again.',
        );
        _status = AuthStatus.idle;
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
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> login({required String login, required String password}) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final session = await authService.login(login: login, password: password);
      // if (!session.user.isAdmin) {
      //   await authService.logout(token: session.token);
      //   _error = const AppException(
      //     type: AppExceptionType.forbidden,
      //     message: 'This account does not have administrator access.',
      //   );
      //   _status = AuthStatus.error;
      //   _isInitialized = true;
      //   notifyListeners();
      //   return false;
      // }

      await secureStorage.saveToken(session.token);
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
      await authService.logout();
    } finally {
      await secureStorage.clearToken();
      _user = null;
      _error = null;
      _status = AuthStatus.idle;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> _handleSessionExpired() async {
    await secureStorage.clearToken();
    _user = null;
    _error = const AppException(
      type: AppExceptionType.sessionExpired,
      message: 'Session expired. Please sign in again.',
    );
    _status = AuthStatus.idle;
    _isInitialized = true;
    notifyListeners();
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
