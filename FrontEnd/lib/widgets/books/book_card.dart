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
    this.width = 140,
    super.key,
  });

  final Book book;
  final bool isFavorite;
  final int quantityInCart;
  final VoidCallback onTap;
  final VoidCallback onFavoritePressed;
  final VoidCallback onAddToCart;
  final double width;

  @override
  Widget build(BuildContext context) {
    final isUnavailable = book.availableCopies == 0;
    final reachedStockLimit = quantityInCart >= book.availableCopies;
    final cannotAdd = isUnavailable || reachedStockLimit;

    Widget buildImagePlaceholder({IconData icon = Icons.menu_book_rounded}) {
      return Container(
        color: AppColors.background,
        alignment: Alignment.center,
        child: Icon(icon, size: 38, color: AppColors.textSecondary),
      );
    }

    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 12, 11, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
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
                                return buildImagePlaceholder();
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;

                                    return buildImagePlaceholder(
                                      icon: Icons.hourglass_empty,
                                    );
                                  },
                            )
                          : buildImagePlaceholder(),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(0.0, 4.0, 0.0, 0.0),
                  child: Text(
                    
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
                ),

                const SizedBox(height: 2),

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
