import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../models/Book.dart';
import '../providers/auth_provider.dart';
import '../providers/books_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/dashboard_sidebar.dart';
import '../widgets/dashboard_top_bar.dart';
import 'book_form_screen.dart';
import 'books_screen.dart';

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
    }
  }

  void _onSearchChanged(String value) {
    if (_selectedPage != DashboardPage.booksCatalog) {
      return;
    }

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        context.read<BooksProvider>().searchBooks(value);
      }
    });
  }

  void _openBookForm(Book? book) {
    setState(() {
      _selectedBook = book;
      _selectedPage = DashboardPage.bookForm;
    });
  }

  void _onBookCreated() {
    _searchDebounce?.cancel();
    _searchController.clear();
    context.read<BooksProvider>().refresh();
    _selectPage(DashboardPage.booksCatalog);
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
      ),
      DashboardPage.bookForm => BookFormScreen(
        book: _selectedBook,
        onBookCreated: _onBookCreated,
        onCancel: () => _selectPage(DashboardPage.booksCatalog),
      ),
      DashboardPage.borrowRequests => DashboardPlaceholderScreen(
        title: localizations.borrowRequests,
        message: localizations.pageAddedLater,
        icon: Icons.assignment_outlined,
      ),
      DashboardPage.activityReport => DashboardPlaceholderScreen(
        title: localizations.userActivityReport,
        message: localizations.pageAddedLater,
        icon: Icons.insights_outlined,
      ),
      DashboardPage.usersAndWallets => DashboardPlaceholderScreen(
        title: localizations.usersAndWallets,
        message: localizations.pageAddedLater,
        icon: Icons.people_outline,
      ),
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
