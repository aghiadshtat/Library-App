import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../models/app_exception.dart';
import '../models/app_notification.dart';
import '../providers/auth_provider.dart';
import '../services/notification_service.dart';
import '../services/notifications_api_service.dart';

class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider(
    this._apiService,
    this._notificationService,
    this._authProvider,
  ) {
    _authProvider.addListener(_onAuthChanged);
    _setAuthenticated(_authProvider.isAuthenticated);
  }

  final NotificationsApiService _apiService;
  final NotificationService _notificationService;
  final AuthProvider _authProvider;

  List<AppNotification> _notifications = [];
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  int _unreadCount = 0;
  bool _isLoading = false;
  bool _hasLoadedNotifications = false;
  AppException? _error;
  AppException? _actionError;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  Timer? _refreshDebounce;
  int _requestGeneration = 0;
  final Set<int> _updatingIds = {};
  bool _isAuthenticated = false;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  AppException? get error => _error;
  AppException? get actionError => _actionError;
  Set<int> get updatingIds => Set.unmodifiable(_updatingIds);

  void _onAuthChanged() {
    _setAuthenticated(_authProvider.isAuthenticated);
  }

  void _setAuthenticated(bool authenticated) {
    if (_isAuthenticated == authenticated) {
      return;
    }
    _isAuthenticated = authenticated;
    _requestGeneration++;
    _refreshDebounce?.cancel();
    _refreshDebounce = null;
    unawaited(_messageSubscription?.cancel());
    _messageSubscription = null;

    if (!authenticated) {
      _notifications = [];
      _currentPage = 1;
      _lastPage = 1;
      _total = 0;
      _unreadCount = 0;
      _isLoading = false;
      _hasLoadedNotifications = false;
      _error = null;
      _actionError = null;
      _updatingIds.clear();
      notifyListeners();
      return;
    }

    _messageSubscription = _notificationService.onMessage.listen(
      (_) => _scheduleRealtimeRefresh(),
      onError: (Object error) {
        debugPrint('In-app notification stream error: $error');
      },
    );
    unawaited(refreshUnreadCount());
  }

  void _scheduleRealtimeRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!_isAuthenticated) {
        return;
      }
      unawaited(refreshUnreadCount());
      if (_hasLoadedNotifications) {
        unawaited(loadNotifications(page: 1));
      }
    });
  }

  Future<void> refreshUnreadCount() async {
    if (!_isAuthenticated) {
      return;
    }
    try {
      final count = await _apiService.getUnreadCount();
      if (_isAuthenticated) {
        _unreadCount = count;
        notifyListeners();
      }
    } on AppException catch (error) {
      _error = error;
      notifyListeners();
    } catch (error) {
      _error = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
      notifyListeners();
    }
  }

  Future<void> loadNotifications({int page = 1}) async {
    if (!_isAuthenticated || page < 1 || page > _lastPage) {
      return;
    }
    final generation = ++_requestGeneration;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.getNotifications(page: page);
      if (generation != _requestGeneration) {
        return;
      }
      _notifications = result.notifications;
      _currentPage = result.currentPage;
      _lastPage = result.lastPage;
      _total = result.total;
      _hasLoadedNotifications = true;
    } on AppException catch (error) {
      if (generation == _requestGeneration) {
        _error = error;
      }
    } catch (error) {
      if (generation == _requestGeneration) {
        _error = AppException(
          type: AppExceptionType.unknown,
          message: error.toString(),
        );
      }
    } finally {
      if (generation == _requestGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> markAsRead(AppNotification notification) async {
    if (notification.isRead || _updatingIds.contains(notification.id)) {
      return true;
    }
    _updatingIds.add(notification.id);
    _actionError = null;
    notifyListeners();

    try {
      await _apiService.markAsRead(notification.id);
      _notifications = _notifications.map((item) {
        return item.id == notification.id
            ? item.copyWith(readAt: DateTime.now())
            : item;
      }).toList();
      _unreadCount = (_unreadCount - 1).clamp(0, _unreadCount);
      return true;
    } on AppException catch (error) {
      _actionError = error;
    } catch (error) {
      _actionError = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
    } finally {
      _updatingIds.remove(notification.id);
      notifyListeners();
    }
    return false;
  }

  Future<bool> markAllAsRead() async {
    _actionError = null;
    try {
      await _apiService.markAllAsRead();
      final now = DateTime.now();
      _notifications = _notifications
          .map((item) => item.isRead ? item : item.copyWith(readAt: now))
          .toList();
      _unreadCount = 0;
      notifyListeners();
      return true;
    } on AppException catch (error) {
      _actionError = error;
    } catch (error) {
      _actionError = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
    }
    notifyListeners();
    return false;
  }

  void clearActionError() {
    _actionError = null;
    notifyListeners();
  }

  Future<void> retry() => loadNotifications(page: _currentPage);

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    _refreshDebounce?.cancel();
    unawaited(_messageSubscription?.cancel());
    super.dispose();
  }
}
