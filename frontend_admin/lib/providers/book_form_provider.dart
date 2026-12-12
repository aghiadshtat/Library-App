import 'package:flutter/foundation.dart';

import '../models/app_exception.dart';
import '../models/book_category.dart';
import '../models/new_book.dart';
import '../services/books_service.dart';

class BookFormProvider extends ChangeNotifier {
  BookFormProvider(this._booksService);

  final BooksService _booksService;
  List<BookCategory> _categories = [];
  bool _isLoadingCategories = false;
  bool _categoriesLoaded = false;
  bool _isSubmitting = false;
  AppException? _categoriesError;
  AppException? _submitError;

  List<BookCategory> get categories => List.unmodifiable(_categories);
  bool get isLoadingCategories => _isLoadingCategories;
  bool get isSubmitting => _isSubmitting;
  AppException? get categoriesError => _categoriesError;
  AppException? get submitError => _submitError;

  Future<void> loadCategories() async {
    if (_isLoadingCategories || _categoriesLoaded) {
      return;
    }

    _isLoadingCategories = true;
    _categoriesError = null;
    notifyListeners();

    try {
      _categories = await _booksService.getCategories();
      _categoriesLoaded = true;
    } on AppException catch (error) {
      _categoriesError = error;
    } catch (error) {
      _categoriesError = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
    }

    _isLoadingCategories = false;
    notifyListeners();
  }

  Future<bool> createBook(NewBook book) async {
    if (_isSubmitting) {
      return false;
    }

    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    var created = false;
    try {
      await _booksService.createBook(book);
      created = true;
    } on AppException catch (error) {
      _submitError = error;
    } catch (error) {
      _submitError = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
    }

    _isSubmitting = false;
    notifyListeners();
    return created;
  }
}
