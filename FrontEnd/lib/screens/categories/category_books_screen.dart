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

  @override
  void initState() {
    super.initState();
    _loadBooks();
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

  Widget _buildBody() {
    return FutureBuilder<List<Book>>(
      future: _booksFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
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
                    context.read<ApiService>().getErrorMessage(snapshot.error!),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(_loadBooks);
                    },
                    icon: const Icon(Icons.refresh, color: AppColors.primary),
                    label: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }

        final books = snapshot.data ?? [];

        if (books.isEmpty) {
          return const Center(
            child: Text(
              'No books in this category yet.',
              style: TextStyle(color: AppColors.textSecondary),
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
      },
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
