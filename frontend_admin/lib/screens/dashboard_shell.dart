import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../models/Book.dart';
import '../models/auth_user.dart';
import '../providers/auth_provider.dart';
import '../providers/books_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/notifications_provider.dart';
import '../providers/users_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/dashboard_sidebar.dart';
import '../widgets/dashboard_top_bar.dart';
import 'book_form_screen.dart';
import 'borrow_requests_screen.dart';
import 'books_screen.dart';
import 'users_screen.dart';
import 'user_activity_report_screen.dart';
import 'notifications_screen.dart';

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
  AuthUser? _selectedReportUser;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _selectPage(DashboardPage page) {
    _searchDebounce?.cancel();
    setState(() {
      if (_selectedPage == DashboardPage.activityReport &&
          page != DashboardPage.activityReport) {
        _selectedReportUser = null;
      }
      _selectedPage = page;
      if (page == DashboardPage.activityReport) {
        _searchController.clear();
      }
      if (page != DashboardPage.bookForm) {
        _selectedBook = null;
      }
    });
    if (page == DashboardPage.booksCatalog) {
      context.read<BooksProvider>().searchBooks(_searchController.text);
    } else if (page == DashboardPage.usersAndWallets) {
       context.read<UsersProvider>().searchUsers(
        _searchController.text,
        forceRefresh: true,
      );  }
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

  Future<void> _openReportUserSearch() async {
    final user = await showDialog<AuthUser>(
      context: context,
      builder: (_) => const _ReportUserSearchDialog(),
    );
    if (user == null || !mounted) {
      return;
    }
    setState(() => _selectedReportUser = user);
  }

  void _openUserActivity(AuthUser user) {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _selectedReportUser = user;
      _selectedPage = DashboardPage.activityReport;
      _selectedBook = null;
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
      DashboardPage.activityReport => UserActivityReportScreen(
        selectedUser: _selectedReportUser,
      ),
      DashboardPage.usersAndWallets => UsersScreen(
        onUserSelected: _openUserActivity,
      ),
      DashboardPage.notifications => NotificationsScreen(
        onOpenBorrowRequests: () {
          _selectPage(DashboardPage.borrowRequests);
        },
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
                  unreadNotificationsCount: context
                      .watch<NotificationsProvider>()
                      .unreadCount,
                  searchController: _searchController,
                  onSearchChanged: _onSearchChanged,
                  searchHint:
                      _selectedPage == DashboardPage.usersAndWallets ||
                          _selectedPage == DashboardPage.activityReport
                      ? S.of(context).searchUsers
                      : S.of(context).searchBooks,
                  searchReadOnly: _selectedPage == DashboardPage.activityReport,
                  onSearchTap: _selectedPage == DashboardPage.activityReport
                      ? _openReportUserSearch
                      : null,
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

class _ReportUserSearchDialog extends StatefulWidget {
  const _ReportUserSearchDialog();

  @override
  State<_ReportUserSearchDialog> createState() =>
      _ReportUserSearchDialogState();
}

class _ReportUserSearchDialogState extends State<_ReportUserSearchDialog> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<UsersProvider>().searchUsers('');
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<UsersProvider>().searchUsers(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return AlertDialog(
      title: Text(localizations.selectUser),
      content: SizedBox(
        width: 460,
        height: 480,
        child: Consumer<UsersProvider>(
          builder: (context, provider, _) {
            return Column(
              children: [
                TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: localizations.searchUsers,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: localizations.clearSearch,
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                              setState(() {});
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
                if (provider.isLoading) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(
                    color: AppColors.primary,
                    backgroundColor: AppColors.background,
                  ),
                ],
                if (provider.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _userSearchErrorMessage(
                              localizations,
                              provider.error!,
                            ),
                            style: const TextStyle(color: AppColors.error),
                          ),
                        ),
                        TextButton(
                          onPressed: provider.retry,
                          child: Text(localizations.retry),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: provider.isLoading && provider.users.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : provider.users.isEmpty
                      ? Center(
                          child: Text(
                            _searchController.text.trim().isEmpty
                                ? localizations.noUsers
                                : localizations.noUsersMatchSearch,
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.separated(
                          itemCount: provider.users.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, color: AppColors.border),
                          itemBuilder: (context, index) {
                            final user = provider.users[index];
                            return ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.primaryTransparent,
                                foregroundColor: AppColors.primaryDark,
                                child: Icon(Icons.person_outline),
                              ),
                              title: Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                user.phone,
                                textDirection: TextDirection.ltr,
                              ),
                              onTap: () => Navigator.of(context).pop(user),
                            );
                          },
                        ),
                ),
                if (provider.lastPage > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: localizations.previousPage,
                        onPressed:
                            provider.currentPage > 1 && !provider.isLoading
                            ? () => provider.loadPage(provider.currentPage - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text('${provider.currentPage} / ${provider.lastPage}'),
                      IconButton(
                        tooltip: localizations.nextPage,
                        onPressed:
                            provider.currentPage < provider.lastPage &&
                                !provider.isLoading
                            ? () => provider.loadPage(provider.currentPage + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localizations.cancel),
        ),
      ],
    );
  }
}

String _userSearchErrorMessage(S localizations, AppException error) {
  return switch (error.type) {
    AppExceptionType.unauthorized ||
    AppExceptionType.sessionExpired => localizations.sessionExpired,
    AppExceptionType.forbidden => localizations.adminAccessDenied,
    AppExceptionType.network => localizations.networkError,
    AppExceptionType.timeout => localizations.timeoutError,
    AppExceptionType.server => localizations.serverError,
    AppExceptionType.validation ||
    AppExceptionType.conflict ||
    AppExceptionType.unknown => localizations.usersLoadFailed,
  };
}
