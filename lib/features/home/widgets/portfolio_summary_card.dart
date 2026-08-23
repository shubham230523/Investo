import 'package:flutter/material.dart';
import '../../../models/portfolio.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';
import 'package:intl/intl.dart';

class PortfolioSummaryCard extends StatelessWidget {
  final Portfolio portfolio;
  final VoidCallback onViewPortfolio;
  final VoidCallback onAddMoney;

  const PortfolioSummaryCard({
    super.key,
    required this.portfolio,
    required this.onViewPortfolio,
    required this.onAddMoney,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    final isProfit = portfolio.totalReturns >= 0;

    return Semantics(
      label: 'Portfolio Summary. Total current value is ${currencyFormat.format(portfolio.totalCurrentValue)}, with total returns of ${portfolio.totalReturnsPercentage.toStringAsFixed(2)}%.',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.l),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: AppRadius.bXl,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha(80),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Value',
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white.withAlpha(180),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormat.format(portfolio.totalCurrentValue),
                      style: AppTypography.h2.copyWith(
                        color: Colors.white,
                        fontSize: 28,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(50),
                    borderRadius: AppRadius.bFull,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isProfit ? Icons.trending_up : Icons.trending_down,
                        color: isProfit ? Colors.greenAccent : Colors.redAccent,
                        size: 16,
                        semanticLabel: isProfit ? 'Profit' : 'Loss',
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${isProfit ? '+' : ''}${portfolio.totalReturnsPercentage.toStringAsFixed(2)}%',
                        style: AppTypography.labelMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetric(
                  'Invested',
                  currencyFormat.format(portfolio.totalInvestedValue),
                ),
                _buildMetric(
                  'Returns',
                  '${isProfit ? '+' : ''}${currencyFormat.format(portfolio.totalReturns)}',
                  valueColor: isProfit ? Colors.greenAccent : Colors.redAccent,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: 'View detailed portfolio',
                    button: true,
                    child: ElevatedButton(
                      onPressed: onViewPortfolio,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: AppRadius.bM),
                      ),
                      child: const Text('View Portfolio'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    label: 'Add money to wallet',
                    button: true,
                    child: OutlinedButton(
                      onPressed: onAddMoney,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white, width: 1.5),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: AppRadius.bM),
                      ),
                      child: const Text('Add Money'),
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

  Widget _buildMetric(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: Colors.white.withAlpha(150),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.bodyLarge.copyWith(
            color: valueColor ?? Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
