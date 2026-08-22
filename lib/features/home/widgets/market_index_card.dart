import 'package:flutter/material.dart';
import '../../../models/market_index.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';

class MarketIndexCard extends StatelessWidget {
  final MarketIndex index;

  const MarketIndexCard({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final isUp = index.change >= 0;
    final color = isUp ? AppColors.stockUp : AppColors.stockDown;

    return Container(
      width: 150,
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: AppRadius.bM,
        border: Border.all(
          color: Theme.of(context).dividerColor.withAlpha(50),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            index.name,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            index.value.toStringAsFixed(2),
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${isUp ? '+' : ''}${index.change.toStringAsFixed(2)} (${index.changePercentage.toStringAsFixed(2)}%)',
            style: AppTypography.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
