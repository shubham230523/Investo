import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers/mutual_fund_provider.dart';
import '../../models/mutual_fund.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/widgets/empty_widget.dart';
import '../../core/utils/responsive_layout.dart';

class MutualFundListScreen extends ConsumerWidget {
  const MutualFundListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fundsAsync = ref.watch(mutualFundListProvider);

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mutual Funds'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Popular'),
              Tab(text: 'Large Cap'),
              Tab(text: 'Mid Cap'),
              Tab(text: 'Small Cap'),
              Tab(text: 'Index Funds'),
              Tab(text: 'Debt Funds'),
            ],
          ),
        ),
        body: MaxWidthContainer(
          maxWidth: 800,
          child: fundsAsync.when(
            data: (funds) => TabBarView(
              children: [
                _FundList(funds: funds.where((f) => f.category == 'Popular').toList()),
                _FundList(funds: funds.where((f) => f.category == 'Large Cap').toList()),
                _FundList(funds: funds.where((f) => f.category == 'Mid Cap').toList()),
                _FundList(funds: funds.where((f) => f.category == 'Small Cap').toList()),
                _FundList(funds: funds.where((f) => f.category == 'Index Funds').toList()),
                _FundList(funds: funds.where((f) => f.category == 'Debt Funds').toList()),
              ],
            ),
            loading: () => const LoadingWidget(),
            error: (err, _) => const AppErrorWidget(message: 'Failed to load Mutual Funds'),
          ),
        ),
      ),
    );
  }
}

class _FundList extends StatelessWidget {
  final List<MutualFund> funds;

  const _FundList({required this.funds});

  @override
  Widget build(BuildContext context) {
    if (funds.isEmpty) {
      return const EmptyWidget(
        title: 'No Funds Found',
        message: 'There are no mutual funds in this category at the moment.',
        icon: Icons.account_balance_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.m),
      itemCount: funds.length,
      itemBuilder: (context, index) {
        final fund = funds[index];
        return _FundTile(fund: fund);
      },
    );
  }
}

class _FundTile extends StatelessWidget {
  final MutualFund fund;

  const _FundTile({required this.fund});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${fund.name} mutual fund, by ${fund.amc}. NAV ₹${fund.nav.toStringAsFixed(2)}, three year returns ${fund.returns3Y}%. Risk level is ${fund.risk.name}.',
      button: true,
      onTap: () => context.push('/mutual-fund/${fund.id}'),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: InkWell(
          onTap: () => context.push('/mutual-fund/${fund.id}'),
          borderRadius: AppRadius.bM,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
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
                            fund.name,
                            style: AppTypography.labelLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            fund.amc ?? '',
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    _RiskBadge(risk: fund.risk),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMetric('NAV', '₹${fund.nav.toStringAsFixed(2)}'),
                    _buildMetric('3Y Return', '${fund.returns3Y}%', valueColor: AppColors.success),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 10),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _RiskBadge extends StatelessWidget {
  final RiskLevel risk;
  const _RiskBadge({required this.risk});

  @override
  Widget build(BuildContext context) {
    final color = _getRiskColor(risk);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: AppRadius.bS,
      ),
      child: Text(
        risk.name.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(color: color, fontSize: 8),
      ),
    );
  }

  Color _getRiskColor(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.low: return AppColors.success;
      case RiskLevel.moderate: return AppColors.warning;
      case RiskLevel.high: return AppColors.error;
      case RiskLevel.veryHigh: return Colors.red.shade900;
    }
  }
}
