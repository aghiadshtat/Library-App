import 'package:flutter/material.dart';

import '../../generated/l10n.dart';
import '../../models/book.dart';
import '../../models/book_category.dart';
import '../../theme/app_colors.dart';
import 'book_card.dart';

class CategoryBooksSection extends StatelessWidget {
  const CategoryBooksSection({
    required this.category,
    required this.books,
    required this.favoriteBookIds,
    required this.cartQuantities,
    required this.onViewAll,
    required this.onBookPressed,
    required this.onFavoritePressed,
    required this.onAddToCart,
    super.key,
  });

  final BookCategory category;
  final List<Book> books;
  final Set<int> favoriteBookIds;
  final Map<int, int> cartQuantities;
  final VoidCallback onViewAll;
  final ValueChanged<Book> onBookPressed;
  final ValueChanged<Book> onFavoritePressed;
  final ValueChanged<Book> onAddToCart;

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    category.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onViewAll,
                  child: Text(S.of(context).viewAll),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 166,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: books.length,
              separatorBuilder: (_, _) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final book = books[index];
                return BookCard(
                  book: book,
                  isFavorite: favoriteBookIds.contains(book.id),
                  quantityInCart: cartQuantities[book.id] ?? 0,
                  onTap: () => onBookPressed(book),
                  onFavoritePressed: () => onFavoritePressed(book),
                  onAddToCart: () => onAddToCart(book),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
