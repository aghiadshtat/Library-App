import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../../theme/app_colors.dart';

class BookDetailsBottomSheet extends StatefulWidget {
  const BookDetailsBottomSheet({
    required this.book,
    this.categoryName,
    this.isFavorite = false,
    this.quantityInCart = 0,
    this.onAddToCart,
    this.onFavoritePressed,
    super.key,
  });

  final Book book;
  final String? categoryName;
  final bool isFavorite;
  final int quantityInCart;
  final VoidCallback? onAddToCart;
  final VoidCallback? onFavoritePressed;

  @override
  State<BookDetailsBottomSheet> createState() => _BookDetailsBottomSheetState();
}

class _BookDetailsBottomSheetState extends State<BookDetailsBottomSheet> {
  late bool _isFavorite;
  late int _quantityInCart;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
    _quantityInCart = widget.quantityInCart;
  }

  @override
  void didUpdateWidget(covariant BookDetailsBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isFavorite != widget.isFavorite) {
      _isFavorite = widget.isFavorite;
    }

    if (oldWidget.quantityInCart != widget.quantityInCart) {
      _quantityInCart = widget.quantityInCart;
    }
  }

  bool get _isUnavailable => widget.book.availableCopies <= 0;

  bool get _reachedStockLimit => _quantityInCart >= widget.book.availableCopies;

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });

    widget.onFavoritePressed?.call();
  }

  void _addToCart() {
    if (_isUnavailable || _reachedStockLimit) return;

    widget.onAddToCart?.call();

    setState(() {
      _quantityInCart++;
    });
  }

  Widget _buildImagePlaceholder() {
    return const ColoredBox(
      color: AppColors.background,
      child: Center(
        child: Icon(
          Icons.menu_book_rounded,
          size: 52,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book title and rental fee
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '\$${book.rentalFee.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            Text(
              book.author,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),

            if (widget.categoryName != null) ...[
              const SizedBox(height: 6),
              Text(
                'Category: ${widget.categoryName}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],

            const SizedBox(height: 20),

            // Book image
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 230,
                  height: 270,
                  child: book.imageUrl == null || book.imageUrl!.isEmpty
                      ? _buildImagePlaceholder()
                      : Image.network(
                          book.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImagePlaceholder();
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return _buildImagePlaceholder();
                          },
                        ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Description
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              book.description.isEmpty
                  ? 'No description available.'
                  : book.description,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 12),

            // Available copies
            Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Available copies: ${book.availableCopies}',
                  style: TextStyle(
                    color: _isUnavailable ? AppColors.error : AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isUnavailable || _reachedStockLimit
                        ? null
                        : _addToCart,
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: Text(
                      _isUnavailable
                          ? 'Unavailable'
                          : _reachedStockLimit
                          ? 'Stock limit reached'
                          : _quantityInCart > 0
                          ? 'Add more ($_quantityInCart)'
                          : 'Add to cart',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.textPrimary,
                      disabledBackgroundColor: AppColors.border,
                      disabledForegroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Favorite circular button
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    border: Border.all(
                      color: _isFavorite ? AppColors.error : AppColors.border,
                    ),
                  ),
                  child: IconButton(
                    onPressed: _toggleFavorite,
                    tooltip: _isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
