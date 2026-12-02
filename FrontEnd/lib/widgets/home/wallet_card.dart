import 'package:flutter/material.dart';

import '../../generated/l10n.dart';
import '../../theme/app_colors.dart';

class WalletCard extends StatelessWidget {
  const WalletCard({required this.balance, super.key});

  final double balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(15, 12, 15, 26),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      height: 106,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            color: AppColors.primaryDark,
            size: 30,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              S.of(context).walletBalance,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            balance.toStringAsFixed(2),
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
