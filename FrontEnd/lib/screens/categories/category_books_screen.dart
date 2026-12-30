
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/book.dart';
import '../../providers/cart_provider.dart';
import '../../routing/routes.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/books/book_card.dart';
import '../../widgets/books/book_details_bottom_sheet.dart';
import '../../widgets/home/cart_bottom_sheet.dart';
import '../../widgets/home/cart_floating_action_button.dart';
import '../../widgets/main/bottom_navigation_bar.dart';
import '../checkout/checkout_screen.dart';

class CategoryBooksScreen extends StatefulWidget {
  const CategoryBooksScreen({
    required this.categoryId,
    required this.categoryName,
    super.key,
  });

  final int categoryId;
  final String categoryName;

  @override
  State<CategoryBooksScreen> createState() => _CategoryBooksScreenState();
}

class _CategoryBooksScreenState extends State<CategoryBooksScreen> {
  late Future<List<Book>> _booksFuture;

  final Set<int> _favoriteBookIds = {};

  // Search
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  List<Book> _searchResults = [];
  bool _isSearching = false;
  bool _hasSearched = false;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _loadBooks() {
    _booksFuture = context
        .read<ApiService>()
        .getBooksByCategory(widget.categoryId)
        .then((books) {
          _favoriteBookIds
            ..clear()
            ..addAll(
              books.where((book) => book.isFavorited).map((book) => book.id),
            );

          return books;
        });
  }

  // Search books inside the current category.
  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();

    final bookName = query.trim();

    if (bookName.isEmpty) {
      setState(() {
        _hasSearched = false;
        _isSearching = false;
        _searchError = null;
        _searchResults.clear();
      });
      return;
    }

    setState(() {
      _hasSearched = true;
      _isSearching = true;
      _searchError = null;
      _searchResults.clear();
    });

    _searchDebounce = Timer(
      const Duration(milliseconds: 300),
      () => _searchBooks(bookName),
    );
  }

  Future<void> _searchBooks(String bookName) async {
    final apiService = context.read<ApiService>();

    try {
      final books = await apiService.searchBooksInCategory(
        categoryId: widget.categoryId,
        categoryName: widget.categoryName,
        bookName: bookName,
      );

      if (!mounted || _searchController.text.trim() != bookName) {
        return;
      }

      setState(() {
        _searchResults = books;
        _isSearching = false;

        _favoriteBookIds.addAll(
          books.where((book) => book.isFavorited).map((book) => book.id),
        );
      });
    } catch (error) {
      if (!mounted || _searchController.text.trim() != bookName) {
        return;
      }

      setState(() {
        _isSearching = false;
        _searchError = apiService.getErrorMessage(error);
      });
    }
  }

  Future<void> _toggleFavorite(Book book) async {
    final apiService = context.read<ApiService>();

    final isCurrentlyFavorite = _favoriteBookIds.contains(book.id);

    try {
      if (isCurrentlyFavorite) {
        await apiService.deleteFavorite(book.id);
      } else {
        await apiService.addFavorite(book.id);
      }

      if (!mounted) return;

      setState(() {
        if (isCurrentlyFavorite) {
          _favoriteBookIds.remove(book.id);
        } else {
          _favoriteBookIds.add(book.id);
        }
      });

      _showMessage(
        isCurrentlyFavorite ? 'Removed from favorites.' : 'Added to favorites.',
      );
    } catch (error) {
      if (!mounted) return;

      _showMessage(apiService.getErrorMessage(error));
    }
  }

  void _addToCart(Book book) {
    final cartProvider = context.read<CartProvider>();

    if (cartProvider.quantityOf(book.id) >= book.availableCopies) {
      _showMessage('No more copies of this book are available.');
      return;
    }

    cartProvider.addBook(book);
    _showMessage('Added "${book.title}" to your cart.');
  }

  void _showBookDetails(Book book) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width),
      builder: (sheetContext) {
        return BookDetailsBottomSheet(
          book: book,
          categoryName: widget.categoryName,
          isFavorite: _favoriteBookIds.contains(book.id),
          quantityInCart: context.watch<CartProvider>().quantityOf(book.id),
          onAddToCart: () => _addToCart(book),
          onFavoritePressed: () {
            _toggleFavorite(book);
          },
        );
      },
    );
  }

  void _showCart() {
    final cartProvider = context.read<CartProvider>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return CartBottomSheet(
          books: cartProvider.books,
          quantities: Map<int, int>.of(cartProvider.quantities),
          onQuantityChanged: (bookId, quantity) {
            cartProvider.updateQuantity(bookId, quantity);
          },
          onClearCart: () {
            cartProvider.clearCart();
          },
          onCheckout: () {
            final selectedBooks = cartProvider.books;
            final selectedQuantities = Map<int, int>.of(
              cartProvider.quantities,
            );

            Navigator.pop(sheetContext);

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  books: selectedBooks,
                  quantities: selectedQuantities,
                  onOrderCreated: cartProvider.clearCart,
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search books in this category...',
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBooksGrid(List<Book> books, {required String emptyMessage}) {
    if (books.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    final cartProvider = context.watch<CartProvider>();

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: books.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.70,
      ),
      itemBuilder: (context, index) {
        final book = books[index];

        return BookCard(
          book: book,
          isFavorite: _favoriteBookIds.contains(book.id),
          quantityInCart: cartProvider.quantityOf(book.id),
          onTap: () => _showBookDetails(book),
          onFavoritePressed: () {
            _toggleFavorite(book);
          },
          onAddToCart: () => _addToCart(book),
        );
      },
    );
  }

  Widget _buildError(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text('Could not load books.'),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, color: AppColors.primary),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchContent() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchError != null) {
      return _buildError(
        _searchError!,
        () => _searchBooks(_searchController.text.trim()),
      );
    }

    return _buildBooksGrid(
      _searchResults,
      emptyMessage: 'No matching books found.',
    );
  }

  Widget _buildCategoryContent() {
    return FutureBuilder<List<Book>>(
      future: _booksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildError(
            context.read<ApiService>().getErrorMessage(snapshot.error!),
            () {
              setState(_loadBooks);
            },
          );
        }

        return _buildBooksGrid(
          snapshot.data ?? [],
          emptyMessage: 'No books in this category yet.',
        );
      },
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        _buildSearchBar(),
        Expanded(
          child: _hasSearched
              ? _buildSearchContent()
              : _buildCategoryContent(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.categoryName,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
            child: IconButton(
              tooltip: 'Notifications',
              onPressed: () => context.push(AppRoutes.notifications),
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: _buildBody(),
      bottomNavigationBar: const MainBottomNavigationBar(selectedIndex: 0),
      floatingActionButton: CartFloatingActionButton(
        itemCount: cartProvider.itemCount,
        onPressed: _showCart,
      ),
    );
  }
}
