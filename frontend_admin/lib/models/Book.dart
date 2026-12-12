class Book {
  const Book({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.author,
    required this.rentPrice,
    required this.availableCopies,
    required this.imageUrl,
  });

  final int id;
  final String titleEn;
  final String titleAr;
  final String author;
  final double rentPrice;
  final int availableCopies;
  final String? imageUrl;

  factory Book.fromJson(Map<String, dynamic> json) {
    final id = _readInteger(json['id'], 'id');
    final rawPrice = json['rent_price'];
    final rentPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '');

    if (rentPrice == null) {
      throw const FormatException('Book rent price is invalid.');
    }

    final rawImageUrl = json['image_url'];
    if (rawImageUrl != null && rawImageUrl is! String) {
      throw const FormatException('Book image URL is invalid.');
    }

    return Book(
      id: id,
      titleEn: _readText(json['title_en'], 'title_en'),
      titleAr: _readText(json['title_ar'], 'title_ar'),
      author: _readText(json['author'], 'author'),
      rentPrice: rentPrice,
      availableCopies: _readInteger(
        json['available_copies'],
        'available_copies',
      ),
      imageUrl: rawImageUrl,
    );
  }
}

int _readInteger(Object? value, String fieldName) {
  if (value is int) {
    return value;
  }

  final parsed = int.tryParse(value?.toString() ?? '');
  if (parsed == null) {
    throw FormatException('Book $fieldName is invalid.');
  }
  return parsed;
}

String _readText(Object? value, String fieldName) {
  if (value is! String) {
    throw FormatException('Book $fieldName is invalid.');
  }
  return value;
}
