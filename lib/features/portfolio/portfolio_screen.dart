import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/stock_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/widgets/empty_widget.dart';
import '../../core/utils/responsive_layout.dart';
import './widgets/portfolio_header.dart';
import './widgets/portfolio_chart.dart';
import './widgets/allocation_section.dart';
import './widgets/holding_list_item.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolioAsync = ref.watch(portfolioProvider);
    final portfolioService = ref.watch(portfolioServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/profile/transactions'),
          ),
        ],
      ),
      body: () {
        if (portfolioAsync.hasValue) {
          final portfolio = portfolioAsync.value!;
          if (portfolio.holdings.isEmpty) {
            return const EmptyWidget(
              title: 'No Holdings Yet',
              message: 'Start investing to see your portfolio grow.',
              icon: Icons.pie_chart_outline_rounded,
            );
          }

          return MaxWidthContainer(
            child: ResponsiveLayout(
              mobile: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PortfolioHeader(portfolio: portfolio),
                    const SizedBox(height: 32),
                    const PortfolioChart(),
                    const SizedBox(height: 32),
                    AllocationSection(
                      portfolio: portfolio,
                      service: portfolioService,
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Your Holdings', style: AppTypography.h3),
                        Text(
                          '${portfolio.holdings.length} Stocks',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...portfolio.holdings.map((holding) => HoldingListItem(holding: holding)),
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
                          PortfolioHeader(portfolio: portfolio),
                          const SizedBox(height: 32),
                          const PortfolioChart(),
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
                          AllocationSection(
                            portfolio: portfolio,
                            service: portfolioService,
                          ),
                          const SizedBox(height: 32),
                          Text('Your Holdings', style: AppTypography.h3),
                          const SizedBox(height: 16),
                          ...portfolio.holdings.map((holding) => HoldingListItem(holding: holding)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (portfolioAsync.isLoading) {
          return const SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.m),
            child: Column(
              children: [
                ShimmerLoading(width: double.infinity, height: 150),
                SizedBox(height: 32),
                ShimmerLoading(width: double.infinity, height: 200),
                SizedBox(height: 32),
                ShimmerLoading(width: double.infinity, height: 100),
              ],
            ),
          );
        } else {
          return const AppErrorWidget(message: 'Failed to load portfolio');
        }
      }(),
    );
  }
}
