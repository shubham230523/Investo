import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/stock_provider.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/utils/responsive_layout.dart';
import '../home/widgets/market_index_card.dart';
import '../home/widgets/stock_mini_card.dart';
import '../home/widgets/section_header.dart';
import './widgets/sector_card.dart';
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
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(stocksProvider);
            ref.invalidate(indicesProvider);
            await Future.delayed(const Duration(seconds: 1));
          },
          child: () {
            // Check if we have data to show while loading
            if (stocksAsync.hasValue) {
              final stocks = stocksAsync.value!;
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Market Indices - Preserve Data
                    if (indicesAsync.hasValue)
                      Column(
                        children: [
                          const SectionHeader(title: 'Market Indices'),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 110,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: indicesAsync.value!.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (context, index) => MarketIndexCard(index: indicesAsync.value![index]),
                            ),
                          ),
                        ],
                      )
                    else if (indicesAsync.isLoading)
                      Column(
                        children: [
                          const SectionHeader(title: 'Market Indices'),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 110,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: 3,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (_, __) => const ShimmerLoading(width: 150, height: 110),
                            ),
                          ),
                        ],
                      ),

                    const SizedBox(height: 32),

                    // Sector Performance
                    const SectionHeader(title: 'Sector Performance'),
                    const SizedBox(height: 16),
                    _buildSectorPerformance(),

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
              );
            } else if (stocksAsync.isLoading) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Column(
                  children: [
                    const ShimmerLoading(width: double.infinity, height: 100),
                    const SizedBox(height: 32),
                    const ShimmerLoading(width: double.infinity, height: 90),
                    const SizedBox(height: 32),
                    _buildStockShimmer('Top Gainers'),
                    const SizedBox(height: 32),
                    _buildStockShimmer('Top Losers'),
                  ],
                ),
              );
            } else {
              return const AppErrorWidget(message: 'Failed to load market data');
            }
          }(),
        ),
      ),
    );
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

  Widget _buildStockShimmer(String title) {
    return Column(
      children: [
        SectionHeader(title: title),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, __) => const ShimmerLoading(width: 140, height: 130),
          ),
        ),
      ],
    );
  }
}
