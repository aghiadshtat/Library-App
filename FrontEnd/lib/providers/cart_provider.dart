import 'package:flutter/foundation.dart';

import '../models/book.dart';

class CartProvider extends ChangeNotifier {
  // Book ID -> Quantity
  final Map<int, int> _quantities = {};

  // Book ID -> Book details
  final Map<int, Book> _books = {};

  Map<int, int> get quantities => Map.unmodifiable(_quantities);

  List<Book> get books => List.unmodifiable(_books.values);

  int get itemCount =>
      _quantities.values.fold(0, (total, quantity) => total + quantity);

  bool get isEmpty => _quantities.isEmpty;

  int quantityOf(int bookId) => _quantities[bookId] ?? 0;

  void addBook(Book book) {
    final currentQuantity = quantityOf(book.id);

    if (currentQuantity >= book.availableCopies) return;

    _books[book.id] = book;
    _quantities[book.id] = currentQuantity + 1;

    notifyListeners();
  }

  void updateQuantity(int bookId, int quantity) {
    if (quantity <= 0) {
      _quantities.remove(bookId);
      _books.remove(bookId);
    } else {
      final book = _books[bookId];

      if (book == null || quantity > book.availableCopies) return;

      _quantities[bookId] = quantity;
    }

    notifyListeners();
  }

  void clearCart() {
    if (_quantities.isEmpty) return;

    _quantities.clear();
    _books.clear();

    notifyListeners();
  }
}
