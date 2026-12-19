class BookDetails {
  const BookDetails({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.author,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.totalCopies,
    required this.rentPrice,
    required this.categoryIds,
    required this.imageUrl,
  });

  final int id;
  final String titleEn;
  final String titleAr;
  final String author;
  final String descriptionEn;
  final String descriptionAr;
  final int totalCopies;
  final double rentPrice;
  final List<int> categoryIds;
  final String? imageUrl;

  factory BookDetails.fromJson(Map<String, dynamic> json) {
    final categories = json['categories'];
    if (categories is! List) {
      throw const FormatException('Book categories are invalid.');
    }

    final rawRentPrice = json['rent_price'];
    final rentPrice = rawRentPrice is num
        ? rawRentPrice.toDouble()
        : double.tryParse(rawRentPrice?.toString() ?? '');
    if (rentPrice == null) {
      throw const FormatException('Book rent price is invalid.');
    }

    final rawImageUrl = json['image_url'];
    if (rawImageUrl != null && rawImageUrl is! String) {
      throw const FormatException('Book image URL is invalid.');
    }

    return BookDetails(
      id: _readInteger(json['id'], 'id'),
      titleEn: _readText(json['title_en'], 'title_en'),
      titleAr: _readText(json['title_ar'], 'title_ar'),
      author: _readText(json['author'], 'author'),
      descriptionEn: _readText(json['description_en'], 'description_en'),
      descriptionAr: _readText(json['description_ar'], 'description_ar'),
      totalCopies: _readInteger(json['total_copies'], 'total_copies'),
      rentPrice: rentPrice,
      categoryIds: categories.map((category) {
        if (category is! Map) {
          throw const FormatException('Book category entry is invalid.');
        }
        return _readInteger(
          Map<String, dynamic>.from(category)['id'],
          'category id',
        );
      }).toList(),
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
