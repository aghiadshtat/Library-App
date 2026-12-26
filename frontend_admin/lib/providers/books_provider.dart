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
  AppException? _deleteError;
  bool _isDeletingBook = false;
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  int? _failedPage;
  String _searchQuery = '';
  String? _failedSearch;
  String? _requestedSearch;
  int? _requestedPage;
  int _requestGeneration = 0;

  List<Book> get books => List.unmodifiable(_books);
  BooksStatus get status => _status;
  AppException? get error => _error;
  AppException? get deleteError => _deleteError;
  bool get isDeletingBook => _isDeletingBook;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get total => _total;
  String get searchQuery => _searchQuery;
  bool get isSearchActive => _searchQuery.isNotEmpty;
  bool get hasPagination => !isSearchActive && _lastPage > 1;
  bool get isLoading => _status == BooksStatus.loading;

  Future<void> loadPage(int page) async {
    if (isLoading || page < 1 || page > _lastPage || isSearchActive) {
      return;
    }
    // if (_status == BooksStatus.loaded && page == _currentPage) {
    //   return;
    // }

    await _loadBooks(page: page, search: '');
  }

  Future<void> searchBooks(String search) async {
    final searchTerm = search.trim();
    if (isLoading && searchTerm == _requestedSearch && _requestedPage == 1) {
      return;
    }
    if (_status == BooksStatus.loaded &&
        searchTerm == _searchQuery &&
        _currentPage == 1) {
      return;
    }

    _searchQuery = searchTerm;
    await _loadBooks(page: 1, search: searchTerm);
  }

  Future<void> refresh() async {
    _searchQuery = '';
    await _loadBooks(page: 1, search: '');
  }

  Future<bool> deleteBook(int id) async {
    if (_isDeletingBook) {
      return false;
    }

    _isDeletingBook = true;
    _deleteError = null;
    notifyListeners();

    var deleted = false;
    try {
      await _booksService.deleteBook(id);
      deleted = true;
    } on AppException catch (error) {
      _deleteError = error;
    } catch (error) {
      _deleteError = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
    }

    _isDeletingBook = false;
    notifyListeners();

    if (deleted) {
      await _loadBooks(page: _currentPage, search: _searchQuery);
    }
    return deleted;
  }

  Future<void> _loadBooks({required int page, required String search}) async {
    final requestGeneration = ++_requestGeneration;
    _requestedPage = page;
    _requestedSearch = search;
    _status = BooksStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = search.isEmpty
          ? await _booksService.getBooks(page: page)
          : await _booksService.searchBooks(search: search);
      if (requestGeneration != _requestGeneration) {
        return;
      }

      _books = result.books;
      _currentPage = result.currentPage;
      _lastPage = result.lastPage;
      _total = result.total;
      _failedPage = null;
      _failedSearch = null;
      _status = BooksStatus.loaded;
    } on AppException catch (error) {
      if (requestGeneration != _requestGeneration) {
        return;
      }

      _error = error;
      _failedPage = page;
      _failedSearch = search;
      _status = BooksStatus.error;
    } catch (error) {
      if (requestGeneration != _requestGeneration) {
        return;
      }

      _error = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
      _failedPage = page;
      _failedSearch = search;
      _status = BooksStatus.error;
    }

    notifyListeners();
  }

  Future<void> retry() => _loadBooks(
    page: _failedPage ?? _currentPage,
    search: _failedSearch ?? _searchQuery,
  );
}
