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

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Book> _favorites = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // Load favorite books from Laravel API
  Future<void> _loadFavorites() async {
    try {
      final apiService = context.read<ApiService>();
      final favorites = await apiService.getFavorites();

      if (!mounted) return;

      setState(() {
        _favorites = favorites;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = context.read<ApiService>().getErrorMessage(error);
        _isLoading = false;
      });
    }
  }

  // Remove a book from favorites
  Future<void> _removeFavorite(Book book) async {
    try {
      await context.read<ApiService>().deleteFavorite(book.id);

      if (!mounted) return;

      setState(() {
        _favorites.removeWhere((item) => item.id == book.id);
      });

      _showMessage('Removed from favorites.');
    } catch (error) {
      if (!mounted) return;

      _showMessage(context.read<ApiService>().getErrorMessage(error));
    }
  }

  // Add book to the shared cart
  void _addToCart(Book book) {
    final cartProvider = context.read<CartProvider>();

    if (cartProvider.quantityOf(book.id) >= book.availableCopies) {
      _showMessage('No more copies of this book are available.');
      return;
    }

    cartProvider.addBook(book);
    _showMessage('Added "${book.title}" to your cart.');
  }

  // Show book details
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
          onAddToCart: () => _addToCart(book),
          onFavoritePressed: () {
            _removeFavorite(book);
          },
        );
      },
    );
  }

  // Show the shared cart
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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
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
              const Text('Could not load your favorites.'),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _loadFavorites();
                },
                icon: const Icon(Icons.refresh, color: AppColors.primary),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_favorites.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border_rounded,
              size: 64,
              color: AppColors.secondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'No favorite books yet.',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Books you save will appear here.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    final cartProvider = context.watch<CartProvider>();

    return RefreshIndicator(
      onRefresh: () async {
        await _loadFavorites();
      },
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: _favorites.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.70,
        ),
        itemBuilder: (context, index) {
          final book = _favorites[index];

          return BookCard(
            book: book,
            isFavorite: true,
            quantityInCart: cartProvider.quantityOf(book.id),
            onTap: () => _showBookDetails(book),
            onFavoritePressed: () => _removeFavorite(book),
            onAddToCart: () => _addToCart(book),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Favorite',
          style: TextStyle(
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
      bottomNavigationBar: const MainBottomNavigationBar(selectedIndex: 2),
      floatingActionButton: CartFloatingActionButton(
        itemCount: cartProvider.itemCount,
        onPressed: _showCart,
      ),
    );
  }
}
