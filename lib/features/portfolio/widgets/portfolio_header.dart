import 'package:flutter/material.dart';
import '../../../models/portfolio.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import 'package:intl/intl.dart';

class PortfolioHeader extends StatelessWidget {
  final Portfolio portfolio;

  const PortfolioHeader({super.key, required this.portfolio});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    final isProfit = portfolio.totalReturns >= 0;
    final color = isProfit ? AppColors.stockUp : AppColors.stockDown;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Total Current Value',
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          currencyFormat.format(portfolio.totalCurrentValue),
          style: AppTypography.h1.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              isProfit ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 4),
            Text(
              '${isProfit ? '+' : ''}${currencyFormat.format(portfolio.totalReturns)} (${isProfit ? '+' : ''}${portfolio.totalReturnsPercentage.toStringAsFixed(2)}%)',
              style: AppTypography.bodyLarge.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildMetric('Invested', currencyFormat.format(portfolio.totalInvestedValue)),
            const Spacer(),
          ],
        ),
      ],
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
