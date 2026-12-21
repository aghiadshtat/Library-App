class BorrowingDashboardStatistics {
  const BorrowingDashboardStatistics({
    required this.currentlyBorrowedBooks,
    required this.borrowedBooksThisMonth,
    required this.topBorrowedBooksThisMonth,
  });

  final int currentlyBorrowedBooks;
  final int borrowedBooksThisMonth;
  final List<TopBorrowedBook> topBorrowedBooksThisMonth;

  factory BorrowingDashboardStatistics.fromJson(Map<String, dynamic> json) {
    final rawTopBooks = json['top_borrowed_books_this_month'];
    if (rawTopBooks is! List) {
      throw const FormatException('Dashboard top borrowed books are invalid.');
    }

    return BorrowingDashboardStatistics(
      currentlyBorrowedBooks: _readDashboardInteger(
        json['currently_borrowed_books'],
        'currently_borrowed_books',
      ),
      borrowedBooksThisMonth: _readBorrowedBooksThisMonth(json),
      topBorrowedBooksThisMonth: rawTopBooks.map((book) {
        if (book is! Map) {
          throw const FormatException(
            'Dashboard top borrowed book entry is invalid.',
          );
        }
        return TopBorrowedBook.fromJson(Map<String, dynamic>.from(book));
      }).toList(),
    );
  }
}

class TopBorrowedBook {
  const TopBorrowedBook({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.totalBorrowed,
  });

  final int id;
  final String titleEn;
  final String titleAr;
  final int totalBorrowed;

  factory TopBorrowedBook.fromJson(Map<String, dynamic> json) {
    return TopBorrowedBook(
      id: _readDashboardInteger(json['id'], 'id'),
      titleEn: _readDashboardText(json['title_en'], 'title_en'),
      titleAr: _readDashboardText(json['title_ar'], 'title_ar'),
      totalBorrowed: _readDashboardInteger(
        json['total_borrowed'],
        'total_borrowed',
      ),
    );
  }
}

int _readDashboardInteger(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }
  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Dashboard $fieldName is invalid.');
  }
  return parsed;
}

int _readBorrowedBooksThisMonth(Map<String, dynamic> json) {
  final borrowedBooks = json['borrowed_books'];
  if (borrowedBooks is! Map) {
    throw const FormatException('Dashboard borrowed_books is invalid.');
  }
  return _readDashboardInteger(
    borrowedBooks['this_month'],
    'borrowed_books.this_month',
  );
}

String _readDashboardText(Object? value, String fieldName) {
  if (value is! String) {
    throw FormatException('Dashboard $fieldName is invalid.');
  }
  return value;
}
