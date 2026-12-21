enum OrderStatus {
  preparing,
  sent,
  received,
  returned,
  canceled;

  static OrderStatus fromString(String value) {
    return switch (value) {
      'preparing' => OrderStatus.preparing,
      'sent' => OrderStatus.sent,
      'received' => OrderStatus.received,
      'returned' => OrderStatus.returned,
      'canceled' => OrderStatus.canceled,
      _ => throw FormatException('Unknown order status: $value'),
    };
  }
}
