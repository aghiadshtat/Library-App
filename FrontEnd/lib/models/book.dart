class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.categoryId,
    required this.description,
    required this.rentalFee,
    required this.totalCopies,
    required this.availableCopies,
  });

  final int id;
  final String title;
  final String author;
  final int categoryId;
  final String description;
  final double rentalFee;
  final int totalCopies;
  final int availableCopies;
}

class BookCategory {
  const BookCategory({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;
}
