import 'package:flutter/material.dart';
import '../../../models/holding.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';
import 'package:go_router/go_router.dart';

class HoldingListItem extends StatelessWidget {
  final Holding holding;

  const HoldingListItem({super.key, required this.holding});

  @override
  Widget build(BuildContext context) {
    final isProfit = holding.pnl >= 0;
    final color = isProfit ? AppColors.stockUp : AppColors.stockDown;
    final pnlIcon = isProfit ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

    return Semantics(
      label: 'Holding for ${holding.stock.name} (${holding.stock.symbol}). Current value ₹${holding.currentValue.toStringAsFixed(2)}, total profit or loss ₹${holding.pnl.toStringAsFixed(2)}.',
      button: true,
      onTap: () => context.push('/stock/${holding.stock.symbol}'),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: InkWell(
          onTap: () => context.push('/stock/${holding.stock.symbol}'),
          borderRadius: AppRadius.bM,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(holding.stock.symbol, style: AppTypography.labelLarge),
                        Text(holding.stock.name, style: AppTypography.bodySmall, maxLines: 1),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${holding.currentValue.toStringAsFixed(2)}',
                          style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(pnlIcon, size: 12, color: color),
                            const SizedBox(width: 2),
                            Text(
                              '${isProfit ? '+' : ''}${holding.pnlPercentage.toStringAsFixed(2)}%',
                              style: AppTypography.bodySmall.copyWith(color: color, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSubMetric('Quantity', holding.quantity.toInt().toString()),
                    _buildSubMetric('Avg. Price', '₹${holding.averageBuyPrice.toStringAsFixed(2)}'),
                    _buildSubMetric('Current', '₹${holding.stock.currentPrice.toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSubMetric('Invested', '₹${holding.investedValue.toStringAsFixed(2)}'),
                    _buildSubMetric(
                      'P&L',
                      '${isProfit ? '+' : ''}₹${holding.pnl.toStringAsFixed(2)}',
                      valueColor: color,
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

  Widget _buildSubMetric(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 10),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
