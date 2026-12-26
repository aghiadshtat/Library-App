import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../models/auth_user.dart';
import '../../services/api_service.dart';

import '../../models/book.dart';
import '../../theme/app_colors.dart';
import '../../widgets/books/book_card.dart';
import '../../widgets/home/cart_bottom_sheet.dart';
import '../../widgets/home/cart_floating_action_button.dart';
import '../../widgets/home/category_books_section.dart';
import '../../widgets/home/category_filter_bar.dart';
import '../../widgets/home/home_search_app_bar.dart';
import 'package:go_router/go_router.dart';
import '../../routing/routes.dart';
import '../../widgets/main/bottom_navigation_bar.dart';
import '../checkout/checkout_screen.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/books/book_details_bottom_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  // it is just one category selected but i don't make it integer because if i need in the future search more than one category 
  final Set<int> _selectedCategories = {};
  final Set<int> _favoriteBookIds = {};
  // final Map<int, int> _cart = {};
  double? _walletBalance;
  bool _isLoadingWallet = true;

  // for categories
  List<BookCategory> _categories = [];
  bool _isLoadingCategories = true;
  String? _categoriesError;

  // for search about boook

  Timer? _searchDebounce;

  List<Book> _searchResults = [];
  bool _isSearching = false;
  String? _searchError;
  bool _hasSearched = false;

  // int get _cartItemCount =>
  //     _cart.values.fold(0, (total, quantity) => total + 1);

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
    _isLoadingWallet = true;
      final apiService = context.read<ApiService>();
    try {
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
        'Could not load wallet balance: ${apiService.getErrorMessage(error)}',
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

        _favoriteBookIds.clear();
        for (final category in categories) {
          for (final book in category.books) {
            if (book.isFavorited) {
              _favoriteBookIds.add(book.id);
            }
          }
        }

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
                icon: const Icon(Icons.refresh, color: AppColors.primary),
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
    final cartProvider = context.watch<CartProvider>();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final category in visibleCategories)
          CategoryBooksSection(
            category: category,
            books: _booksFor(category).take(20).toList(),
            favoriteBookIds: _favoriteBookIds,
            cartQuantities: cartProvider.quantities,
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
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _categories;
    final cartProvider = context.watch<CartProvider>();
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          _loadWalletBalance(),
          _loadHomeCategories(),
        ]);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: HomeSearchAppBar(
          controller: _searchController,
          onSearchChanged: _onSearchChanged,
          onNotificationsPressed: () => context.push(AppRoutes.notifications),
          walletBalance: _walletBalance,
          isLoadingWallet: _isLoadingWallet,
        ),
        body: Column(
          children: [
            // Categories and books
            Expanded(
              child: Column(
                children: [
                  if (!_hasSearched &&
                      !_isSearching &&
                      !_isLoadingCategories &&
                      _categoriesError == null &&
                      categories.isNotEmpty)
                    CategoryFilterBar(
                      categories: categories,
                      selectedCategoryIds: _selectedCategories,
                      onClear: () => setState(_selectedCategories.clear),
                      onCategoryToggled: _toggleCategory,
                    ),
      
                  Expanded(
                    child: _hasSearched
                        ? _buildSearchContent()
                        : _buildCategoriesContent(),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: const MainBottomNavigationBar(selectedIndex: 0),
        floatingActionButton: CartFloatingActionButton(
          itemCount: cartProvider.itemCount,
          onPressed: _showCart,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  void _toggleCategory(BookCategory category) {
    setState(() {
      if (_selectedCategories.contains(category.id)) {
        // الضغط على التصنيف المختار يعيد عرض جميع الكتب
        _selectedCategories.clear();
      } else {
        // نلغي الاختيار السابق ونختار التصنيف الجديد
        _selectedCategories
          ..clear()
          ..add(category.id);
      }
    });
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
    var categoryName = 'Book';

    for (final category in _categories) {
      if (category.id == book.categoryId) {
        categoryName = category.name;
        break;
      }
    }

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
          categoryName: categoryName,
          isFavorite: _favoriteBookIds.contains(book.id),
          quantityInCart: context.watch<CartProvider>().quantityOf(book.id),
          onAddToCart: () => _addToCart(book),
          onFavoritePressed: () => _toggleFavorite(book),
        );
      },
    );
  }

  void _showCart() {
    final cartProvider = context.read<CartProvider>();
    final allBooks = _allBooks;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => CartBottomSheet(
        books: allBooks,
        quantities: Map<int, int>.of(cartProvider.quantities),

        onQuantityChanged: (bookId, quantity) {
          final book = allBooks.firstWhere((book) => book.id == bookId);

          cartProvider.updateQuantity(bookId, quantity);
        },

        onClearCart: () {
          cartProvider.clearCart();
        },

        onCheckout: () {
          final selectedQuantities = Map<int, int>.of(cartProvider.quantities);

          final selectedBooks = allBooks
              .where((book) => selectedQuantities.containsKey(book.id))
              .toList();

          Navigator.pop(sheetContext);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutScreen(
                books: selectedBooks,
                quantities: selectedQuantities,
                onOrderCreated: () {
                  cartProvider.clearCart();
                },
              ),
            ),
          );
        },
      ),
    );
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();

    if (query.trim().isEmpty) {
      setState(() {
        _searchResults.clear();
        _searchError = null;
        _isSearching = false;
        _hasSearched = false;
      });
      return;
    }

    _searchDebounce = Timer(const Duration(microseconds: 30), () {
      _searchBooks(query.trim());
    });
  }

  Future<void> _searchBooks(String query) async {
    setState(() {
      _isSearching = true;
      _searchError = null;
      _hasSearched = true;
    });

    try {
      final apiService = context.read<ApiService>();
      final results = await apiService.searchBooks(query);

      if (!mounted) return;

      // Ignore results if the user has already changed the search text.
      if (_searchController.text.trim() != query) return;

      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (error) {
      if (!mounted) return;

      if (_searchController.text.trim() != query) return;

      setState(() {
        _searchError = context.read<ApiService>().getErrorMessage(error);
        _isSearching = false;
      });
    }
  }

  Widget _buildSearchContent() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchError != null) {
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
              const Text('Could not search for books.'),
              const SizedBox(height: 8),
              Text(
                _searchError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  final query = _searchController.text.trim();
                  if (query.isNotEmpty) {
                    _searchBooks(query);
                  }
                },
                icon: const Icon(Icons.refresh, color: AppColors.primary),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return const Center(
        child: Text(
          'No books found.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
      );
    }

    final cartProvider = context.watch<CartProvider>();

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: _searchResults.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 16,
        childAspectRatio: 140 / 230,
      ),
      itemBuilder: (context, index) {
        final book = _searchResults[index];

        return BookCard(
          book: book,
          isFavorite: _favoriteBookIds.contains(book.id),
          quantityInCart: cartProvider.quantityOf(book.id),
          onTap: () => _showBookDetails(book),
          onFavoritePressed: () => _toggleFavorite(book),
          onAddToCart: () => _addToCart(book),
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
