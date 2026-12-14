import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../../theme/app_colors.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    required this.book,
    required this.isFavorite,
    required this.quantityInCart,
    required this.onTap,
    required this.onFavoritePressed,
    required this.onAddToCart,
    super.key,
  });

  final Book book;
  final bool isFavorite;
  final int quantityInCart;
  final VoidCallback onTap;
  final VoidCallback onFavoritePressed;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final isUnavailable = book.availableCopies == 0;
    final reachedStockLimit = quantityInCart >= book.availableCopies;
    final cannotAdd = isUnavailable || reachedStockLimit;

    Widget _buildImagePlaceholder({IconData icon = Icons.menu_book_rounded}) {
      return Container(
        color: AppColors.background,
        alignment: Alignment.center,
        child: Icon(icon, size: 38, color: AppColors.textSecondary),
      );
    }

    return SizedBox(
      width: 140,
      child: Material(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 12, 9, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Book image
                Expanded(
                  flex: 4,
                  child: SizedBox(
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: book.imageUrl != null && book.imageUrl!.isNotEmpty
                          ? Image.network(
                              book.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildImagePlaceholder();
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;

                                    return _buildImagePlaceholder(
                                      icon: Icons.hourglass_empty,
                                    );
                                  },
                            )
                          : _buildImagePlaceholder(),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Book title
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),

                // Book price
                Text(
                  isUnavailable
                      ? 'Unavailable'
                      : book.rentalFee.toStringAsFixed(2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isUnavailable
                        ? AppColors.error
                        : AppColors.primaryDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 2),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      tooltip: isFavorite
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                      onPressed: onFavoritePressed,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite
                            ? AppColors.error
                            : AppColors.primaryDark,
                        size: 20,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      tooltip: 'Add to cart',
                      onPressed: cannotAdd ? null : onAddToCart,
                      icon: Icon(
                        Icons.add_circle,
                        color: cannotAdd
                            ? AppColors.textSecondary
                            : AppColors.primary,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
