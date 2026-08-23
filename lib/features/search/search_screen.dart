import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/search_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/utils/responsive_layout.dart';
import '../../models/stock.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    ref.read(searchQueryProvider.notifier).state = query;
  }

  void _onStockTap(Stock stock) {
    ref.read(recentSearchesProvider.notifier).add(stock.symbol);
    context.push('/stock/${stock.symbol}');
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final recentSearches = ref.watch(recentSearchesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: MaxWidthContainer(
        maxWidth: 800,
        child: Column(
          children: [
            Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: SearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
              hintText: 'Search stocks, ETFs, mutual funds...',
              leading: const Icon(Icons.search_rounded),
              trailing: [
                if (query.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged('');
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: query.isEmpty
                ? _buildInitialView(recentSearches, isDark)
                : _buildResultsView(searchResults),
          ),
        ],
      ),
    ));
  }

  Widget _buildInitialView(List<String> recent, bool isDark) {
    final popular = ['RELIANCE', 'TCS', 'AAPL', 'NVDA', 'ZOMATO', 'INFY'];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      children: [
        if (recent.isNotEmpty) ...[
          _buildHeader('Recent Searches', onAction: () {
            ref.read(recentSearchesProvider.notifier).clear();
          }, actionLabel: 'Clear All'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: recent.map((s) => _buildChip(s)).toList(),
          ),
          const SizedBox(height: 32),
        ],
        _buildHeader('Popular Searches'),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: popular.map((s) => _buildChip(s)).toList(),
        ),
      ],
    );
  }

  Widget _buildHeader(String title, {VoidCallback? onAction, String? actionLabel}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTypography.labelLarge),
        if (onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel ?? '',
              style: AppTypography.labelMedium.copyWith(color: AppColors.primary),
            ),
          ),
      ],
    );
  }

  Widget _buildChip(String label) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        _searchController.text = label;
        _onSearchChanged(label);
      },
      shape: RoundedRectangleBorder(borderRadius: AppRadius.bFull),
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildResultsView(AsyncValue<List<Stock>> results) {
    return results.when(
      data: (stocks) {
        if (stocks.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded, size: 64, color: AppColors.textSecondary),
                SizedBox(height: 16),
                Text('No results found'),
              ],
            ),
          );
        }
        return ListView.separated(
          itemCount: stocks.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final stock = stocks[index];
            return ListTile(
              onTap: () => _onStockTap(stock),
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
              subtitle: Text(stock.name, style: AppTypography.bodySmall),
              trailing: Column(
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
            );
          },
        );
      },
      loading: () => ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.m),
        itemCount: 5,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: ShimmerLoading(width: double.infinity, height: 60),
        ),
      ),
      error: (err, _) => const AppErrorWidget(message: 'Error searching stocks'),
    );
  }
}
