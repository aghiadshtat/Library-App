import 'order_item.dart';
import 'order_status.dart';

class Order {
  const Order({
    required this.id,
    required this.userId,
    this.userName,
    this.userPhone,
    required this.status,
    required this.totalPrice,
    required this.borrowDays,
    required this.deliveryAddress,
    required this.createdAt,
    required this.items,
    this.dueDate,
    this.approvedAt,
    this.returnedAt,
    this.paidAmount,
    this.remainingAmount,
    this.paymentStatus,
  });

  final int id;
  final int userId;
  final String? userName; // غير موجودة من الباك
  final String? userPhone;// غير موجودة من الباك
  final OrderStatus status;
  final double totalPrice;
  final double? paidAmount;
  final double? remainingAmount;
  final String? paymentStatus;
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
    double? paidAmount,
    double? remainingAmount,
    String? paymentStatus,
  }) {
    return Order(
     id: id,
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      status: status ?? this.status,
      totalPrice: totalPrice,
      paidAmount: paidAmount ?? this.paidAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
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
    // اوبجيكت المستخدم غير موجود من الباك بالتعديل الاخير 
    // if (rawUser is! Map) {
    //   throw const FormatException('Order user is invalid.');
    // }
    // final user = Map<String, dynamic>.from(rawUser);
    final user = rawUser is Map ? Map<String, dynamic>.from(rawUser) : null;

    final rawItems = json['items'] ?? json['orderItems'] ?? json['order_items'];
    if (rawItems is! List) {
      throw const FormatException('Order items are invalid.');
    }

    return Order(
      id: _readOrderInteger(json['id'], 'id'),
      userId: _readOrderInteger(json['user_id'], 'user_id'),
      userName: user != null ? _readNullableOrderText(user['name'], 'user.name') : null,
      userPhone: user != null ? _readNullableOrderText(user['phone'], 'user.phone') : null,
      status: OrderStatus.fromString(json['status']?.toString() ?? ''),
      totalPrice: _readOrderNumber(json['total_price'], 'total_price'),
      paidAmount: _readNullableOrderNumber(json['paid_amount'], 'paid_amount'),
      remainingAmount: _readNullableOrderNumber(json['remaining_amount'], 'remaining_amount'),
      paymentStatus:  _readNullableOrderText(json['payment_status'], 'payment_status'),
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

double? _readNullableOrderNumber(Object? value, String fieldName) {
  if (value == null) return null;
  return _readOrderNumber(value, fieldName);
}


String _readOrderText(Object? value, String fieldName) {
  if (value is! String) {
    throw FormatException('Order $fieldName is invalid.');
  }
  return value;
}

String? _readNullableOrderText(Object? value, String fieldName) {
  if (value == null) return null;
  return _readOrderText(value, fieldName);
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
