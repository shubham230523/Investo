import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/stock_provider.dart';
import '../../app/providers/watchlist_provider.dart';
import '../../app/providers/price_alert_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../models/stock.dart';
import '../../models/watchlist.dart';
import '../../models/price_alert.dart';
import '../../core/utils/responsive_layout.dart';
import './widgets/stock_chart.dart';
import 'package:intl/intl.dart';

class StockDetailsScreen extends ConsumerWidget {
  final String stockSymbol;

  const StockDetailsScreen({
    super.key,
    required this.stockSymbol,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockAsync = ref.watch(stockBySymbolProvider(stockSymbol));

    return stockAsync.when(
      data: (stock) {
        if (stock == null) {
          return const Scaffold(
            body: Center(child: Text('Stock not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(stock.symbol),
            actions: [
              IconButton(
                tooltip: 'Add Price Alert',
                icon: const Icon(Icons.notification_add_outlined),
                onPressed: () => _showCreateAlert(context, ref, stock),
              ),
              IconButton(
                tooltip: 'Share stock details',
                icon: const Icon(Icons.share_outlined),
                onPressed: () {},
              ),
              _WatchlistButton(stock: stock),
            ],
          ),
          body: MaxWidthContainer(
            child: Column(
              children: [
                Expanded(
                  child: ResponsiveLayout(
                    mobile: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.m),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StockHeader(stock: stock),
                          const SizedBox(height: 24),
                          StockChart(symbol: stock.symbol, isUp: stock.isUp),
                          const SizedBox(height: 32),
                          _StockPerformance(stock: stock),
                          const SizedBox(height: 32),
                          _StockStats(stock: stock),
                          const SizedBox(height: 32),
                          _AboutCompany(stock: stock),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                    desktop: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.l),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _StockHeader(stock: stock),
                                const SizedBox(height: 24),
                                StockChart(symbol: stock.symbol, isUp: stock.isUp),
                                const SizedBox(height: 32),
                                _AboutCompany(stock: stock),
                              ],
                            ),
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          flex: 2,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.l),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _StockPerformance(stock: stock),
                                const SizedBox(height: 32),
                                _StockStats(stock: stock),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _BottomActionBar(stock: stock),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: LoadingWidget()),
      error: (err, _) => const Scaffold(body: AppErrorWidget(message: 'Error loading stock details')),
    );
  }

  void _showCreateAlert(BuildContext context, WidgetRef ref, Stock stock) {
    final controller = TextEditingController(text: stock.currentPrice.toStringAsFixed(2));
    AlertCondition condition = AlertCondition.greaterThan;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Set Alert for ${stock.symbol}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Notify me when price is'),
              const SizedBox(height: 16),
              DropdownButton<AlertCondition>(
                value: condition,
                isExpanded: true,
                onChanged: (val) => setState(() => condition = val!),
                items: const [
                  DropdownMenuItem(value: AlertCondition.greaterThan, child: Text('Greater than')),
                  DropdownMenuItem(value: AlertCondition.lessThan, child: Text('Less than')),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixText: '₹',
                  labelText: 'Target Price',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                final price = double.tryParse(controller.text);
                if (price != null) {
                  ref.read(priceAlertProvider.notifier).createAlert(
                    symbol: stock.symbol,
                    targetPrice: price,
                    condition: condition,
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Alert set successfully')),
                  );
                }
              },
              child: const Text('Set Alert'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockHeader extends StatelessWidget {
  final Stock stock;

  const _StockHeader({required this.stock});

  @override
  Widget build(BuildContext context) {
    final isUp = stock.isUp;
    final color = isUp ? AppColors.stockUp : AppColors.stockDown;
    final trendIcon = isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.name,
                    style: AppTypography.h2,
                  ),
                  Text(
                    stock.sector,
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(20),
                borderRadius: AppRadius.bS,
              ),
              child: const Text(
                'LIVE',
                style: TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${stock.currentPrice.toStringAsFixed(2)}',
                style: AppTypography.h1.copyWith(fontSize: 32),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(trendIcon, size: 16, color: color),
                    const SizedBox(width: 2),
                    Text(
                      '${isUp ? '+' : ''}${stock.change.toStringAsFixed(2)} (${stock.changePercentage.toStringAsFixed(2)}%)',
                      style: AppTypography.bodyLarge.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StockPerformance extends StatelessWidget {
  final Stock stock;

  const _StockPerformance({required this.stock});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Performance', style: AppTypography.h3),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _PerfItem(label: 'Open', value: '₹${stock.openPrice.toStringAsFixed(2)}'),
            _PerfItem(label: 'Prev. Close', value: '₹${stock.prevClosePrice.toStringAsFixed(2)}'),
            _PerfItem(label: 'Day High', value: '₹${stock.highPrice.toStringAsFixed(2)}'),
            _PerfItem(label: 'Day Low', value: '₹${stock.lowPrice.toStringAsFixed(2)}'),
          ],
        ),
      ],
    );
  }
}

class _PerfItem extends StatelessWidget {
  final String label;
  final String value;

  const _PerfItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _StockStats extends StatelessWidget {
  final Stock stock;

  const _StockStats({required this.stock});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Key Statistics', style: AppTypography.h3),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _StatItem(label: 'Market Cap', value: _formatMarketCap(stock.marketCap)),
            _StatItem(label: 'P/E Ratio', value: stock.peRatio.toStringAsFixed(2)),
            _StatItem(label: 'P/B Ratio', value: stock.pbRatio.toStringAsFixed(2)),
            _StatItem(label: 'EPS (TTM)', value: stock.eps.toStringAsFixed(2)),
            _StatItem(label: 'Div. Yield', value: '${stock.dividendYield.toStringAsFixed(2)}%'),
            _StatItem(label: 'ROE', value: '${stock.roe.toStringAsFixed(2)}%'),
            _StatItem(label: 'ROCE', value: '${stock.roce.toStringAsFixed(2)}%'),
            _StatItem(label: 'Debt/Equity', value: stock.debtToEquity.toStringAsFixed(2)),
            _StatItem(label: '52W High', value: '₹${stock.high52Week.toStringAsFixed(2)}'),
            _StatItem(label: '52W Low', value: '₹${stock.low52Week.toStringAsFixed(2)}'),
            _StatItem(label: 'Face Value', value: '₹${stock.faceValue.toStringAsFixed(2)}'),
            _StatItem(label: 'Volume', value: NumberFormat.compact().format(stock.volume)),
          ],
        ),
      ],
    );
  }

  String _formatMarketCap(double value) {
    return '₹${NumberFormat.compact().format(value * 10000000)}';
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _AboutCompany extends StatelessWidget {
  final Stock stock;

  const _AboutCompany({required this.stock});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('About Company', style: AppTypography.h3),
        const SizedBox(height: 16),
        Text(
          stock.description,
          style: AppTypography.bodyMedium.copyWith(height: 1.6, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _WatchlistButton extends ConsumerWidget {
  final Stock stock;

  const _WatchlistButton({required this.stock});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistProvider);
    final isInAny = ref.watch(watchlistProvider.notifier).isStockInAnyWatchlist(stock.symbol);

    return IconButton(
      tooltip: 'Manage in watchlists',
      icon: Icon(
        isInAny ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        color: isInAny ? AppColors.primary : null,
      ),
      onPressed: () => _showWatchlistSelection(context, ref, watchlists),
    );
  }

  void _showWatchlistSelection(BuildContext context, WidgetRef ref, List<Watchlist> watchlists) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.bL),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add to Watchlist', style: AppTypography.h3),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: watchlists.length,
                  itemBuilder: (context, index) {
                    final wl = watchlists[index];
                    final isAdded = wl.symbols.contains(stock.symbol);
                    return ListTile(
                      title: Text(wl.name),
                      trailing: Icon(
                        isAdded ? Icons.check_circle_rounded : Icons.circle_outlined,
                        color: isAdded ? AppColors.primary : null,
                        semanticLabel: isAdded ? 'Included' : 'Not included',
                      ),
                      onTap: () {
                        ref.read(watchlistProvider.notifier).toggleStock(wl.id, stock.symbol);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _showCreateWatchlist(context, ref);
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create New Watchlist'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showCreateWatchlist(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Watchlist'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Watchlist Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                ref.read(watchlistProvider.notifier).createWatchlist(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final Stock stock;

  const _BottomActionBar({required this.stock});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark(context) ? 50 : 20),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: MaxWidthContainer(
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'Sell ${stock.symbol}',
                  button: true,
                  child: OutlinedButton(
                    onPressed: () => context.push('/sell/${stock.symbol}'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.stockDown,
                      side: const BorderSide(color: AppColors.stockDown, width: 1.5),
                    ),
                    child: const Text('SELL'),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Semantics(
                  label: 'Buy ${stock.symbol}',
                  button: true,
                  child: ElevatedButton(
                    onPressed: () => context.push('/buy/${stock.symbol}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.stockUp,
                    ),
                    child: const Text('BUY'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;
}
