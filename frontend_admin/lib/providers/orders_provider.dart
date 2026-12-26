import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/app_exception.dart';
import '../models/borrowing_dashboard_statistics.dart';
import '../models/order.dart';
import '../models/order_status.dart';
import '../services/orders_service.dart';

enum OrderStatusFilter { all, preparing, sent, received, returned, canceled }

class OrdersProvider extends ChangeNotifier {
  OrdersProvider(this._ordersService);

  final OrdersService _ordersService;
  List<Order> _orders = [];
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  DateTime? _fromDate;
  DateTime? _toDate;
  OrderStatusFilter _statusFilter = OrderStatusFilter.all;
  bool _isLoading = false;
  AppException? _error;
  AppException? _updateError;
  final Set<int> _updatingOrderIds = {};
  final Map<int, OrderStatus> _updatingOrderActions = {};
  int _requestGeneration = 0;
  int _statisticsRequestGeneration = 0;
  BorrowingDashboardStatistics? _dashboardStatistics;
  bool _isLoadingDashboardStatistics = false;
  AppException? _dashboardStatisticsError;
  List<Order> _userOrders = [];
  int? _userOrdersUserId;
  int _userOrdersCurrentPage = 1;
  int _userOrdersLastPage = 1;
  int _userOrdersTotal = 0;
  bool _isLoadingUserOrders = false;
  AppException? _userOrdersError;
  int _userOrdersRequestGeneration = 0;
  int? _failedUserOrdersPage;

  List<Order> get orders => List.unmodifiable(_orders);
  List<Order> get userOrders => List.unmodifiable(_userOrders);
  int? get userOrdersUserId => _userOrdersUserId;
  int get userOrdersCurrentPage => _userOrdersCurrentPage;
  int get userOrdersLastPage => _userOrdersLastPage;
  int get userOrdersTotal => _userOrdersTotal;
  bool get isLoadingUserOrders => _isLoadingUserOrders;
  AppException? get userOrdersError => _userOrdersError;
  BorrowingDashboardStatistics? get dashboardStatistics => _dashboardStatistics;
  bool get isLoadingDashboardStatistics => _isLoadingDashboardStatistics;
  AppException? get dashboardStatisticsError => _dashboardStatisticsError;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;
  OrderStatusFilter get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  AppException? get error => _error;
  AppException? get updateError => _updateError;
  Set<int> get updatingOrderIds => Set.unmodifiable(_updatingOrderIds);
  bool isUpdatingAction(int id, OrderStatus status) =>
      _updatingOrderActions[id] == status;

  Future<void> loadOrders({int page = 1}) async {
    if (page < 1 || page > _lastPage) {
      return;
    }
    final generation = ++_requestGeneration;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _ordersService.getOrders(
        page: page,
        from: _formatDate(_fromDate),
        to: _formatDate(_toDate),
        status: _statusFilter == OrderStatusFilter.all
            ? null
            : _statusFilter.name,
      );
      if (generation != _requestGeneration) {
        return;
      }
      _orders = result.orders;
      _currentPage = result.currentPage;
      _lastPage = result.lastPage;
      _total = result.total;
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

  Future<void> loadUserOrders({required int userId, int page = 1}) async {
    if (page < 1 ||
        (_userOrdersUserId == userId && page > _userOrdersLastPage)) {
      return;
    }

    final generation = ++_userOrdersRequestGeneration;
    if (_userOrdersUserId != userId) {
      _userOrders = [];
      _userOrdersCurrentPage = 1;
      _userOrdersLastPage = 1;
      _userOrdersTotal = 0;
    }
    _userOrdersUserId = userId;
    _userOrdersError = null;
    _isLoadingUserOrders = true;
    notifyListeners();

    try {
      final result = await _ordersService.getUserOrders(
        userId: userId,
        page: page,
      );
      if (generation != _userOrdersRequestGeneration) {
        return;
      }
      _userOrders = result.orders;
      _userOrdersCurrentPage = result.currentPage;
      _userOrdersLastPage = result.lastPage;
      _userOrdersTotal = result.total;
      _failedUserOrdersPage = null;
    } on AppException catch (error) {
      if (generation == _userOrdersRequestGeneration) {
        _userOrdersError = error;
        _failedUserOrdersPage = page;
      }
    } catch (error) {
      if (generation == _userOrdersRequestGeneration) {
        _userOrdersError = AppException(
          type: AppExceptionType.unknown,
          message: error.toString(),
        );
        _failedUserOrdersPage = page;
      }
    } finally {
      if (generation == _userOrdersRequestGeneration) {
        _isLoadingUserOrders = false;
        notifyListeners();
      }
    }
  }

  Future<void> retryUserOrders() {
    final userId = _userOrdersUserId;
    if (userId == null) {
      return Future.value();
    }
    return loadUserOrders(
      userId: userId,
      page: _failedUserOrdersPage ?? _userOrdersCurrentPage,
    );
  }

  Future<void> setDateRange({DateTime? from, DateTime? to}) async {
    _fromDate = from;
    _toDate = to;
    await loadOrders(page: 1);
  }

  Future<void> clearDateRange() => setDateRange();

  Future<void> setStatusFilter(OrderStatusFilter filter) async {
    if (_statusFilter == filter) {
      return;
    }
    _statusFilter = filter;
    await loadOrders(page: 1);
  }

  void clearUpdateError() {
    _updateError = null;
    notifyListeners();
  }

  Future<void> sendOrder(int id) =>
      _updateOrder(id, OrderStatus.sent, _ordersService.sendOrder);

  Future<void> receiveOrder(int id) =>
      _updateOrder(id, OrderStatus.received, _ordersService.receiveOrder);

  Future<void> returnOrder(int id) =>
      _updateOrder(id, OrderStatus.returned, _ordersService.returnOrder);

  Future<void> cancelOrder(int id) =>
      _updateOrder(id, OrderStatus.canceled, _ordersService.cancelOrder);

  Future<void> retry() => loadOrders(page: _currentPage);

  Future<void> loadDashboardStatistics() async {
    final generation = ++_statisticsRequestGeneration;
    _isLoadingDashboardStatistics = true;
    _dashboardStatisticsError = null;
    notifyListeners();

    try {
      final result = await _ordersService.getDashboardStatistics();
      if (generation == _statisticsRequestGeneration) {
        _dashboardStatistics = result;
      }
    } on AppException catch (error) {
      if (generation == _statisticsRequestGeneration) {
        _dashboardStatisticsError = error;
      }
    } catch (error) {
      if (generation == _statisticsRequestGeneration) {
        _dashboardStatisticsError = AppException(
          type: AppExceptionType.unknown,
          message: error.toString(),
        );
      }
    } finally {
      if (generation == _statisticsRequestGeneration) {
        _isLoadingDashboardStatistics = false;
        notifyListeners();
      }
    }
  }

  Future<void> _updateOrder(
    int id,
    OrderStatus status,
    Future<void> Function(int id) update,
  ) async {
    if (_updatingOrderIds.contains(id)) {
      return;
    }

    _updatingOrderIds.add(id);
    _updatingOrderActions[id] = status;
    _updateError = null;
    notifyListeners();

    var shouldRefresh = false;
    try {
      await update(id);
      final index = _orders.indexWhere((order) => order.id == id);
      if (index >= 0) {
        _orders[index] = _orders[index].copyWith(status: status);
        notifyListeners();
        shouldRefresh = true;
      }
    } on AppException catch (error) {
      _updateError = error;
    } catch (error) {
      _updateError = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
    } finally {
      _updatingOrderIds.remove(id);
      _updatingOrderActions.remove(id);
      notifyListeners();
    }
    if (shouldRefresh) {
      await Future.wait([
        loadOrders(page: _currentPage),
        loadDashboardStatistics(),
      ]);
    }
  }

  String? _formatDate(DateTime? date) {
    return date == null ? null : DateFormat('yyyy-MM-dd').format(date);
  }
}
