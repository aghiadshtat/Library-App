import 'Book.dart';

class BooksPage {
  const BooksPage({
    required this.books,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<Book> books;
  final int currentPage;
  final int lastPage;
  final int total;

  factory BooksPage.fromJson(Map<String, dynamic> json) {
    final rawBooks = json['data'];
    final rawMeta = json['meta'];
    if (rawBooks is! List) {
      throw const FormatException('Books page response is invalid.');
    }

    final books = rawBooks.map((item) {
      if (item is! Map) {
        throw const FormatException('Book entry is invalid.');
      }
      return Book.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    if (rawMeta == null) {
      return BooksPage(
        books: books,
        currentPage: 1,
        lastPage: 1,
        total: books.length,
      );
    }
    if (rawMeta is! Map) {
      throw const FormatException('Books page metadata is invalid.');
    }

    final meta = Map<String, dynamic>.from(rawMeta);
    return BooksPage(
      books: books,
      currentPage: _readInteger(meta['current_page'], 'current_page'),
      lastPage: _readInteger(meta['last_page'], 'last_page'),
      total: _readInteger(meta['total'], 'total'),
    );
  }
}

int _readInteger(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }

  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Books page $fieldName is invalid.');
  }
  return parsed;
}
