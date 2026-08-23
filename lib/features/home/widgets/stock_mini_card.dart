import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/stock.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';

class StockMiniCard extends StatelessWidget {
  final Stock stock;
  final VoidCallback onTap;

  const StockMiniCard({
    super.key,
    required this.stock,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = stock.isUp;
    final color = isUp ? AppColors.stockUp : AppColors.stockDown;
    final trendIcon = isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

    return Semantics(
      label: '${stock.name} (${stock.symbol}), currently priced at ₹${stock.currentPrice.toStringAsFixed(2)}, ${isUp ? 'up' : 'down'} by ${stock.changePercentage.toStringAsFixed(2)}%',
      button: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 140,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.symbol,
                    style: AppTypography.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    stock.name,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹${stock.currentPrice.toStringAsFixed(2)}',
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate(key: ValueKey(stock.currentPrice)).fadeIn(duration: 300.ms).shimmer(color: color.withAlpha(50)),
                  Row(
                    children: [
                      Icon(trendIcon, size: 12, color: color),
                      const SizedBox(width: 2),
                      Text(
                        '${isUp ? '+' : ''}${stock.changePercentage.toStringAsFixed(2)}%',
                        style: AppTypography.bodySmall.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95)),
      ),
    );
  }
}
