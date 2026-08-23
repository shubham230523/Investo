import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/watchlist_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/widgets/empty_widget.dart';
import '../../core/utils/responsive_layout.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/stock.dart';
import '../../models/watchlist.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 0, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _updateTabController(int length) {
    if (_tabController.length != length) {
      final oldIndex = _tabController.index;
      _tabController.dispose();
      _tabController = TabController(
        length: length,
        vsync: this,
        initialIndex: length > 0 ? (oldIndex < length ? oldIndex : length - 1) : 0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final watchlists = ref.watch(watchlistProvider);
    _updateTabController(watchlists.length);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlist'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showCreateWatchlist(context),
          ),
          if (watchlists.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: () => _showWatchlistOptions(context, watchlists[_tabController.index]),
            ),
        ],
        bottom: watchlists.isEmpty
            ? null
            : TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: watchlists.map((wl) => Tab(text: wl.name)).toList(),
              ),
      ),
      body: watchlists.isEmpty
          ? const EmptyWidget(
              title: 'No Watchlists',
              message: 'Create a watchlist to track your favorite stocks.',
            )
          : MaxWidthContainer(
              maxWidth: 800,
              child: TabBarView(
                controller: _tabController,
                children: watchlists.map((wl) => _WatchlistStocksList(watchlist: wl)).toList(),
              ),
            ),
    );
  }

  void _showCreateWatchlist(BuildContext context) {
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

  void _showWatchlistOptions(BuildContext context, Watchlist wl) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Rename Watchlist'),
              onTap: () {
                Navigator.pop(context);
                _showRenameWatchlist(context, wl);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              title: const Text('Delete Watchlist', style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context, wl);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameWatchlist(BuildContext context, Watchlist wl) {
    final controller = TextEditingController(text: wl.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Watchlist'),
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
                ref.read(watchlistProvider.notifier).renameWatchlist(wl.id, controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Watchlist wl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Watchlist'),
        content: Text('Are you sure you want to delete "${wl.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(watchlistProvider.notifier).deleteWatchlist(wl.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _WatchlistStocksList extends ConsumerWidget {
  final Watchlist watchlist;

  const _WatchlistStocksList({required this.watchlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocksAsync = ref.watch(watchlistStocksProvider(watchlist.id));

    return stocksAsync.when(
      data: (stocks) {
        if (stocks.isEmpty) {
          return const EmptyWidget(
            title: 'Empty Watchlist',
            message: 'Add stocks from search or discovery.',
          );
        }

        return ReorderableListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: stocks.length,
          onReorderItem: (oldIndex, newIndex) {
            ref.read(watchlistProvider.notifier).reorderStocks(watchlist.id, oldIndex, newIndex);
          },
          itemBuilder: (context, index) {
            final stock = stocks[index];
            return _StockTile(
              key: ValueKey(stock.symbol),
              stock: stock,
              watchlistId: watchlist.id,
            );
          },
        );
      },
      loading: () => const LoadingWidget(),
      error: (err, _) => const AppErrorWidget(message: 'Error loading stocks'),
    );
  }
}

class _StockTile extends ConsumerWidget {
  final Stock stock;
  final String watchlistId;

  const _StockTile({
    super.key,
    required this.stock,
    required this.watchlistId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      onTap: () => context.push('/stock/${stock.symbol}'),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(20),
          borderRadius: AppRadius.bS,
        ),
        child: const Icon(Icons.business_rounded, color: AppColors.primary),
      ),
      title: Text(stock.symbol, style: AppTypography.labelLarge),
      subtitle: Text(stock.name, style: AppTypography.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${stock.currentPrice.toStringAsFixed(2)}',
                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '${stock.isUp ? '+' : ''}${stock.changePercentage.toStringAsFixed(2)}%',
                style: AppTypography.bodySmall.copyWith(
                  color: stock.isUp ? AppColors.stockUp : AppColors.stockDown,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          const Icon(Icons.drag_handle_rounded, color: AppColors.textSecondary, size: 20),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0);
  }
}
