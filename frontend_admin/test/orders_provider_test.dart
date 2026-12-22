import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_admin/models/borrowing_dashboard_statistics.dart';
import 'package:frontend_admin/models/order.dart';
import 'package:frontend_admin/models/order_status.dart';
import 'package:frontend_admin/providers/orders_provider.dart';
import 'package:frontend_admin/services/api_client.dart';
import 'package:frontend_admin/services/orders_service.dart';
import 'package:frontend_admin/services/secure_storage_service.dart';

void main() {
  test(
    'loads borrowing statistics from the admin dashboard endpoint',
    () async {
      final adapter = _OrdersAdapter();
      final provider = _createProvider(adapter);
      addTearDown(provider.dispose);

      await provider.loadDashboardStatistics();

      expect(adapter.requestedPaths, contains('/api/admin/dashboard'));
      expect(
        provider.dashboardStatistics,
        isA<BorrowingDashboardStatistics>()
            .having(
              (statistics) => statistics.currentlyBorrowedBooks,
              'currently borrowed',
              16,
            )
            .having(
              (statistics) => statistics.borrowedBooksThisMonth,
              'borrowed books this month',
              16,
            )
            .having(
              (statistics) =>
                  statistics.topBorrowedBooksThisMonth.single.titleAr,
              'top book Arabic title',
              'مفاهيم أنظمة التشغيل',
            )
            .having(
              (statistics) =>
                  statistics.topBorrowedBooksThisMonth.single.totalBorrowed,
              'top book borrow count',
              2,
            ),
      );
      expect(provider.dashboardStatisticsError, isNull);
    },
  );

  test('parses order, borrower and nested book data from Laravel JSON', () {
    final order = Order.fromJson(_orderJson(1, 'preparing'));

    expect(order.userId, 20);
    expect(order.userName, 'Lina');
    expect(order.userPhone, '555-0100');
    expect(order.items.single.bookId, 7);
    expect(order.items.single.bookTitleEn, 'The Library');
    expect(order.items.single.quantity, 2);
    expect(order.status, OrderStatus.preparing);
    expect(OrderStatus.fromString('returned'), OrderStatus.returned);
    expect(() => OrderStatus.fromString('unknown'), throwsFormatException);
  });

  test('loads date and status filters from the API', () async {
    final adapter = _OrdersAdapter()
      ..orders[1] = _orderJson(1, 'preparing')
      ..orders[2] = _orderJson(2, 'sent');
    final provider = _createProvider(adapter);
    addTearDown(provider.dispose);

    await provider.setDateRange(
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 10),
    );

    expect(adapter.requestedParameters.single, {
      'page': 1,
      'from': '2026-12-01',
      'to': '2026-12-10',
    });
    expect(provider.currentPage, 1);
    expect(provider.lastPage, 2);
    expect(provider.total, 2);

    await provider.setStatusFilter(OrderStatusFilter.sent);

    expect(adapter.requestedParameters.last, {
      'page': 1,
      'from': '2026-12-01',
      'to': '2026-12-10',
      'status': 'sent',
    });
    expect(provider.orders.map((order) => order.id), [2]);
  });

  test(
    'updates lifecycle states and uses the backend cancellation route',
    () async {
      final adapter = _OrdersAdapter()
        ..orders[1] = _orderJson(1, 'preparing')
        ..orders[2] = _orderJson(2, 'preparing');
      final provider = _createProvider(adapter);
      addTearDown(provider.dispose);

      await provider.loadOrders();
      await provider.sendOrder(1);
      expect(
        provider.orders.firstWhere((order) => order.id == 1).status,
        OrderStatus.sent,
      );
      expect(
        provider.orders.firstWhere((order) => order.id == 1).dueDate,
        isNotNull,
      );

      await provider.receiveOrder(1);
      await provider.returnOrder(1);
      await provider.cancelOrder(2);

      expect(
        provider.orders.firstWhere((order) => order.id == 1).status,
        OrderStatus.returned,
      );
      expect(
        provider.orders.firstWhere((order) => order.id == 2).status,
        OrderStatus.canceled,
      );
      expect(adapter.requestedPaths, contains('/api/admin/orders/1/send'));
      expect(adapter.requestedPaths, contains('/api/admin/orders/1/receive'));
      expect(adapter.requestedPaths, contains('/api/admin/orders/1/return'));
      expect(adapter.requestedPaths, contains('/api/orders/2/cancel'));
      expect(provider.updatingOrderIds, isEmpty);
    },
  );

  test('preserves backend validation details when sending fails', () async {
    final adapter = _OrdersAdapter()..failSendWithInsufficientStock = true;
    adapter.orders[2] = _orderJson(2, 'preparing');
    final provider = _createProvider(adapter);
    addTearDown(provider.dispose);

    await provider.loadOrders();
    await provider.sendOrder(2);

    expect(
      provider.updateError?.fieldErrors['items'],
      contains(
        'Not enough available copies for book: The Pragmatic Programmer',
      ),
    );
  });
}

OrdersProvider _createProvider(_OrdersAdapter adapter) {
  final apiClient = ApiClient(
    secureStorage: _MemorySecureStorage(),
    dio: Dio(BaseOptions(baseUrl: 'https://library.test/api'))
      ..httpClientAdapter = adapter,
  );
  return OrdersProvider(OrdersService(apiClient));
}

Map<String, dynamic> _orderJson(int id, String status) {
  return {
    'id': id,
    'user_id': 20,
    'user': {'id': 20, 'name': 'Lina', 'phone': '555-0100'},
    'status': status,
    'total_price': '6.50',
    'borrow_days': 14,
    'due_date': status == 'sent' || status == 'received'
        ? '2026-12-20T10:00:00.000000Z'
        : null,
    'delivery_address': 'Central District',
    'approved_at': status == 'sent' || status == 'received'
        ? '2026-12-06T10:00:00.000000Z'
        : null,
    'returned_at': status == 'returned' ? '2026-12-20T10:00:00.000000Z' : null,
    'created_at': '2026-12-05T10:00:00.000000Z',
    'order_items': [
      {
        'id': id + 10,
        'book_id': 7,
        'quantity': 2,
        'item_price': '3.25',
        'book': {
          'id': 7,
          'title_en': 'The Library',
          'title_ar': 'المكتبة',
          'image_url': null,
        },
      },
    ],
  };
}

class _OrdersAdapter implements HttpClientAdapter {
  final Map<int, Map<String, dynamic>> orders = {};
  final List<String> requestedPaths = [];
  final List<Map<String, dynamic>> requestedParameters = [];
  bool failSendWithInsufficientStock = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedPaths.add(options.uri.path);
    if (options.method == 'GET') {
      if (options.uri.path.endsWith('/admin/dashboard')) {
        return _jsonResponse({
          'currently_borrowed_books': 16,
          'borrowed_books': {'this_month': 16, 'last_month': 8},
          'top_borrowed_books_this_month': [
            {
              'id': 6,
              'title_en': 'Operating System Concepts',
              'title_ar': 'مفاهيم أنظمة التشغيل',
              'total_borrowed': 2,
            },
          ],
        });
      }
      requestedParameters.add(
        Map<String, dynamic>.from(options.queryParameters),
      );
      final pageOrders =
          orders.values
              .where(
                (order) =>
                    options.queryParameters['status'] == null ||
                    order['status'] == options.queryParameters['status'],
              )
              .toList()
            ..sort(
              (first, second) => (first['id'] as int) - (second['id'] as int),
            );
      return _jsonResponse({
        'current_page': 1,
        'data': pageOrders,
        'last_page': options.queryParameters['status'] == null ? 2 : 1,
        'total': pageOrders.length,
      });
    }

    final pathSegments = options.uri.path.split('/');
    final orderId = int.parse(pathSegments[pathSegments.length - 2]);
    final action = pathSegments.last;
    if (action == 'send' && failSendWithInsufficientStock) {
      return ResponseBody.fromString(
        jsonEncode({
          'message': 'The given data was invalid.',
          'errors': {
            'items': [
              'Not enough available copies for book: The Pragmatic Programmer',
            ],
          },
        }),
        422,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }
    final status = switch (action) {
      'send' => 'sent',
      'receive' => 'received',
      'return' => 'returned',
      'cancel' => 'canceled',
      _ => throw StateError('Unexpected order action: $action'),
    };
    orders[orderId] = _orderJson(orderId, status);
    return _jsonResponse(orders[orderId]!);
  }

  ResponseBody _jsonResponse(Object data) {
    return ResponseBody.fromString(
      jsonEncode(data),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MemorySecureStorage implements SecureStorageService {
  @override
  Future<void> clearToken() async {}

  @override
  Future<String?> readToken() async => 'admin-token';

  @override
  Future<void> saveToken(String token) async {}
}
