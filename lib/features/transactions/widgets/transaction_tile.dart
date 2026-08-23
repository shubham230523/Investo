import 'package:flutter/material.dart';
import '../../../models/transaction.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';
import 'package:intl/intl.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final isCredit = transaction.type == TransactionType.sell || 
                    transaction.type == TransactionType.deposit ||
                    transaction.type == TransactionType.dividend;
    
    final amountPrefix = isCredit ? '+' : '-';
    final amountColor = isCredit ? AppColors.stockUp : AppColors.stockDown;

    return Semantics(
      label: 'Transaction: ${transaction.title}. Amount $amountPrefix₹${transaction.amount.toStringAsFixed(2)}. Status: ${transaction.status.name}.',
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getTypeColor(transaction.type).withAlpha(20),
                    borderRadius: AppRadius.bS,
                  ),
                  child: Icon(
                    _getTypeIcon(transaction.type),
                    color: _getTypeColor(transaction.type),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: AppTypography.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateFormat.format(transaction.timestamp),
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$amountPrefix₹${transaction.amount.toStringAsFixed(2)}',
                    style: AppTypography.bodyLarge.copyWith(
                      color: amountColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getStatusColor(transaction.status).withAlpha(20),
                      borderRadius: AppRadius.bXs,
                    ),
                    child: Text(
                      transaction.status.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: _getStatusColor(transaction.status),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon(TransactionType type) {
    switch (type) {
      case TransactionType.buy:
        return Icons.shopping_cart_outlined;
      case TransactionType.sell:
        return Icons.sell_outlined;
      case TransactionType.deposit:
        return Icons.account_balance_wallet_outlined;
      case TransactionType.withdraw:
        return Icons.payments_outlined;
      case TransactionType.dividend:
        return Icons.redeem_outlined;
    }
  }

  Color _getTypeColor(TransactionType type) {
    switch (type) {
      case TransactionType.buy:
        return AppColors.stockDown;
      case TransactionType.sell:
        return AppColors.stockUp;
      case TransactionType.deposit:
        return AppColors.primary;
      case TransactionType.withdraw:
        return AppColors.error;
      case TransactionType.dividend:
        return AppColors.accent;
    }
  }

  Color _getStatusColor(TransactionStatus status) {
    switch (status) {
      case TransactionStatus.completed:
        return AppColors.success;
      case TransactionStatus.pending:
        return AppColors.warning;
      case TransactionStatus.failed:
        return AppColors.error;
    }
  }
}
