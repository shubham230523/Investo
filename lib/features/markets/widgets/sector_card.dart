import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';

class SectorCard extends StatelessWidget {
  final String name;
  final double performance;

  const SectorCard({
    super.key,
    required this.name,
    required this.performance,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = performance >= 0;
    final color = isUp ? AppColors.stockUp : AppColors.stockDown;
    final trendIcon = isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

    return Semantics(
      label: '$name sector performance is ${isUp ? 'up' : 'down'} by ${performance.toStringAsFixed(2)}%',
      child: Container(
        width: 120,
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              name,
              style: AppTypography.labelMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(trendIcon, size: 12, color: color),
                const SizedBox(width: 4),
                Text(
                  '${isUp ? '+' : ''}${performance.toStringAsFixed(2)}%',
                  style: AppTypography.bodyMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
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
