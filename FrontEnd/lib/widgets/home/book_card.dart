import 'package:flutter/material.dart';

import '../../generated/l10n.dart';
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

    return SizedBox(
      width: 126,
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
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      book.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                Text(
                  isUnavailable
                      ? S.of(context).bookUnavailable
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
                          ? S.of(context).removeFromFavorites
                          : S.of(context).addToFavorites,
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
                      tooltip: S.of(context).addToCart,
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
