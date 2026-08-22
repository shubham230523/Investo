import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/stock_provider.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/utils/responsive_layout.dart';
import '../home/widgets/market_index_card.dart';
import '../home/widgets/stock_mini_card.dart';
import '../home/widgets/section_header.dart';
import './widgets/sector_card.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../models/stock.dart';

class MarketsScreen extends ConsumerWidget {
  const MarketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocksAsync = ref.watch(stocksProvider);
    final indicesAsync = ref.watch(indicesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Markets'),
      ),
      body: MaxWidthContainer(
        child: stocksAsync.when(
          data: (stocks) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Market Indices
              indicesAsync.when(
                data: (indices) => Column(
                  children: [
                    const SectionHeader(title: 'Market Indices'),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: indices.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) => MarketIndexCard(index: indices[index]),
                      ),
                    ),
                  ],
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 32),

              // Sector Performance
              const SectionHeader(title: 'Sector Performance'),
              const SizedBox(height: 16),
              _buildSectorPerformance(),

              const SizedBox(height: 32),

              // IPOs
              _buildIPOSection(context),

              const SizedBox(height: 32),

              // Mutual Funds
              _buildMFSection(context),

              const SizedBox(height: 32),

              // Top Gainers
              _buildStockSection(
                context,
                'Top Gainers',
                [...stocks]..sort((a, b) => b.changePercentage.compareTo(a.changePercentage)),
              ),

              const SizedBox(height: 32),

              // Top Losers
              _buildStockSection(
                context,
                'Top Losers',
                [...stocks]..sort((a, b) => a.changePercentage.compareTo(b.changePercentage)),
              ),

              const SizedBox(height: 32),

              // Most Active
              _buildStockSection(
                context,
                'Most Active',
                [...stocks]..sort((a, b) => b.volume.compareTo(a.volume)),
              ),

              const SizedBox(height: 32),

              // 52 Week High
              _buildStockSection(
                context,
                '52 Week High',
                stocks.where((s) => s.currentPrice >= s.high52Week * 0.98).toList(),
              ),

              const SizedBox(height: 32),

              // 52 Week Low
              _buildStockSection(
                context,
                '52 Week Low',
                stocks.where((s) => s.currentPrice <= s.low52Week * 1.02).toList(),
              ),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
        loading: () => const LoadingWidget(),
        error: (err, _) => const AppErrorWidget(message: 'Failed to load market data'),
      ),
    ));
  }

  Widget _buildSectorPerformance() {
    final sectors = [
      {'name': 'IT', 'perf': 1.25},
      {'name': 'Banking', 'perf': 0.85},
      {'name': 'Pharma', 'perf': -0.42},
      {'name': 'Auto', 'perf': 2.10},
      {'name': 'Energy', 'perf': 1.15},
      {'name': 'FMCG', 'perf': -0.15},
      {'name': 'Real Estate', 'perf': 1.80},
      {'name': 'Metals', 'perf': -1.20},
    ];

    return ResponsiveLayout(
      mobile: SizedBox(
        height: 90,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: sectors.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            return SectorCard(
              name: sectors[index]['name'] as String,
              performance: sectors[index]['perf'] as double,
            );
          },
        ),
      ),
      tablet: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.5,
        ),
        itemCount: sectors.length,
        itemBuilder: (context, index) => SectorCard(
          name: sectors[index]['name'] as String,
          performance: sectors[index]['perf'] as double,
        ),
      ),
      desktop: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.5,
        ),
        itemCount: sectors.length,
        itemBuilder: (context, index) => SectorCard(
          name: sectors[index]['name'] as String,
          performance: sectors[index]['perf'] as double,
        ),
      ),
    );
  }

  Widget _buildIPOSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(20),
        borderRadius: AppRadius.bM,
      ),
      child: Row(
        children: [
          const Icon(Icons.new_releases_outlined, color: AppColors.primary, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('IPO Discovery', style: AppTypography.labelLarge),
                Text('Explore new and upcoming IPOs', style: AppTypography.bodySmall),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => context.push('/ipo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(80, 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('View All', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildMFSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.accent.withAlpha(10),
        borderRadius: AppRadius.bM,
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance_outlined, color: AppColors.accent, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mutual Funds', style: AppTypography.labelLarge),
                Text('Invest in expert-managed portfolios', style: AppTypography.bodySmall),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => context.push('/mutual-funds'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              minimumSize: const Size(80, 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('View All', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildStockSection(BuildContext context, String title, List<Stock> stocks) {
    if (stocks.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        SectionHeader(
          title: title,
          onActionPressed: () {},
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: stocks.take(10).length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final stock = stocks[index];
              return StockMiniCard(
                stock: stock,
                onTap: () => context.push('/stock/${stock.symbol}'),
              );
            },
          ),
        ),
      ],
    );
  }
}
