import 'package:flutter/foundation.dart';

import '../models/app_exception.dart';
import '../models/book_details.dart';
import '../models/book_category.dart';
import '../models/book_update.dart';
import '../models/new_book.dart';
import '../services/books_service.dart';

class BookFormProvider extends ChangeNotifier {
  BookFormProvider(this._booksService);

  final BooksService _booksService;
  List<BookCategory> _categories = [];
  bool _isLoadingCategories = false;
  bool _isLoadingBookDetails = false;
  bool _categoriesLoaded = false;
  bool _isSubmitting = false;
  int _bookDetailsRequestGeneration = 0;
  AppException? _categoriesError;
  AppException? _bookDetailsError;
  AppException? _submitError;
  BookDetails? _bookDetails;

  List<BookCategory> get categories => List.unmodifiable(_categories);
  bool get isLoadingCategories => _isLoadingCategories;
  bool get isLoadingBookDetails => _isLoadingBookDetails;
  bool get isSubmitting => _isSubmitting;
  AppException? get categoriesError => _categoriesError;
  AppException? get bookDetailsError => _bookDetailsError;
  AppException? get submitError => _submitError;
  BookDetails? get bookDetails => _bookDetails;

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

  Future<void> loadBookDetails(int id) async {
    final requestGeneration = ++_bookDetailsRequestGeneration;
    _isLoadingBookDetails = true;
    _bookDetails = null;
    _bookDetailsError = null;
    notifyListeners();

    try {
      final details = await _booksService.getBookDetails(id);
      if (requestGeneration == _bookDetailsRequestGeneration) {
        _bookDetails = details;
      }
    } on AppException catch (error) {
      if (requestGeneration == _bookDetailsRequestGeneration) {
        _bookDetailsError = error;
      }
    } catch (error) {
      if (requestGeneration == _bookDetailsRequestGeneration) {
        _bookDetailsError = AppException(
          type: AppExceptionType.unknown,
          message: error.toString(),
        );
      }
    }

    if (requestGeneration == _bookDetailsRequestGeneration) {
      _isLoadingBookDetails = false;
      notifyListeners();
    }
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

  Future<bool> updateBook(int id, BookUpdate book) async {
    if (_isSubmitting) {
      return false;
    }

    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    var updated = false;
    try {
      await _booksService.updateBook(id, book);
      updated = true;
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
    return updated;
  }
}
