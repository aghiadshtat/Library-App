import 'package:frontend_admin/models/Book.dart';

class BookCategory {
  const BookCategory({
    required this.id,
    required this.nameEn,
    required this.nameAr,
  });

  final int id;
  final String nameEn;
  final String nameAr;
  factory BookCategory.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
    if (id == null) {
      throw const FormatException('Category ID is invalid.');
    }

    final nameEn = json['name_en'];
    final nameAr = json['name_ar'];
    if (nameEn is! String || nameAr is! String ) {
      throw const FormatException('Category names are invalid.');
    }

    return BookCategory(id: id, nameEn: nameEn, nameAr: nameAr);
  }
}
