import 'package:flutter/material.dart';

import '../../data/demo_home_data.dart';
import '../../generated/l10n.dart';
import '../../models/book.dart';
import '../../models/book_category.dart';
import '../../theme/app_colors.dart';
import '../../widgets/home/cart_bottom_sheet.dart';
import '../../widgets/home/cart_floating_action_button.dart';
import '../../widgets/home/category_books_section.dart';
import '../../widgets/home/category_filter_bar.dart';
import '../../widgets/home/home_search_app_bar.dart';
import '../../widgets/home/wallet_card.dart';
import '../../widgets/main/bottom_navigation_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final Set<String> _selectedCategories = {};
  final Set<int> _favoriteBookIds = {};
  final Map<int, int> _cart = {};

  int get _cartItemCount =>
      _cart.values.fold(0, (total, quantity) => total + quantity);

  List<Book> _booksFor(BookCategory category) {
    final query = _searchController.text.trim().toLowerCase();
    return demoHomeBooks.where((book) {
      final matchesCategory =
          _selectedCategories.isEmpty ||
          _selectedCategories.contains(category.id);
      final matchesBookCategory = book.categoryId == category.id;
      final matchesSearch =
          query.isEmpty || book.title.toLowerCase().contains(query);
      return matchesCategory && matchesBookCategory && matchesSearch;
    }).toList();
  }

  bool get _hasVisibleBooks =>
      demoHomeCategories.any((category) => _booksFor(category).isNotEmpty);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final categories = _localizedCategories(l10n);

    return Scaffold(
      appBar: HomeSearchAppBar(
        controller: _searchController,
        onSearchChanged: (_) => setState(() {}),
        onNotificationsPressed: () =>
            _showMessage(l10n.notificationsAddedLater),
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
                  WalletCard(balance: demoWalletBalance),
                  if (!_hasVisibleBooks)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
                      child: Center(
                        child: Text(
                          l10n.noBooksMatchSearch,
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
                            l10n.categoryBooksAddedLater(
                              category.name.toLowerCase(),
                            ),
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
      bottomNavigationBar: MainBottomNavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index != 0) {
            _showMessage(l10n.pageAddedLater);
          }
        },
      ),
      floatingActionButton: CartFloatingActionButton(
        itemCount: _cartItemCount,
        onPressed: _showCart,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  List<BookCategory> _localizedCategories(S l10n) {
    return demoHomeCategories.map((category) {
      final name = switch (category.id) {
        'fiction' => l10n.categoryFiction,
        'science' => l10n.categoryScience,
        'history' => l10n.categoryHistory,
        'literature' => l10n.categoryLiterature,
        _ => category.name,
      };
      return BookCategory(id: category.id, name: name);
    }).toList();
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
      _showMessage(S.of(context).noMoreCopiesAvailable);
      return;
    }

    setState(() => _cart[book.id] = currentQuantity + 1);
    _showMessage(S.of(context).bookAddedToCart(book.title));
  }

  void _showBookDetails(Book book) {
    final l10n = S.of(context);
    final category = _localizedCategories(
      l10n,
    ).firstWhere((category) => category.id == book.categoryId);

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
            Text(l10n.bookAuthor(book.author)),
            Text(l10n.bookCategory(category.name)),
            Text(l10n.bookRentalFee(book.rentalFee.toStringAsFixed(2))),
            Text(l10n.availableCopies('${book.availableCopies}')),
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
      builder: (context) => CartBottomSheet(
        books: demoHomeBooks,
        quantities: Map<int, int>.of(_cart),
        onBookRemoved: (bookId) => setState(() => _cart.remove(bookId)),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
