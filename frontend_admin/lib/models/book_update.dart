import 'dart:typed_data';

class BookUpdate {
  const BookUpdate({
    required this.titleEn,
    required this.titleAr,
    required this.author,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.copiesChange,
    required this.rentPrice,
    required this.categoryIds,
    this.imageBytes,
    this.imageName,
  });

  final String titleEn;
  final String titleAr;
  final String author;
  final String descriptionEn;
  final String descriptionAr;
  final int copiesChange;
  final double rentPrice;
  final List<int> categoryIds;
  final Uint8List? imageBytes;
  final String? imageName;

  Map<String, dynamic> toJson() => {
    'title_en': titleEn,
    'title_ar': titleAr,
    'author': author,
    'description_en': descriptionEn,
    'description_ar': descriptionAr,
    'copies_change': copiesChange,
    'rent_price': rentPrice,
    'category_ids': categoryIds,
  };
}
