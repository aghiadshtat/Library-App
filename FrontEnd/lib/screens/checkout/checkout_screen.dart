import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/book.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    required this.books,
    required this.quantities,
    required this.onOrderCreated,
    super.key,
  });

  final List<Book> books;
  final Map<int, int> quantities;
  final VoidCallback onOrderCreated;
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _borrowDays = 1;
  String _addressType = 'saved';
  bool _saveAddress = false;
  final _addressController = TextEditingController();

  double get _total {
    return widget.books.fold<double>(0, (sum, book) {
      final quantity = widget.quantities[book.id] ?? 0;
      return sum + (book.rentalFee * quantity);
    });
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _confirmOrder() async {
    if (_addressType == 'custom' && _addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your delivery address.')),
      );
      return;
    }

    final apiService = context.read<ApiService>();

    final items = widget.books.map((book) {
      return {'book_id': book.id, 'quantity': widget.quantities[book.id] ?? 0};
    }).toList();

    try {
      final result = await apiService.createOrder(
        items: items,
        borrowDays: _borrowDays,
        addressType: _addressType,
        deliveryAddress: _addressType == 'custom'
            ? _addressController.text.trim()
            : null,
        saveAddress: _saveAddress,
      );

      if (!mounted) return;
      widget.onOrderCreated();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order created successfully!')),
      );

      debugPrint('Order response: $result');
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(apiService.getErrorMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout'),
        centerTitle: true,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildSectionTitle('Order Summary'),

            const SizedBox(height: 12),

            _buildOrderSummary(),

            const SizedBox(height: 28),

            _buildSectionTitle('Borrowing Period'),

            const SizedBox(height: 12),

            _buildBorrowingPeriod(),

            const SizedBox(height: 28),

            _buildSectionTitle('Delivery Address'),

            const SizedBox(height: 12),

            _buildDeliveryAddress(),

            const SizedBox(height: 28),

            _buildTotal(),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor:
                      AppColors.surface, // لون النص فوق اللون الأساسي
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: widget.books.isEmpty ? null : _confirmOrder,
                child: const Text('Confirm Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ...widget.books.map((book) {
            final quantity = widget.quantities[book.id] ?? 0;
            final itemTotal = book.rentalFee * quantity;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$quantity × \$${book.rentalFee.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${itemTotal.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }),

          const Divider(color: AppColors.border),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                '\$${_total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBorrowingPeriod() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Borrowing Days',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),

          Row(
            children: [
              IconButton(
                onPressed: _borrowDays > 1
                    ? () {
                        setState(() {
                          _borrowDays--;
                        });
                      }
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),

              SizedBox(
                width: 35,
                child: Text(
                  '$_borrowDays',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              IconButton(
                onPressed: _borrowDays < 30
                    ? () {
                        setState(() {
                          _borrowDays++;
                        });
                      }
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryAddress() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          RadioListTile<String>(
            value: 'saved',
            groupValue: _addressType,
            contentPadding: EdgeInsets.zero,
            title: const Text('Use my saved address'),
            subtitle: const Text('Use the address saved in your account.'),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _addressType = value;
                _saveAddress = false;
              });
            },
          ),

          const Divider(color: AppColors.border),

          RadioListTile<String>(
            value: 'custom',
            groupValue: _addressType,
            contentPadding: EdgeInsets.zero,
            title: const Text('Enter a custom address'),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _addressType = value;
              });
            },
          ),

          if (_addressType == 'custom') ...[
            const SizedBox(height: 12),

            TextField(
              controller: _addressController,
              maxLines: 3,
              cursorColor: AppColors.primary,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Enter your delivery address',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            CheckboxListTile(
              value: _saveAddress,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Save this address for next time'),
              onChanged: (value) {
                setState(() {
                  _saveAddress = value ?? false;
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTotal() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Estimated Total',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(
            '\$${_total.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
