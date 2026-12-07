class BorrowingOrdersPage {
  const BorrowingOrdersPage({
    required this.orders,
    required this.currentPage,
    required this.lastPage,
  });

  final List<BorrowingOrder> orders;
  final int currentPage;
  final int lastPage;
  // factory is a constructor it return an instance from the clase BorrowingOrdersPage 
  factory BorrowingOrdersPage.fromJson(
    Map<String, dynamic> json, {
    required int page,
  }) {
    final orderData = json['data'] as List<dynamic>;

    return BorrowingOrdersPage(
      orders: orderData
          .map(
            (order) => BorrowingOrder.fromJson(order as Map<String, dynamic>),
          )
          .toList(),
      currentPage: json['current_page'] as int? ?? page,
      lastPage: json['last_page'] as int? ?? page,
    );
  }
}

class BorrowingOrder {
  const BorrowingOrder({
    required this.id,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
    required this.dueDate,
    required this.approvedAt,
    required this.returnedAt,
    required this.items,
  });

  final int id;
  final String status;
  final double totalPrice;
  final DateTime? createdAt;
  final DateTime? dueDate;
  final DateTime? approvedAt;
  final DateTime? returnedAt;
  final List<OrderItem> items;

  factory BorrowingOrder.fromJson(Map<String, dynamic> json) {
    final itemData = json['order_items'] as List<dynamic>? ?? [];

    return BorrowingOrder(
      id: json['id'] as int,
      status: json['status'] as String,
      totalPrice: double.parse(json['total_price'].toString()),
      createdAt: _parseDate(json['created_at']),
      dueDate: _parseDate(json['due_date']),
      approvedAt: _parseDate(json['approved_at']),
      returnedAt: _parseDate(json['returned_at']),
      items: itemData.map(
            (item) => OrderItem.fromJson(item as Map<String, dynamic>),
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
      quantity: json['quantity'] as int,
      itemPrice: double.parse(json['item_price'].toString()),
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value == null) {
    return null;
  }

  return DateTime.parse(value.toString()).toLocal();
}
