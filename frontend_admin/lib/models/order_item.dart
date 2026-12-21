class OrderItem {
  const OrderItem({
    required this.id,
    required this.bookId,
    required this.quantity,
    required this.itemPrice,
    this.bookTitleEn,
    this.bookTitleAr,
    this.imageUrl,
  });

  final int id;
  final int bookId;
  final int quantity;
  final double itemPrice;
  final String? bookTitleEn;
  final String? bookTitleAr;
  final String? imageUrl;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final rawBook = json['book'];
    if (rawBook != null && rawBook is! Map) {
      throw const FormatException('Order item book is invalid.');
    }
    final book = rawBook == null ? null : Map<String, dynamic>.from(rawBook);

    return OrderItem(
      id: _readOrderItemInteger(json['id'], 'id'),
      bookId: _readOrderItemInteger(json['book_id'], 'book_id'),
      quantity: _readOrderItemInteger(json['quantity'], 'quantity'),
      itemPrice: _readOrderItemNumber(json['item_price'], 'item_price'),
      bookTitleEn: _readOptionalOrderItemText(book?['title_en'], 'title_en'),
      bookTitleAr: _readOptionalOrderItemText(book?['title_ar'], 'title_ar'),
      imageUrl: _readOptionalOrderItemText(book?['image_url'], 'image_url'),
    );
  }
}

int _readOrderItemInteger(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }

  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Order item $fieldName is invalid.');
  }
  return parsed;
}

double _readOrderItemNumber(Object? value, String fieldName) {
  if (value is num) {
    return value.toDouble();
  }

  final parsed = double.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Order item $fieldName is invalid.');
  }
  return parsed;
}

String? _readOptionalOrderItemText(Object? value, String fieldName) {
  if (value == null) {
    return null;
  }
  if (value is! String) {
    throw FormatException('Order item $fieldName is invalid.');
  }
  return value;
}
