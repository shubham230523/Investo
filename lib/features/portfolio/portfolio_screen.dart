import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers/stock_provider.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdingsAsync = ref.watch(holdingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio'),
      ),
      body: holdingsAsync.when(
        data: (holdings) {
          final totalInvested = holdings.fold(0.0, (sum, item) => sum + item.investedValue);
          final totalCurrent = holdings.fold(0.0, (sum, item) => sum + item.currentValue);
          final totalReturns = totalCurrent - totalInvested;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.m),
            children: [
              _buildPortfolioSummary(context, totalInvested, totalCurrent, totalReturns),
              AppSpacing.vL,
              Text(
                'Your Holdings',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              AppSpacing.vM,
              ...holdings.map((holding) => _buildHoldingItem(context, holding)),
            ],
          );
        },
        loading: () => const LoadingWidget(),
        error: (err, stack) => AppErrorWidget(message: err.toString()),
      ),
    );
  }

  Widget _buildPortfolioSummary(
      BuildContext context, double invested, double current, double returns) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Value',
            style: TextStyle(color: Colors.white70),
          ),
          Text(
            '₹${current.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          AppSpacing.vL,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Invested', style: TextStyle(color: Colors.white70)),
                  Text(
                    '₹${invested.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Total Returns', style: TextStyle(color: Colors.white70)),
                  Text(
                    '${returns >= 0 ? '+' : ''}₹${returns.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: returns >= 0 ? Colors.greenAccent : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHoldingItem(BuildContext context, dynamic holding) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      child: ListTile(
        title: Text(holding.stock.symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${holding.quantity} shares'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('₹${holding.currentValue.toStringAsFixed(2)}'),
            Text(
              '${holding.totalReturns >= 0 ? '+' : ''}₹${holding.totalReturns.toStringAsFixed(2)}',
              style: TextStyle(
                color: holding.totalReturns >= 0 ? Colors.green : Colors.red,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
