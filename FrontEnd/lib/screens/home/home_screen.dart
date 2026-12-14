import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/auth_user.dart';
import '../../services/api_service.dart';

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

  // for categories
  List<BookCategory> _categories = [];
  bool _isLoadingCategories = true;
  String? _categoriesError;

  int get _cartItemCount =>
      _cart.values.fold(0, (total, quantity) => total + 1);

  List<Book> _booksFor(BookCategory category) {
    final matchesCategory =
        _selectedCategories.isEmpty ||
        _selectedCategories.contains(category.id);

    if (!matchesCategory) {
      return [];
    }

    return category.books;
  }

  List<Book> get _allBooks {
    final booksById = <int, Book>{};

    for (final category in _categories) {
      for (final book in category.books) {
        booksById[book.id] = book;
      }
    }

    return booksById.values.toList();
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

  Future<void> _loadHomeCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoriesError = null;
    });

    try {
      final apiService = context.read<ApiService>();
      final categories = await apiService.getHomeCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _categoriesError = context.read<ApiService>().getErrorMessage(error);
        _isLoadingCategories = false;
      });
    }
  }

  bool get _hasVisibleBooks =>
      _categories.any((category) => _booksFor(category).isNotEmpty);

  Widget _buildCategoriesContent() {
    if (_isLoadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }
    // when there is error the error isn't null it is
    if (_categoriesError != null) {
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
              const SizedBox(height: 16),
              const Text(
                'Could not load books and categories.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _categoriesError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadHomeCategories,
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_categories.isEmpty) {
      return const Center(child: Text('No categories available yet.'));
    }

    return _buildCategoriesList();
  }

  Widget _buildCategoriesList() {
    final visibleCategories = _categories
        .where((category) => _booksFor(category).isNotEmpty)
        .toList();

    if (visibleCategories.isEmpty) {
      return const Center(
        child: Text('No books available in the selected categories.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final category in visibleCategories)
          CategoryBooksSection(
            category: category,
            books: _booksFor(category).take(20).toList(),
            favoriteBookIds: _favoriteBookIds,
            cartQuantities: _cart,
            onViewAll: () => context.push(
              '${AppRoutes.categoryBooks(category.id)}'
              '?name=${Uri.encodeQueryComponent(category.name)}',
            ),
            onBookPressed: _showBookDetails,
            onFavoritePressed: _toggleFavorite,
            onAddToCart: _addToCart,
          ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWalletBalance();
      _loadHomeCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final categories = _categories;

    return Scaffold(
      appBar: HomeSearchAppBar(
        controller: _searchController,
        onSearchChanged: (_) => {},
        onNotificationsPressed: () => context.push(AppRoutes.notifications),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Wallet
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

            // Categories and books
            Expanded(
              child: Column(
                children: [
                  if (!_isLoadingCategories &&
                      _categoriesError == null &&
                      categories.isNotEmpty)
                    CategoryFilterBar(
                      categories: categories,
                      selectedCategoryIds: _selectedCategories,
                      onClear: () => setState(_selectedCategories.clear),
                      onCategoryToggled: _toggleCategory,
                    ),

                  Expanded(child: _buildCategoriesContent()),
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
    final availableCopies = book.availableCopies;

    if (availableCopies != null && currentQuantity >= availableCopies) {
      _showMessage('No more copies of this book are available.');
      return;
    }

    setState(() => _cart[book.id] = currentQuantity + 1);
    _showMessage('Added "${book.title}" to your cart.');
  }

  void _showBookDetails(Book book) {
    final category = _categories.firstWhere(
      (category) => category.id == book.categoryId,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width),
      builder: (context) => SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 150,
                    height: 190,
                    child: book.imageUrl == null || book.imageUrl!.isEmpty
                        ? const ColoredBox(
                            color: AppColors.background,
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 52,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : Image.network(
                            book.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const ColoredBox(
                                  color: AppColors.background,
                                  child: Icon(
                                    Icons.menu_book_rounded,
                                    size: 52,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      book.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Author: ${book.author}'),
                    const SizedBox(height: 6),
                    Text('Category: ${category.name}'),
                    const SizedBox(height: 6),
                    Text('Rental fee: ${book.rentalFee.toStringAsFixed(2)}'),
                    const SizedBox(height: 6),
                    Text('Available copies: ${book.availableCopies}'),
                    const SizedBox(height: 16),
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      book.description.isEmpty
                          ? 'No description available.'
                          : book.description,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCart() {
    final allBooks = _allBooks;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => CartBottomSheet(
        books: allBooks,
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
          final selectedBooks = allBooks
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
