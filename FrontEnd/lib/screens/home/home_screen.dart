import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/auth_user.dart';
import '../../services/api_service.dart';

import '../../data/demo_home_data.dart';
import '../../models/book.dart';
import '../../theme/app_colors.dart';
import '../../widgets/home/cart_bottom_sheet.dart';
import '../../widgets/home/cart_floating_action_button.dart';
import '../../widgets/home/category_books_section.dart';
import '../../widgets/home/category_filter_bar.dart';
import '../../widgets/home/home_search_app_bar.dart';
import '../../widgets/home/wallet_card.dart';
import 'package:go_router/go_router.dart';
import '../../routing/routes.dart';
import '../../widgets/main/bottom_navigation_bar.dart';
import '../checkout/checkout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final Set<int> _selectedCategories = {};
  final Set<int> _favoriteBookIds = {};
  final Map<int, int> _cart = {};
  double? _walletBalance;
  bool _isLoadingWallet = true;

  int get _cartItemCount =>
      _cart.values.fold(0, (total, quantity) => total + quantity);

  List<Book> _booksFor(BookCategory category) {
    return demoHomeBooks.where((book) {
      final matchesCategory =
          _selectedCategories.isEmpty ||
          _selectedCategories.contains(category.id);

      return matchesCategory && book.categoryId == category.id;
    }).toList();
  }

  Future<void> _loadWalletBalance() async {
    try {
      final apiService = context.read<ApiService>();
      final AuthUser user = await apiService.getCurrentUser();
      if (!mounted) return;

      setState(() {
        _walletBalance = user.balance;
        _isLoadingWallet = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingWallet = false;
      });

      _showMessage(
        'Could not load wallet balance: ${context.read<ApiService>().getErrorMessage(error)}',
      );
    }
  }

  bool get _hasVisibleBooks =>
      demoHomeCategories.any((category) => _booksFor(category).isNotEmpty);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWalletBalance();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = demoHomeCategories;

    return Scaffold(
      appBar: HomeSearchAppBar(
        controller: _searchController,
        onSearchChanged: (_) => {},
        onNotificationsPressed: () =>
            context.push(AppRoutes.notifications)
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            CategoryFilterBar(
              categories: categories,
              selectedCategoryIds: _selectedCategories,
              onClear: () => setState(_selectedCategories.clear),
              onCategoryToggled: _toggleCategory,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  if (_isLoadingWallet)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_walletBalance != null)
                    WalletCard(balance: _walletBalance!)
                  else
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Wallet balance is unavailable.'),
                    ),
                  if (!_hasVisibleBooks)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
                      child: Center(
                        child: Text(
                          'No books match your search.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    for (final category in categories)
                      if (_booksFor(category).isNotEmpty)
                        CategoryBooksSection(
                          category: category,
                          books: _booksFor(category),
                          favoriteBookIds: _favoriteBookIds,
                          cartQuantities: _cart,
                          onViewAll: () => _showMessage(
                            'All ${category.name.toLowerCase()} books will be shown later.',
                          ),
                          onBookPressed: _showBookDetails,
                          onFavoritePressed: _toggleFavorite,
                          onAddToCart: _addToCart,
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainBottomNavigationBar(selectedIndex: 0),
      floatingActionButton: CartFloatingActionButton(
        itemCount: _cartItemCount,
        onPressed: _showCart,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  void _toggleCategory(BookCategory category) {
    setState(() {
      if (!_selectedCategories.add(category.id)) {
        _selectedCategories.remove(category.id);
      }
    });
  }

  void _toggleFavorite(Book book) {
    setState(() {
      if (!_favoriteBookIds.add(book.id)) {
        _favoriteBookIds.remove(book.id);
      }
    });
  }

  void _addToCart(Book book) {
    final currentQuantity = _cart[book.id] ?? 0;
    if (currentQuantity >= book.availableCopies) {
      _showMessage('No more copies of this book are available.');
      return;
    }

    setState(() => _cart[book.id] = currentQuantity + 1);
    _showMessage('Added "${book.title}" to your cart.');
  }

  void _showBookDetails(Book book) {
    final category = demoHomeCategories.firstWhere(
      (category) => category.id == book.categoryId,
    );

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text('Author: ${book.author}'),
            Text('Category: ${category.name}'),
            Text('Rental fee: ${book.rentalFee.toStringAsFixed(2)}'),
            Text('Available copies: ${book.availableCopies}'),
            const SizedBox(height: 12),
            Text(book.description),
          ],
        ),
      ),
    );
  }

  void _showCart() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => CartBottomSheet(
        books: demoHomeBooks,
        quantities: Map<int, int>.of(_cart),

        onQuantityChanged: (bookId, quantity) {
          setState(() {
            if (quantity <= 0) {
              _cart.remove(bookId);
            } else {
              _cart[bookId] = quantity;
            }
          });
        },
        onClearCart: () {
          setState(() {
            _cart.clear();
          });
        },

onCheckout: () {
  final selectedBooks = demoHomeBooks
      .where((book) => _cart.containsKey(book.id))
      .toList();

  final selectedQuantities = Map<int, int>.of(_cart);

  Navigator.pop(sheetContext);

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => CheckoutScreen(
        books: selectedBooks,
        quantities: selectedQuantities,
        onOrderCreated: () {
          setState(() {
            _cart.clear();
          });
        },
      ),
    ),
  );
},
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
