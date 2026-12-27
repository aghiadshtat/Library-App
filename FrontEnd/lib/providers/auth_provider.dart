import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'dart:async';
import '../models/auth_user.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';

import '../services/notification_service.dart';

enum AuthStatus {
  initializing,
  idle,
  loading,
  authenticated,
  unverified,
  error,
}

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required ApiService apiService,
    required SecureStorageService secureStorage,
    required NotificationService notificationService,
  }) : _apiService = apiService,
       _secureStorage = secureStorage,
       _notificationService = notificationService  {
  _apiService.onUnauthorized = _handleUnauthorized;
}

  final ApiService _apiService;
  final SecureStorageService _secureStorage;
  final NotificationService _notificationService;
  // Subscription to listen for FCM token refresh events.
  StreamSubscription<String>? _tokenRefreshSubscription;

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
  bool get isIdle => _status == AuthStatus.idle;
  bool get isPhoneVerified => _user?.isPhoneVerified ?? false;
  bool get canAccessApp => isAuthenticated && isPhoneVerified;


Future<void> _handleUnauthorized() async {
  await _tokenRefreshSubscription?.cancel();
  _tokenRefreshSubscription = null;

  await _secureStorage.clearToken();

  _user = null;
  _error = null;
  _status = AuthStatus.idle;
  _isInitialized = true;

  notifyListeners();
}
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

      _status = isPhoneVerified
          ? AuthStatus.authenticated
          : AuthStatus.unverified;

      _isInitialized = true;

      if (isPhoneVerified) {
        await _registerDevice();
      }
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await _secureStorage.clearToken();
        _user = null;
        _error = null;
        _status = AuthStatus.idle;
        _isInitialized = true;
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

      _status = isPhoneVerified
          ? AuthStatus.authenticated
          : AuthStatus.unverified;

      _isInitialized = true;

      if (isPhoneVerified) {
        await _registerDevice();
      }
      notifyListeners();
      return true;
    } catch (error) {
      _error = _apiService.getErrorMessage(error);
      _status = AuthStatus.error;
    }

    notifyListeners();
    return false;
  }

/////////

Future<bool> verifyPhone({required String otp}) async {
  _status = AuthStatus.loading;
  _error = null;
  notifyListeners();

  try {
    await _apiService.verifyPhone(otp: otp);

    _user = await _apiService.getCurrentUser();

    if (!isPhoneVerified) {
      throw Exception('Phone verification was not confirmed.');
    }

    _status = AuthStatus.authenticated;
    await _registerDevice();

    notifyListeners();
    return true;
  } catch (error) {
    _error = _apiService.getErrorMessage(error);
    _status = AuthStatus.unverified;

    notifyListeners();
    return false;
  }
}

Future<bool> resendRegistrationOtp() async {
  try {
    await _apiService.resendRegistrationOtp();
    _error = null;
    notifyListeners();
    return true;
  } catch (error) {
    _error = _apiService.getErrorMessage(error);
    notifyListeners();
    return false;
  }
}



/////////
  Future<void> logout() async {
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;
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
      debugPrint('Device registration: Started');

      final fcmToken = await _notificationService.initialize();
      final platform = _notificationService.platform;

      if (fcmToken == null || platform == null) {
        debugPrint('Device registration: No token received');
        return;
      }

      // Start listening for future token changes.
      _listenForTokenRefresh();

      debugPrint('Device registration: Sending token to Laravel...');

      await _apiService.registerDeviceToken(fcmToken, platform: platform);

      debugPrint('Device registration: Successfully sent to Laravel');
    } catch (error, stackTrace) {
      debugPrint('Device registration error: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void clearError() {
    if (_error == null) {
      return;
    }
    _error = null;
    _status = _user == null
        ? AuthStatus.idle
        : isPhoneVerified
        ? AuthStatus.authenticated
        : AuthStatus.unverified;
    notifyListeners();
  }

  void _listenForTokenRefresh() {
    // Prevent multiple listeners.
    if (_tokenRefreshSubscription != null) return;

    _tokenRefreshSubscription = _notificationService.onTokenRefresh.listen(
      (newToken) async {
        try {
          debugPrint('FCM: Token refreshed');

          final platform = _notificationService.platform;
          if (platform == null) return;
          await _apiService.registerDeviceToken(newToken, platform: platform);

          debugPrint('FCM: New token sent to Laravel');
        } catch (error, stackTrace) {
          debugPrint('FCM token refresh error: $error');
          debugPrintStack(stackTrace: stackTrace);
        }
      },
      onError: (error) {
        debugPrint('FCM token refresh stream error: $error');
      },
    );
  }
}
