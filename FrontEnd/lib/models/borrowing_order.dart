
class BorrowingOrdersPage {
  const BorrowingOrdersPage({
    required this.orders,
    required this.currentPage,
    required this.lastPage,
  });

  final List<BorrowingOrder> orders;
  final int currentPage;
  final int lastPage;

  factory BorrowingOrdersPage.fromJson(
    Map<String, dynamic> json, {
    required int page,
  }) {
    final orderData = json['data'] as List<dynamic>? ?? [];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};

    return BorrowingOrdersPage(
      orders: orderData
          .map(
            (order) => BorrowingOrder.fromJson(
              order as Map<String, dynamic>,
            ),
          )
          .toList(),
      currentPage: meta['current_page'] as int? ?? page,
      lastPage: meta['last_page'] as int? ?? page,
    );
  }
}

class BorrowingOrder {
  const BorrowingOrder({
    required this.id,
    required this.status,
    required this.totalPrice,
    required this.paidAmount,
    required this.remainingAmount,
    required this.paymentStatus,
    required this.createdAt,
    required this.dueDate,
    required this.approvedAt,
    required this.returnedAt,
    required this.items,
  });

  final int id;
  final String status;
  final double totalPrice;

  final double paidAmount;
  final double remainingAmount;
  final String paymentStatus;

  final DateTime? createdAt;
  final DateTime? dueDate;
  final DateTime? approvedAt;
  final DateTime? returnedAt;
  final List<OrderItem> items;

  factory BorrowingOrder.fromJson(Map<String, dynamic> json) {
    final itemData =
        json['items'] as List<dynamic>? ??
        json['order_items'] as List<dynamic>? ??
        [];

    final totalPrice = double.parse(
      (json['total_price'] ?? 0).toString(),
    );

    final paidAmount = double.parse(
      (json['paid_amount'] ?? 0).toString(),
    );

    final remainingAmount = double.parse(
      (json['remaining_amount'] ?? (totalPrice - paidAmount)).toString(),
    );

    return BorrowingOrder(
      id: json['id'] as int,
      status: json['status'] as String? ?? '',
      totalPrice: totalPrice,
      paidAmount: paidAmount,
      remainingAmount: remainingAmount,
      paymentStatus: json['payment_status'] as String? ?? 'unpaid',
      createdAt: _parseDate(json['created_at']),
      dueDate: _parseDate(json['due_date']),
      approvedAt: _parseDate(json['approved_at']),
      returnedAt: _parseDate(json['returned_at']),
      items: itemData
          .map(
            (item) => OrderItem.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

class OrderItem {
  const OrderItem({
    required this.bookTitle,
    required this.quantity,
    required this.itemPrice,
  });

  final String? bookTitle;
  final int quantity;
  final double itemPrice;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final book = json['book'] as Map<String, dynamic>?;

    return OrderItem(
      bookTitle: book?['title_en'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      itemPrice: double.parse(
        (json['item_price'] ?? 0).toString(),
      ),
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value == null) {
    return null;
  }

  return DateTime.parse(value.toString()).toLocal();
}
