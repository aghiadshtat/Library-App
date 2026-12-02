import 'package:flutter/material.dart';

import '../../generated/l10n.dart';
import '../../models/book.dart';
import '../../theme/app_colors.dart';

class CartBottomSheet extends StatefulWidget {
  const CartBottomSheet({
    required this.books,
    required this.quantities,
    required this.onBookRemoved,
    super.key,
  });

  final List<Book> books;
  final Map<int, int> quantities;
  final ValueChanged<int> onBookRemoved;

  @override
  State<CartBottomSheet> createState() => _CartBottomSheetState();
}

class _CartBottomSheetState extends State<CartBottomSheet> {
  final Set<int> _removedBookIds = {};

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final cartBooks = widget.books
        .where(
          (book) =>
              widget.quantities.containsKey(book.id) &&
              !_removedBookIds.contains(book.id),
        )
        .toList();
    final total = cartBooks.fold<double>(
      0,
      (sum, book) => sum + book.rentalFee * widget.quantities[book.id]!,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cart,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (cartBooks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text(l10n.cartEmpty)),
              )
            else ...[
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: cartBooks.length,
                  separatorBuilder: (_, _) =>
                      const Divider(color: AppColors.border),
                  itemBuilder: (context, index) {
                    final book = cartBooks[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(book.title),
                      subtitle: Text(
                        '${widget.quantities[book.id]} × ${book.rentalFee.toStringAsFixed(2)}',
                      ),
                      trailing: IconButton(
                        tooltip: l10n.removeFromCart,
                        onPressed: () {
                          widget.onBookRemoved(book.id);
                          setState(() => _removedBookIds.add(book.id));
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.error,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Divider(color: AppColors.border),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  l10n.estimatedTotal(total.toStringAsFixed(2)),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
