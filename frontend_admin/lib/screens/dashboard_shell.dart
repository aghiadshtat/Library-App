import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../models/Book.dart';
import '../providers/auth_provider.dart';
import '../providers/books_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/users_provider.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/dashboard_sidebar.dart';
import '../widgets/dashboard_top_bar.dart';
import 'book_form_screen.dart';
import 'borrow_requests_screen.dart';
import 'books_screen.dart';
import 'users_screen.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  DashboardPage _selectedPage = DashboardPage.booksCatalog;
  Book? _selectedBook;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _selectPage(DashboardPage page) {
    _searchDebounce?.cancel();
    setState(() {
      _selectedPage = page;
      if (page != DashboardPage.bookForm) {
        _selectedBook = null;
      }
    });
    if (page == DashboardPage.booksCatalog) {
      context.read<BooksProvider>().searchBooks(_searchController.text);
    } else if (page == DashboardPage.usersAndWallets) {
      context.read<UsersProvider>().searchUsers(_searchController.text);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        if (_selectedPage == DashboardPage.booksCatalog) {
          context.read<BooksProvider>().searchBooks(value);
        } else if (_selectedPage == DashboardPage.usersAndWallets) {
          context.read<UsersProvider>().searchUsers(value);
        }
      }
    });
  }

  void _openBookForm(Book? book) {
    setState(() {
      _selectedBook = book;
      _selectedPage = DashboardPage.bookForm;
    });
  }

  void _onBookSaved() {
    _searchDebounce?.cancel();
    _searchController.clear();
    context.read<BooksProvider>().refresh();
    _selectPage(DashboardPage.booksCatalog);
  }

  Future<void> _confirmBookDeletion(Book book) async {
    if (context.read<BooksProvider>().isDeletingBook) {
      return;
    }

    final localizations = S.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final bookTitle = isArabic ? book.titleAr : book.titleEn;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.deleteBookTitle),
        content: Text(localizations.deleteBookConfirmation(bookTitle)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(localizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(localizations.deleteBookAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final provider = context.read<BooksProvider>();
    final deleted = await provider.deleteBook(book.id);
    if (!mounted) {
      return;
    }

    final message = deleted
        ? S.of(context).bookDeleted
        : _deleteErrorMessage(S.of(context), provider.deleteError);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _deleteErrorMessage(S localizations, AppException? error) {
    if (error == null) {
      return localizations.bookDeleteFailed;
    }

    return switch (error.type) {
      AppExceptionType.conflict => localizations.bookDeleteHasBorrowedCopies,
      AppExceptionType.unauthorized ||
      AppExceptionType.sessionExpired => localizations.sessionExpired,
      AppExceptionType.forbidden => localizations.adminAccessDenied,
      AppExceptionType.network => localizations.networkError,
      AppExceptionType.timeout => localizations.timeoutError,
      AppExceptionType.server => localizations.serverError,
      AppExceptionType.validation ||
      AppExceptionType.unknown => localizations.bookDeleteFailed,
    };
  }

  Future<void> _logout() async {
    try {
      await context.read<AuthProvider>().logout();
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(S.of(context), error))),
      );
    }
  }

  Widget _buildPage() {
    final localizations = S.of(context);

    return switch (_selectedPage) {
      DashboardPage.booksCatalog => BooksCatalogScreen(
        onAddBook: () => _openBookForm(null),
        onEditBook: _openBookForm,
        onDeleteBook: _confirmBookDeletion,
      ),

      DashboardPage.bookForm => BookFormScreen(
        book: _selectedBook,
        onBookSaved: _onBookSaved,
        onCancel: () => _selectPage(DashboardPage.booksCatalog),
      ),
      DashboardPage.borrowRequests => const BorrowRequestsScreen(),
      DashboardPage.activityReport => DashboardPlaceholderScreen(
        title: localizations.userActivityReport,
        message: localizations.pageAddedLater,
        icon: Icons.insights_outlined,
      ),
      DashboardPage.usersAndWallets => const UsersScreen(),
      DashboardPage.notifications => DashboardPlaceholderScreen(
        title: localizations.notifications,
        message: localizations.notificationsAddedLater,
        icon: Icons.notifications_outlined,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;

    return Scaffold(
      body: Row(
        children: [
          DashboardSidebar(
            selectedPage: _selectedPage,
            compact: compact,
            onPageSelected: _selectPage,
            onToggleLanguage: context.read<LocaleProvider>().toggle,
            onLogout: _logout,
          ),
          Expanded(
            child: Column(
              children: [
                DashboardTopBar(
                  searchController: _searchController,
                  onSearchChanged: _onSearchChanged,
                  searchHint: _selectedPage == DashboardPage.usersAndWallets
                      ? S.of(context).searchUsers
                      : S.of(context).searchBooks,
                  onNotificationsPressed: () {
                    _selectPage(DashboardPage.notifications);
                  },
                ),
                Expanded(child: _buildPage()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
