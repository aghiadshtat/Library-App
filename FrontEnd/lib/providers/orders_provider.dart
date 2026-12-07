import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../models/borrowing_order.dart';
import '../services/api_service.dart';

enum OrdersStatus { idle, loading, loaded, error }

class OrdersProvider extends ChangeNotifier {
  OrdersProvider({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;
  final List<BorrowingOrder> _orders = [];
  OrdersStatus _status = OrdersStatus.idle;
  String? _error;
  int _currentPage = 0;
  int _lastPage = 1;
  bool _isLoadingMore = false;

  OrdersStatus get status => _status;
  String? get error => _error;
  bool get isLoading => _status == OrdersStatus.loading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _currentPage < _lastPage;
  List<BorrowingOrder> get orders => List.unmodifiable(_orders);

  Future<void> loadOrders() async {
    _status = OrdersStatus.loading;
    _error = null;
    _orders.clear();
    _currentPage = 0;
    _lastPage = 1;
    notifyListeners();

    try {
      final page = await _apiService.getMyOrders(page: 1);
      _appendPage(page);
      _status = OrdersStatus.loaded;
    } catch (error) {
      _error = _errorMessage(error);
      _status = OrdersStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!hasMore || _isLoadingMore || _status == OrdersStatus.loading) {
      return;
    }

    _isLoadingMore = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _apiService.getMyOrders(page: _currentPage + 1);
      _appendPage(page);
    } catch (error) {
      _error = _errorMessage(error);
    }
    _isLoadingMore = false;
    notifyListeners();
  }

// this function what is added to the order when i call loadOrders or when i append page 
  void _appendPage(BorrowingOrdersPage page) {
    final existingIds = _orders.map((order) => order.id).toSet();
    _orders.addAll(
      page.orders.where((order) => !existingIds.contains(order.id)),
    );
    _currentPage = page.currentPage;
    _lastPage = page.lastPage;
  }

// if i can't call from the server there error in the server  
  String _errorMessage(Object error) {
    if (error is DioException) {
      final response = error.response?.data;
      if (response is Map && response['message'] != null) {
        return response['message'].toString();
      }
      return error.message ?? 'Could not connect to the server.';
    }
    return error.toString();
  }
}
