class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.categoryId,
    required this.description,
    required this.rentalFee,
    required this.availableCopies,
  });

  final int id;
  final String title;
  final String author;
  final String categoryId;
  final String description;
  final double rentalFee;
  final int availableCopies;
}

class BookCategory {
  const BookCategory({required this.id, required this.name});

  final String id;
  final String name;
}
