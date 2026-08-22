import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers/trade_provider.dart';
import '../../models/order.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/widgets/empty_widget.dart';
import '../../core/utils/responsive_layout.dart';
import './widgets/order_tile.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orders'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Open'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: MaxWidthContainer(
          maxWidth: 800,
          child: TabBarView(
            children: [
              _OrdersList(
                orders: orders.where((o) => o.status == OrderStatus.pending).toList(),
                emptyTitle: 'No Open Orders',
                emptyMessage: 'You have no active pending orders at the moment.',
              ),
              _OrdersList(
                orders: orders.where((o) => o.status == OrderStatus.completed).toList(),
                emptyTitle: 'No Completed Orders',
                emptyMessage: 'Your completed trades will appear here.',
              ),
              _OrdersList(
                orders: orders.where((o) => o.status == OrderStatus.cancelled || o.status == OrderStatus.failed).toList(),
                emptyTitle: 'No History',
                emptyMessage: 'Cancelled or failed orders will be listed here.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  final List<Order> orders;
  final String emptyTitle;
  final String emptyMessage;

  const _OrdersList({
    required this.orders,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyWidget(
        title: emptyTitle,
        message: emptyMessage,
        icon: Icons.assignment_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.m),
      itemCount: orders.length,
      itemBuilder: (context, index) => OrderTile(order: orders[index]),
    );
  }
}
