import 'order.dart';

class PaginatedOrders {
  const PaginatedOrders({
    required this.orders,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<Order> orders;
  final int currentPage;
  final int lastPage;
  final int total;

  factory PaginatedOrders.fromJson(Map<String, dynamic> json) {
    final rawOrders = json['data'];
    if (rawOrders is! List) {
      throw const FormatException('Orders page data is invalid.');
    }

    final rawMeta = json['meta'];
    final meta = rawMeta is Map ? Map<String, dynamic>.from(rawMeta) : json;

    return PaginatedOrders(
      orders: rawOrders.map((item) {
        if (item is! Map) {
          throw const FormatException('Order entry is invalid.');
        }
        return Order.fromJson(Map<String, dynamic>.from(item));
      }).toList(),
      currentPage: _readOrdersPageInteger(meta['current_page'], 'current_page'),
      lastPage: _readOrdersPageInteger(meta['last_page'], 'last_page'),
      total: _readOrdersPageInteger(meta['total'], 'total'),
    );
  }
}

int _readOrdersPageInteger(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Orders page $fieldName is invalid.');
  }
  return parsed;
}
