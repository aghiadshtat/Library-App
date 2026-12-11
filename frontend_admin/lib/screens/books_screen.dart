import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../generated/l10n.dart';
import '../models/app_exception.dart';
import '../models/Book.dart';
import '../providers/books_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/admin_book_card.dart';

class BooksCatalogScreen extends StatefulWidget {
  const BooksCatalogScreen({
    required this.searchQuery,
    required this.onAddBook,
    required this.onEditBook,
    super.key,
  });

  final String searchQuery;
  final VoidCallback onAddBook;
  final ValueChanged<Book> onEditBook;

  @override
  State<BooksCatalogScreen> createState() => _BooksCatalogScreenState();
}

class _BooksCatalogScreenState extends State<BooksCatalogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BooksProvider>().loadPage(1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Consumer<BooksProvider>(
      builder: (context, provider, _) {
        //هي مشان اذا صار وراح من قاعدة البيانات كتب فرح يصير عدد الباجينيت اقل فلهيك بدنا نعالج المشكلة (مو ضرورية بس صارت معي)
        if (!provider.isLoading &&
        provider.lastPage > 0 &&
        provider.currentPage > provider.lastPage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          provider.loadPage(provider.lastPage);
        }
      });
    }

        final filteredBooks = _filterBooks(provider.books, widget.searchQuery);

        return LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 760;

            return Padding(
              padding: EdgeInsets.all(compact ? 16 : 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CatalogHeader(
                    totalBooks: provider.total,
                    compact: constraints.maxWidth < 480,
                    onAddBook: widget.onAddBook,
                  ),
                  const SizedBox(height: 20),
                  //حدوث خطأ خلال تحديث البيانات  بشرط وجود كتب محملة مسبقاً مشان يخليها
                  if (provider.error != null && provider.books.isNotEmpty)
                    _BooksErrorBanner(
                      message: _errorMessage(localizations, provider.error!),
                      onRetry: provider.retry,
                    ),
                  //pagination عرض شريط التقدم أثناء تحميل الكتب عند الانتقال عبر 
                  if (provider.isLoading && provider.books.isNotEmpty)
                    const LinearProgressIndicator(),

                  // loading حالة تحميل الكتب أو حالة عدم وجود كتب محملة مسبقاً  
                  if ((provider.isLoading ||
                          provider.status == BooksStatus.idle) &&
                      provider.books.isEmpty)
                    Expanded(
                      child: _LoadingBooks(message: localizations.loadingBooks),
                    )
                  //انتهت محاولة الجلب بفشل (status == error) ولم يكن هناك أي كتب محمّلة مسبقاً
                  else if (provider.books.isEmpty &&
                      provider.status == BooksStatus.error)
                    Expanded(
                      child: _BooksErrorView(
                        message: _errorMessage(localizations, provider.error!),
                        retryLabel: localizations.retry,
                        onRetry: provider.retry,
                      ),
                    )
                  // لحد الان هي مخطط حذفها لان الاتصال مع الباك
                  else if (filteredBooks.isEmpty)
                    Expanded(
                      child: Center(
                        child: Text(
                          provider.books.isEmpty
                              ? localizations.emptyBooks
                              : localizations.noBooksMatchSearch,
                        ),
                      ),
                    )
                  //  عرض الكتب بشرط عدم تحقق ماسبق من الشروط
                  else
                    Expanded(
                      child: GridView.builder(
                        itemCount: filteredBooks.length,
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 320,
                              mainAxisExtent: 380,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                            ),
                        itemBuilder: (context, index) {
                          final book = filteredBooks[index];
                          return AdminBookCard(
                            book: book,
                            onTap: () => widget.onEditBook(book),
                          );
                        },
                      ),
                    ),
                  if (provider.status == BooksStatus.loaded ||
                      provider.status == BooksStatus.error)
                    _BooksPagination(provider: provider),
                ],
              ),
            );
          },
        );
      },
    );
  }

  List<Book> _filterBooks(List<Book> books, String searchQuery) {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return books;
    }

    return books.where((book) {
      return book.titleEn.toLowerCase().contains(query) ||
          book.titleAr.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);
    }).toList();
  }

  String _errorMessage(S localizations, AppException error) {
    return switch (error.type) {
      AppExceptionType.unauthorized ||
      AppExceptionType.sessionExpired => localizations.sessionExpired,
      AppExceptionType.forbidden => localizations.adminAccessDenied,
      AppExceptionType.network => localizations.networkError,
      AppExceptionType.timeout => localizations.timeoutError,
      AppExceptionType.server => localizations.serverError,
      AppExceptionType.validation ||
      AppExceptionType.unknown => localizations.booksLoadFailed,
    };
  }
}

class _CatalogHeader extends StatelessWidget {
  const _CatalogHeader({
    required this.totalBooks,
    required this.compact,
    required this.onAddBook,
  });

  final int totalBooks;
  final bool compact;
  final VoidCallback onAddBook;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.catalogManagement,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          localizations.totalBooks(totalBooks),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );

    final addButton = compact
        ? IconButton.filled(
            tooltip: localizations.addNewBook,
            onPressed: onAddBook,
            icon: const Icon(Icons.add),
          )
        : FilledButton.icon(
            onPressed: onAddBook,
            icon: const Icon(Icons.add),
            label: Text(localizations.addNewBook),
          );

    return Row(
      children: [
        Expanded(child: heading),
        const SizedBox(width: 12),
        addButton,
      ],
    );
  }
}

class _LoadingBooks extends StatelessWidget {
  const _LoadingBooks({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }
}

class _BooksErrorBanner extends StatelessWidget {
  const _BooksErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Card(
      color: AppColors.error.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(child: Text(message)),
            TextButton(onPressed: onRetry, child: Text(localizations.retry)),
          ],
        ),
      ),
    );
  }
}

class _BooksErrorView extends StatelessWidget {
  const _BooksErrorView({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 40),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}

class _BooksPagination extends StatelessWidget {
  const _BooksPagination({required this.provider});

  final BooksProvider provider;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            localizations.pageIndicator(
              provider.currentPage,
              provider.lastPage,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: localizations.previousPage,
            onPressed: provider.isLoading || provider.currentPage <= 1
                ? null
                : () => provider.loadPage(provider.currentPage - 1),
            icon: const Icon(Icons.arrow_back),
          ),
          IconButton(
            tooltip: localizations.nextPage,
            onPressed:
                provider.isLoading || provider.currentPage >= provider.lastPage
                ? null
                : () => provider.loadPage(provider.currentPage + 1),
            icon: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
    );
  }
}
