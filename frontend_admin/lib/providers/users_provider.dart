import 'package:flutter/foundation.dart';

import '../models/admin_users_page.dart';
import '../models/auth_user.dart';
import '../models/app_exception.dart';
import '../services/users_service.dart';

enum UsersStatus { idle, loading, loaded, error }

class UsersProvider extends ChangeNotifier {
  UsersProvider(this._usersService);

  final UsersService _usersService;
  List<AuthUser> _users = [];
  UsersStatus _status = UsersStatus.idle;
  AppException? _error;
  AppException? _fundingError;
  String _searchQuery = '';
  int _currentPage = 1;
  int _lastPage = 1;
  int _perPage = 10;
  int _total = 0;
  String? _nextPageUrl;
  String? _prevPageUrl;
  int _requestGeneration = 0;
  int? _failedPage;
  String? _failedSearch;
  int? _fundingUserId;

  List<AuthUser> get users => List.unmodifiable(_users);
  UsersStatus get status => _status;
  AppException? get error => _error;
  AppException? get fundingError => _fundingError;
  String get searchQuery => _searchQuery;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get perPage => _perPage;
  int get total => _total;
  String? get nextPageUrl => _nextPageUrl;
  String? get prevPageUrl => _prevPageUrl;
  int? get fundingUserId => _fundingUserId;
  bool get isLoading => _status == UsersStatus.loading;

   Future<void> searchUsers(String search, {bool forceRefresh = false}) async {
    final searchTerm = search.trim();
    if (_status == UsersStatus.loaded &&
        searchTerm == _searchQuery &&
        _currentPage == 1 &&
        !forceRefresh) {
      return;
    }
    if (searchTerm != _searchQuery) {
      _users = [];
      _currentPage = 1;
      _lastPage = 1;
      _total = 0;
      _nextPageUrl = null;
      _prevPageUrl = null;
    }
    _searchQuery = searchTerm;
    await _loadPage(1, searchTerm);
  }

  Future<void> loadPage(int page) async {
    if (isLoading || page < 1 || page > _lastPage) {
      return;
    }
    if (_status == UsersStatus.loaded && page == _currentPage) {
      return;
    }
    await _loadPage(page, _searchQuery);
  }

  Future<void> retry() =>
      _loadPage(_failedPage ?? _currentPage, _failedSearch ?? _searchQuery);

  Future<bool> addFunds({required int userId, required double amount}) async {
    if (_fundingUserId != null) {
      return false;
    }

    _fundingUserId = userId;
    _fundingError = null;
    notifyListeners();
    var succeeded = false;
    try {
      final balance = await _usersService.addFunds(
        userId: userId,
        amount: amount,
      );
      _users = _users
          .map(
            (user) =>
                user.id == userId ? user.copyWith(balance: balance) : user,
          )
          .toList();
      succeeded = true;
    } on AppException catch (error) {
      _fundingError = error;
    } catch (error) {
      _fundingError = AppException(
        type: AppExceptionType.unknown,
        message: error.toString(),
      );
    }

    _fundingUserId = null;
    notifyListeners();
    return succeeded;
  }

  Future<void> _loadPage(int page, String search) async {
    final requestGeneration = ++_requestGeneration;
    _status = UsersStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _usersService.getUsers(page: page, search: search);
      if (requestGeneration != _requestGeneration) {
        return;
      }
      _applyPage(result);
      _failedPage = null;
      _failedSearch = null;
      _status = UsersStatus.loaded;
    } on AppException catch (error) {
      if (requestGeneration != _requestGeneration) {
        return;
      }
      _setLoadError(error, page, search);
    } catch (error) {
      if (requestGeneration != _requestGeneration) {
        return;
      }
      _setLoadError(
        AppException(type: AppExceptionType.unknown, message: error.toString()),
        page,
        search,
      );
    }
    notifyListeners();
  }

  void _applyPage(AdminUsersPage result) {
    _users = result.users;
    _currentPage = result.currentPage;
    _lastPage = result.lastPage;
    _perPage = result.perPage;
    _total = result.total;
    _nextPageUrl = result.nextPageUrl;
    _prevPageUrl = result.prevPageUrl;
  }

  void _setLoadError(AppException error, int page, String search) {
    _error = error;
    _failedPage = page;
    _failedSearch = search;
    _status = UsersStatus.error;
  }
}
