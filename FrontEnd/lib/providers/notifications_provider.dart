
import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../services/api_service.dart';

class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  List<AppNotification> notifications = [];

  bool isLoading = false;
  bool isLoadingMore = false;
  String? error;
  bool get hasMore => _currentPage < _lastPage;

  int _currentPage = 1;
  int _lastPage = 1;

  Future<void> loadNotifications() async {
    isLoading = true;
    error = null;
    _currentPage = 1;
    notifications = [];

    notifyListeners();

    try {
      final page = await _apiService.getNotifications(page: 1);

      notifications = page.notifications;
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } catch (e) {
      error = _apiService.getErrorMessage(e);
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (isLoadingMore || _currentPage >= _lastPage) return;

    isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _apiService.getNotifications(
        page: _currentPage + 1,
      );

      notifications.addAll(page.notifications);
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } catch (e) {
      error = _apiService.getErrorMessage(e);
    }

    isLoadingMore = false;
    notifyListeners();
  }
}
