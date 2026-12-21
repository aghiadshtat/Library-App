import 'order_item.dart';
import 'order_status.dart';

class Order {
  const Order({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.status,
    required this.totalPrice,
    required this.borrowDays,
    required this.deliveryAddress,
    required this.createdAt,
    required this.items,
    this.dueDate,
    this.approvedAt,
    this.returnedAt,
  });

  final int id;
  final int userId;
  final String userName;
  final String userPhone;
  final OrderStatus status;
  final double totalPrice;
  final int borrowDays;
  final DateTime? dueDate;
  final String deliveryAddress;
  final DateTime? approvedAt;
  final DateTime? returnedAt;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order copyWith({
    OrderStatus? status,
    DateTime? approvedAt,
    DateTime? dueDate,
    DateTime? returnedAt,
  }) {
    return Order(
      id: id,
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      status: status ?? this.status,
      totalPrice: totalPrice,
      borrowDays: borrowDays,
      dueDate: dueDate ?? this.dueDate,
      deliveryAddress: deliveryAddress,
      approvedAt: approvedAt ?? this.approvedAt,
      returnedAt: returnedAt ?? this.returnedAt,
      createdAt: createdAt,
      items: items,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    if (rawUser is! Map) {
      throw const FormatException('Order user is invalid.');
    }
    final user = Map<String, dynamic>.from(rawUser);
    final rawItems = json['order_items'] ?? json['orderItems'];
    if (rawItems is! List) {
      throw const FormatException('Order items are invalid.');
    }

    return Order(
      id: _readOrderInteger(json['id'], 'id'),
      userId: _readOrderInteger(json['user_id'], 'user_id'),
      userName: _readOrderText(user['name'], 'user.name'),
      userPhone: _readOrderText(user['phone'], 'user.phone'),
      status: OrderStatus.fromString(json['status']?.toString() ?? ''),
      totalPrice: _readOrderNumber(json['total_price'], 'total_price'),
      borrowDays: _readOrderInteger(json['borrow_days'], 'borrow_days'),
      dueDate: _readOrderDate(json['due_date'], 'due_date'),
      deliveryAddress: _readOrderText(
        json['delivery_address'],
        'delivery_address',
      ),
      approvedAt: _readOrderDate(json['approved_at'], 'approved_at'),
      returnedAt: _readOrderDate(json['returned_at'], 'returned_at'),
      createdAt:
          _readOrderDate(json['created_at'], 'created_at') ??
          (throw const FormatException('Order created_at is invalid.')),
      items: rawItems.map((item) {
        if (item is! Map) {
          throw const FormatException('Order item entry is invalid.');
        }
        return OrderItem.fromJson(Map<String, dynamic>.from(item));
      }).toList(),
    );
  }
}

int _readOrderInteger(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Order $fieldName is invalid.');
  }
  return parsed;
}

double _readOrderNumber(Object? value, String fieldName) {
  if (value is num) {
    return value.toDouble();
  }
  final parsed = double.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Order $fieldName is invalid.');
  }
  return parsed;
}

String _readOrderText(Object? value, String fieldName) {
  if (value is! String) {
    throw FormatException('Order $fieldName is invalid.');
  }
  return value;
}

DateTime? _readOrderDate(Object? value, String fieldName) {
  if (value == null) {
    return null;
  }
  if (value is! String) {
    throw FormatException('Order $fieldName is invalid.');
  }
  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    throw FormatException('Order $fieldName is invalid.');
  }
  return parsed;
}
