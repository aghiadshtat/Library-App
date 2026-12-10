import 'package:flutter/foundation.dart';

import '../models/app_exception.dart';
import '../models/Book.dart';
import '../services/books_service.dart';

enum BooksStatus { idle, loading, loaded, error }

class BooksProvider extends ChangeNotifier {
  BooksProvider(this._booksService);

  final BooksService _booksService;
  List<Book> _books = [];
  BooksStatus _status = BooksStatus.idle;
  AppException? _error;
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  int? _failedPage;

  List<Book> get books => List.unmodifiable(_books);
  BooksStatus get status => _status;
  AppException? get error => _error;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  bool get isLoading => _status == BooksStatus.loading;

  Future<void> loadPage(int page) async {
    if (isLoading || page < 1 || page > _lastPage) {
      return;
    }
    if (_status == BooksStatus.loaded && page == _currentPage) {
      return;
    }

    _status = BooksStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _booksService.getBooks(page: page);
      _books = result.books;
      _currentPage = result.currentPage;
      _lastPage = result.lastPage;
      _total = result.total;
      _failedPage = null;
      _status = BooksStatus.loaded;
    } on AppException catch (error) {
      _error = error;
      _failedPage = page;
      _status = BooksStatus.error;
    } catch (error) {
      _error = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
      _failedPage = page;
      _status = BooksStatus.error;
    }

    notifyListeners();
  }

  Future<void> retry() => loadPage(_failedPage ?? _currentPage);
}
