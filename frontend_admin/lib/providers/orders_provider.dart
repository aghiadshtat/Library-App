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

  List<Order> get orders => List.unmodifiable(_orders);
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

  List<Order> get filteredOrders {
    if (_statusFilter == OrderStatusFilter.all) {
      return orders;
    }
    final status = OrderStatus.values.byName(_statusFilter.name);
    return List.unmodifiable(_orders.where((order) => order.status == status));
  }

  int countForStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).length;
  }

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

  Future<void> setDateRange({DateTime? from, DateTime? to}) async {
    _fromDate = from;
    _toDate = to;
    await loadOrders(page: 1);
  }

  Future<void> clearDateRange() => setDateRange();

  void setStatusFilter(OrderStatusFilter filter) {
    _statusFilter = filter;
    notifyListeners();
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
