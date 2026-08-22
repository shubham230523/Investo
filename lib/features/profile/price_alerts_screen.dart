import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers/price_alert_provider.dart';
import '../../models/price_alert.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/empty_widget.dart';

class PriceAlertsScreen extends ConsumerWidget {
  const PriceAlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(priceAlertProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Price Alerts'),
      ),
      body: alerts.isEmpty
          ? const EmptyWidget(
              title: 'No Alerts',
              message: 'Create alerts to get notified when stocks reach your target price.',
              icon: Icons.notifications_active_outlined,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.m),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final alert = alerts[index];
                return _AlertTile(alert: alert);
              },
            ),
    );
  }
}

class _AlertTile extends ConsumerWidget {
  final PriceAlert alert;

  const _AlertTile({required this.alert});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conditionIcon = alert.condition == AlertCondition.greaterThan 
        ? Icons.trending_up_rounded 
        : Icons.trending_down_rounded;
    
    final conditionText = alert.condition == AlertCondition.greaterThan ? '>' : '<';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: alert.isEnabled ? AppColors.primary.withAlpha(20) : AppColors.divider.withAlpha(50),
            shape: BoxShape.circle,
          ),
          child: Icon(
            conditionIcon,
            color: alert.isEnabled ? AppColors.primary : AppColors.textSecondary,
            size: 20,
          ),
        ),
        title: Text(
          '${alert.symbol} $conditionText ₹${alert.targetPrice.toStringAsFixed(2)}',
          style: AppTypography.labelLarge,
        ),
        subtitle: Text(
          alert.isTriggered ? 'Triggered' : (alert.isEnabled ? 'Active' : 'Disabled'),
          style: AppTypography.bodySmall.copyWith(
            color: alert.isTriggered ? AppColors.warning : AppColors.textSecondary,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch.adaptive(
              value: alert.isEnabled,
              onChanged: alert.isTriggered ? null : (_) => ref.read(priceAlertProvider.notifier).toggleAlert(alert.id),
              activeTrackColor: AppColors.primary,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
              onPressed: () => ref.read(priceAlertProvider.notifier).deleteAlert(alert.id),
            ),
          ],
        ),
      ),
    );
  }
}
