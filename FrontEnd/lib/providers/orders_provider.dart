
import 'package:flutter/foundation.dart';

import '../models/borrowing_order.dart';
import '../services/api_service.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  List<BorrowingOrder> orders = [];

  bool isLoading = false;
  bool isLoadingMore = false;
  String? error;

  int _currentPage = 1;
  int _lastPage = 1;
  bool get hasMore => _currentPage < _lastPage;

  DateTime? _from;
  DateTime? _to;

  Future<void> loadOrders({DateTime? from, DateTime? to}) async {
    _from = from;
    _to = to;

    isLoading = true;
    error = null;
    _currentPage = 1;
    orders = [];

    notifyListeners();

    try {
      final page = await _apiService.getMyOrders(
        page: 1,
        from: _from,
        to: _to,
      );

      orders = page.orders;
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
      final page = await _apiService.getMyOrders(
        page: _currentPage + 1,
        from: _from,
        to: _to,
      );

      orders.addAll(page.orders);
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
    } catch (e) {
      error = _apiService.getErrorMessage(e);
    }

    isLoadingMore = false;
    notifyListeners();
  }
}
