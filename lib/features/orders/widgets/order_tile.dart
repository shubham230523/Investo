import 'package:flutter/material.dart';
import '../../../models/order.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class OrderTile extends StatelessWidget {
  final Order order;

  const OrderTile({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? AppColors.stockUp : AppColors.stockDown;
    final statusColor = _getStatusColor(order.status);
    
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    return Semantics(
      label: 'Order for ${order.stockSymbol}. ${order.side.name} order of ${order.quantity.toInt()} shares at ₹${order.price.toStringAsFixed(2)}. Status: ${order.status.name}.',
      button: true,
      onTap: () => context.push('/orders/${order.id}'),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: () => context.push('/orders/${order.id}'),
          borderRadius: AppRadius.bM,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: sideColor.withAlpha(20),
                            borderRadius: AppRadius.bXs,
                          ),
                          child: Text(
                            order.side.name.toUpperCase(),
                            style: AppTypography.labelSmall.copyWith(color: sideColor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          order.stockSymbol,
                          style: AppTypography.labelLarge,
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withAlpha(20),
                        borderRadius: AppRadius.bXs,
                      ),
                      child: Text(
                        order.status.name.toUpperCase(),
                        style: AppTypography.labelSmall.copyWith(color: statusColor),
                      ),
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
                    _buildMetric('Qty', order.quantity.toInt().toString()),
                    _buildMetric('Price', '₹${order.price.toStringAsFixed(2)}'),
                    _buildMetric('Total', '₹${(order.quantity * order.price).toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dateFormat.format(order.createdAt),
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 10),
                    ),
                    Text(
                      order.type.name.toUpperCase(),
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 10),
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

  Widget _buildMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 10),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.completed:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.textSecondary;
      case OrderStatus.failed:
        return AppColors.error;
    }
  }
}
