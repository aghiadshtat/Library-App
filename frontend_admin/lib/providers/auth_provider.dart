import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_exception.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/secure_storage_service.dart';

enum AuthStatus { initializing, idle, loading, authenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this.authService,
    required this.secureStorage,
    this.notificationService,
  }) {
    authService.setSessionExpiredHandler(_handleSessionExpired);
  }

  final AuthService authService;
  final SecureStorageService secureStorage;
  final NotificationService? notificationService;
  StreamSubscription<String>? _tokenRefreshSubscription;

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
      await _registerCurrentDeviceToken();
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
      await _registerCurrentDeviceToken();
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
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;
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

  Future<void> _registerCurrentDeviceToken() async {
    final service = notificationService;
    final platform = service?.platform;
    if (service == null || platform == null) return;

    try {
      final token = await service.initialize();
      if (token == null) return;
      await authService.registerDeviceToken(token, platform: platform);
      _listenForTokenRefresh(service);
    } catch (error, stackTrace) {
      debugPrint('Device token registration error: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void _listenForTokenRefresh(NotificationService service) {
    if (_tokenRefreshSubscription != null) return;

    _tokenRefreshSubscription = service.onTokenRefresh.listen(
      (token) async {
        final platform = service.platform;
        if (platform == null) return;
        try {
          await authService.registerDeviceToken(token, platform: platform);
        } catch (error, stackTrace) {
          debugPrint('FCM token refresh error: $error');
          debugPrintStack(stackTrace: stackTrace);
        }
      },
      onError: (Object error) {
        debugPrint('FCM token refresh stream error: $error');
      },
    );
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
