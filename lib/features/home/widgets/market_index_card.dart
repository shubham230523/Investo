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
    final trendIcon = isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded;

    return Semantics(
      label: '${index.name} Index, value ${index.value.toStringAsFixed(2)}, ${isUp ? 'up' : 'down'} by ${index.changePercentage.toStringAsFixed(2)}%',
      child: Container(
        width: 160, // Increased slightly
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
          mainAxisSize: MainAxisSize.min, // Use min
          children: [
            Text(
              index.name,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11, // Slightly smaller label
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                index.value.toStringAsFixed(2),
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(trendIcon, size: 12, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${isUp ? '+' : ''}${index.changePercentage.toStringAsFixed(2)}%',
                    style: AppTypography.bodySmall.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
