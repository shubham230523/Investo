import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../constants/app_typography.dart';

class TradeSuccessSheet extends StatelessWidget {
  final String symbol;
  final String side;
  final double quantity;

  const TradeSuccessSheet({
    super.key,
    required this.symbol,
    required this.side,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    final actionVerb = side.toLowerCase() == 'buy' ? 'bought' : 'sold';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.success.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: AppColors.success,
              size: 48,
            ),
          ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack).fadeIn(),
          const SizedBox(height: 24),
          Text(
            'Order Successful!',
            style: AppTypography.h2,
          ).animate().fadeIn(delay: 200.ms).moveY(begin: 10, end: 0),
          const SizedBox(height: 12),
          Text(
            'You have successfully $actionVerb ${quantity.toInt()} shares of $symbol.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary),
          ).animate().fadeIn(delay: 400.ms).moveY(begin: 10, end: 0),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.bM),
            ),
            child: const Text('DONE'),
          ).animate().fadeIn(delay: 600.ms),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
