
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.rentalFee,
    required this.availableCopies,
    this.categoryId,
    this.description = '',
    this.totalCopies,
    this.imageUrl,
    this.isFavorited = false,
  });

  final int id;
  final String title;
  final String author;
  final int? categoryId;
  final String description;
  final double rentalFee;
  final int? totalCopies;
  final int availableCopies;
  final String? imageUrl;
  final bool isFavorited;

  factory Book.fromJson(
    Map<String, dynamic> json, {
    int? categoryId,
  }) {
    return Book(
      id: json['id'],
      title: json['title_en'] ?? '',
      author: json['author'] ?? '',
      categoryId: categoryId ?? json['category_id'],
      description: json['description_en'] ?? '',
      rentalFee: double.parse(json['rent_price'].toString()),
      totalCopies: json['total_copies'],
      availableCopies: (json['available_copies'] as num).toInt(),
      imageUrl: json['image_url'],
      isFavorited: json['is_favorited'] == true,
    );
  }
}

class BookCategory {
  const BookCategory({
    required this.id,
    required this.name,
    this.books = const [],
  });

  final int id;
  final String name;
  final List<Book> books;

  factory BookCategory.fromJson(Map<String, dynamic> json) {
    final categoryId = json['id'] as int;

    return BookCategory(
      id: categoryId,
      name: json['name_en'] ?? '',
      books: (json['books'] as List? ?? [])
          .map(
            (book) => Book.fromJson(
              book as Map<String, dynamic>,
              categoryId: categoryId,
            ),
          )
          .toList(),
    );
  }
}
