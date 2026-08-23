import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/auth_provider.dart';
import '../../app/providers/stock_provider.dart';
import '../../app/providers/watchlist_provider.dart';
import '../../app/providers/notification_provider.dart';
import '../../app/providers/news_provider.dart';
import '../../app/providers/ipo_provider.dart';
import '../../app/providers/mutual_fund_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/widgets/shimmer_loading.dart';
import 'widgets/portfolio_summary_card.dart';
import 'widgets/market_index_card.dart';
import 'widgets/stock_mini_card.dart';
import 'widgets/section_header.dart';
import '../../core/utils/responsive_layout.dart';
import '../../models/stock.dart';
import '../../models/news_article.dart';
import '../../models/ipo.dart';
import '../../models/mutual_fund.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final portfolioAsync = ref.watch(portfolioProvider);
    final stocksAsync = ref.watch(stocksProvider);
    final indicesAsync = ref.watch(indicesProvider);
    final watchlists = ref.watch(watchlistProvider);
    final watchlistAsync = watchlists.isNotEmpty 
        ? ref.watch(watchlistStocksProvider(watchlists.first.id))
        : const AsyncValue.data(<Stock>[]);
    final newsAsync = ref.watch(newsListProvider);
    final iposAsync = ref.watch(ipoListProvider);
    final fundsAsync = ref.watch(mutualFundListProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      body: MaxWidthContainer(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(portfolioProvider);
            ref.invalidate(stocksProvider);
            ref.invalidate(indicesProvider);
            ref.invalidate(newsListProvider);
            ref.invalidate(ipoListProvider);
            ref.invalidate(mutualFundListProvider);
            await Future.delayed(const Duration(seconds: 1));
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
          SliverAppBar(
            floating: true,
            pinned: true,
            expandedHeight: 80,
            title: Row(
              children: [
                GestureDetector(
                  onTap: () => context.go('/profile'),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withAlpha(20),
                    child: const Icon(Icons.person_rounded, color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Good Morning,',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                    Text(
                      user?.name.split(' ').first ?? 'Investor',
                      style: AppTypography.h3,
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded),
                    onPressed: () => context.push('/profile/notifications'),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 12,
                          minHeight: 12,
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 7,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),
                
                // Portfolio Summary
                portfolioAsync.when(
                  data: (portfolio) => PortfolioSummaryCard(
                    portfolio: portfolio,
                    onViewPortfolio: () => context.go('/portfolio'),
                    onAddMoney: () {},
                  ),
                  loading: () => const ShimmerLoading(width: double.infinity, height: 180),
                  error: (err, _) => const AppErrorWidget(message: 'Failed to load portfolio'),
                ),
                
                const SizedBox(height: 32),

                // Market Indices
                indicesAsync.when(
                  data: (indices) => Column(
                    children: [
                      const SectionHeader(title: 'Market Indices'),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 110,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: indices.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) => MarketIndexCard(index: indices[index]),
                        ),
                      ),
                    ],
                  ),
                  loading: () => Column(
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
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 32),

                // Watchlist
                watchlistAsync.when(
                  data: (stocks) => stocks.isEmpty 
                    ? const SizedBox.shrink()
                    : Column(
                        children: [
                          SectionHeader(
                            title: 'Your Watchlist',
                            onActionPressed: () => context.push('/profile/watchlist'),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 130,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: stocks.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (context, index) => StockMiniCard(
                                stock: stocks[index],
                                onTap: () => context.push('/stock/${stocks[index].symbol}'),
                              ),
                            ),
                          ),
                        ],
                      ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 32),

                // Stock Sections (Gainers, Losers, etc.)
                stocksAsync.when(
                  data: (allStocks) {
                    final gainers = [...allStocks]..sort((a, b) => b.changePercentage.compareTo(a.changePercentage));
                    final losers = [...allStocks]..sort((a, b) => a.changePercentage.compareTo(b.changePercentage));
                    final active = [...allStocks]..sort((a, b) => b.volume.compareTo(a.volume));

                    return Column(
                      children: [
                        _buildStockHorizontalList(context, 'Top Gainers', gainers.take(6).toList()),
                        const SizedBox(height: 32),
                        _buildStockHorizontalList(context, 'Top Losers', losers.take(6).toList()),
                        const SizedBox(height: 32),
                        _buildStockHorizontalList(context, 'Most Active', active.take(6).toList()),
                      ],
                    );
                  },
                  loading: () => Column(
                    children: [
                      _buildStockShimmer('Top Gainers'),
                      const SizedBox(height: 32),
                      _buildStockShimmer('Top Losers'),
                    ],
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 32),

                // Market News
                newsAsync.when(
                  data: (news) => Column(
                    children: [
                      const SectionHeader(title: 'Market News'),
                      const SizedBox(height: 16),
                      ...news.map((item) => _buildNewsTile(context, item)),
                    ],
                  ),
                  loading: () => Column(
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
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 32),

                // IPOs
                iposAsync.when(
                  data: (ipos) => Column(
                    children: [
                      SectionHeader(
                        title: 'Upcoming IPOs',
                        onActionPressed: () => context.push('/ipo'),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: ipos.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) => _buildIPOCard(context, ipos[index]),
                        ),
                      ),
                    ],
                  ),
                  loading: () => Column(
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
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 32),

                // Mutual Funds
                fundsAsync.when(
                  data: (funds) => Column(
                    children: [
                      const SectionHeader(title: 'Popular Mutual Funds'),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 120,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: funds.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) => _buildFundCard(context, funds[index]),
                        ),
                      ),
                    ],
                  ),
                  loading: () => Column(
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
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 48),
              ]),
            ),
          ),
        ],
      ),
    )));
  }

  Widget _buildStockHorizontalList(BuildContext context, String title, List<Stock> stocks) {
    return Column(
      children: [
        SectionHeader(title: title, onActionPressed: () {}),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: stocks.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) => StockMiniCard(
              stock: stocks[index],
              onTap: () => context.push('/stock/${stocks[index].symbol}'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewsTile(BuildContext context, NewsArticle news) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => context.push('/news/${news.id}'),
        contentPadding: const EdgeInsets.all(12),
        title: Text(
          news.title,
          style: AppTypography.labelLarge,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Text(
                news.source,
                style: AppTypography.bodySmall.copyWith(color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              Text(
                '• 2h ago',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        trailing: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.divider.withAlpha(50),
            borderRadius: AppRadius.bS,
          ),
          child: const Icon(Icons.article_outlined, color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _buildIPOCard(BuildContext context, IPO ipo) {
    return GestureDetector(
      onTap: () => context.push('/ipo/${ipo.id}'),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: AppRadius.bM,
          border: Border.all(color: Theme.of(context).dividerColor.withAlpha(50)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(ipo.companyName, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(ipo.priceRange, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(ipo.subscriptionStatus, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildFundCard(BuildContext context, MutualFund fund) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: AppRadius.bM,
        border: Border.all(color: Theme.of(context).dividerColor.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fund.name, style: AppTypography.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(fund.category, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${fund.returns3Y}% (3Y)', style: AppTypography.bodySmall.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.warning.withAlpha(20),
                  borderRadius: AppRadius.bXs,
                ),
                child: Text(fund.risk.name.toUpperCase(), style: AppTypography.bodySmall.copyWith(color: AppColors.warning, fontSize: 10)),
              ),
            ],
          ),
        ],
      ),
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
