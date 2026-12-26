import '../models/borrowing_dashboard_statistics.dart';
import '../models/paginated_orders.dart';
import 'api_client.dart';

class OrdersService {
  const OrdersService(this._apiClient);

  final ApiClient _apiClient;

  Future<BorrowingDashboardStatistics> getDashboardStatistics() async {
    final response = await _apiClient.get('/admin/dashboard');
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Dashboard statistics response is invalid.');
    }
    return BorrowingDashboardStatistics.fromJson(
      Map<String, dynamic>.from(body),
    );
  }

  Future<PaginatedOrders> getOrders({
    int page = 1,
    String? from,
    String? to,
    String? status,
  }) async {
    final queryParameters = <String, dynamic>{'page': page};
    if (from != null) {
      queryParameters['from'] = from;
    }
    if (to != null) {
      queryParameters['to'] = to;
    }
    if (status != null) {
      queryParameters['status'] = status;
    }

    final response = await _apiClient.get(
      '/admin/orders',
      queryParameters: queryParameters,
    );
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('Orders response is invalid.');
    }
    return PaginatedOrders.fromJson(Map<String, dynamic>.from(body));
  }

  Future<PaginatedOrders> getUserOrders({
    required int userId,
    int page = 1,
  }) async {
    final response = await _apiClient.get(
      '/users/$userId/orders',
      queryParameters: {'page': page},
    );
    final body = response.data;
    if (body is! Map) {
      throw const FormatException('User orders response is invalid.');
    }
    return PaginatedOrders.fromJson(Map<String, dynamic>.from(body));
  }

  Future<void> sendOrder(int id) async {
    await _apiClient.patch('/admin/orders/$id/send');
  }

  Future<void> receiveOrder(int id) async {
    await _apiClient.patch('/admin/orders/$id/receive');
  }

  Future<void> returnOrder(int id) async {
    await _apiClient.patch('/admin/orders/$id/return');
  }

  Future<void> cancelOrder(int id) async {
    await _apiClient.patch('/orders/$id/cancel');
  }
}
