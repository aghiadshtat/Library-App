import 'package:flutter/material.dart';

import '../../models/book.dart';
import '../../theme/app_colors.dart';

class CartBottomSheet extends StatefulWidget {
  const CartBottomSheet({
    required this.books,
    required this.quantities,
    required this.onQuantityChanged,
    required this.onClearCart,
    required this.onCheckout,
    super.key,
  });

  final List<Book> books;
  final Map<int, int> quantities;

  final void Function(int bookId, int quantity) onQuantityChanged;
  final VoidCallback onClearCart;
  final VoidCallback onCheckout;

  @override
  State<CartBottomSheet> createState() => _CartBottomSheetState();
}

class _CartBottomSheetState extends State<CartBottomSheet> {
  late Map<int, int> _quantities;

  @override
  void initState() {
    super.initState();
    _quantities = Map<int, int>.of(widget.quantities);
  }

  void _changeQuantity(Book book, int change) {
    final currentQuantity = _quantities[book.id] ?? 0;
    final newQuantity = currentQuantity + change;

    if (newQuantity > book.availableCopies) {
      return;
    }

    setState(() {
      if (newQuantity <= 0) {
        _quantities.remove(book.id);
      } else {
        _quantities[book.id] = newQuantity;
      }
    });

    widget.onQuantityChanged(book.id, newQuantity);
  }

  void _clearCart() {
    setState(() {
      _quantities.clear();
    });

    widget.onClearCart();
  }

  @override
  Widget build(BuildContext context) {
    final cartBooks = widget.books
        .where((book) => (_quantities[book.id] ?? 0) > 0)
        .toList();

    final total = cartBooks.fold<double>(
      0,
      (sum, book) => sum + book.rentalFee * _quantities[book.id]!,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cart',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 12),

            if (cartBooks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('Your cart is empty.')),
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
                    final quantity = _quantities[book.id]!;

                    return ListTile(
                      contentPadding: EdgeInsets.zero,

                      title: Text(book.title),

                      subtitle: Text(
                        '\$${book.rentalFee.toStringAsFixed(2)} each',
                      ),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _changeQuantity(book, -1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),

                          Text(
                            '$quantity',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),

                          IconButton(
                            onPressed: quantity >= book.availableCopies
                                ? null
                                : () => _changeQuantity(book, 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const Divider(color: AppColors.border),

              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Estimated total: \$${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _clearCart,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Clear Cart'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: cartBooks.isEmpty ? null : widget.onCheckout,
                  child: const Text('contuinue to checkout'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
