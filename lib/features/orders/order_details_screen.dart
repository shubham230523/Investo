import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers/trade_provider.dart';
import '../../models/order.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';

class OrderDetailsScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.where((o) => o.id == orderId).firstOrNull;

    if (order == null) {
      return const Scaffold(
        body: Center(child: Text('Order not found')),
      );
    }

    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? AppColors.stockUp : AppColors.stockDown;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm:ss a');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(order),
            const SizedBox(height: 24),
            _buildDetailSection('Order Info', [
              _DetailRow('Stock', order.stockSymbol),
              _DetailRow('Side', order.side.name.toUpperCase(), valueColor: sideColor),
              _DetailRow('Order ID', order.id),
              _DetailRow('Created At', dateFormat.format(order.createdAt)),
              if (order.executedAt != null)
                _DetailRow('Executed At', dateFormat.format(order.executedAt!)),
            ]),
            const SizedBox(height: 24),
            _buildDetailSection('Order Details', [
              _DetailRow('Type', order.type.name.toUpperCase()),
              _DetailRow('Quantity', order.quantity.toInt().toString()),
              _DetailRow('Price', '₹${order.price.toStringAsFixed(2)}'),
              _DetailRow('Total Amount', '₹${(order.quantity * order.price).toStringAsFixed(2)}', isBold: true),
            ]),
            const SizedBox(height: 48),
            if (order.status == OrderStatus.pending)
              ElevatedButton(
                onPressed: () => _showCancelConfirmation(context, ref),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                ),
                child: const Text('CANCEL ORDER'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(Order order) {
    final statusColor = _getStatusColor(order.status);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(10),
        borderRadius: AppRadius.bM,
        border: Border.all(color: statusColor.withAlpha(30)),
      ),
      child: Column(
        children: [
          Icon(Icons.info_outline_rounded, color: statusColor, size: 48),
          const SizedBox(height: 12),
          Text(
            order.status.name.toUpperCase(),
            style: AppTypography.h3.copyWith(color: statusColor),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }

  void _showCancelConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('No')),
          TextButton(
            onPressed: () {
              ref.read(ordersProvider.notifier).cancelOrder(orderId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Order cancelled successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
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

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _DetailRow(this.label, this.value, {this.valueColor, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: valueColor,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
