import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers/mutual_fund_provider.dart';
import '../../models/mutual_fund.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/utils/responsive_layout.dart';

class MutualFundDetailsScreen extends ConsumerWidget {
  final String fundId;

  const MutualFundDetailsScreen({
    super.key,
    required this.fundId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fundAsync = ref.watch(mutualFundByIdProvider(fundId));

    return fundAsync.when(
      data: (fund) {
        if (fund == null) {
          return const Scaffold(
            body: Center(child: Text('Fund not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Fund Details'),
          ),
          body: MaxWidthContainer(
            maxWidth: 800,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(fund),
                  const SizedBox(height: 32),
                  _buildReturnsCard(fund),
                  const SizedBox(height: 32),
                  _buildDetailsGrid(fund),
                  const SizedBox(height: 32),
                  Text('Investment Objective', style: AppTypography.h3),
                  const SizedBox(height: 16),
                  Text(
                    'This fund aims to provide long-term capital appreciation by investing in a diversified portfolio of equity and equity-related instruments of companies across different sectors.',
                    style: AppTypography.bodyMedium.copyWith(
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          bottomNavigationBar: MaxWidthContainer(
            maxWidth: 800,
            child: _buildBottomAction(context, fund),
          ),
        );
      },
      loading: () => const Scaffold(body: LoadingWidget()),
      error: (err, _) => const Scaffold(body: AppErrorWidget(message: 'Error loading Fund details')),
    );
  }

  Widget _buildHeader(MutualFund fund) {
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
                  Text(fund.name, style: AppTypography.h2),
                  Text(fund.amc ?? '', style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                borderRadius: AppRadius.bS,
              ),
              child: Text(
                fund.category,
                style: AppTypography.labelSmall.copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            _RiskBadge(risk: fund.risk),
          ],
        ),
      ],
    );
  }

  Widget _buildReturnsCard(MutualFund fund) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(10),
        borderRadius: AppRadius.bM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Historical Returns', style: AppTypography.labelLarge),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ReturnItem(label: '1Y', value: '${fund.returns1Y}%'),
              _ReturnItem(label: '3Y', value: '${fund.returns3Y}%'),
              _ReturnItem(label: '5Y', value: '${fund.returns5Y}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsGrid(MutualFund fund) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Fund Information', style: AppTypography.h3),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _DetailRow(label: 'NAV', value: '₹${fund.nav.toStringAsFixed(2)}'),
            _DetailRow(label: 'Fund Size', value: '₹${fund.fundSize} Cr'),
            _DetailRow(label: 'Expense Ratio', value: '${fund.expenseRatio}%'),
            _DetailRow(label: 'Risk', value: fund.risk.name.toUpperCase()),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomAction(BuildContext context, MutualFund fund) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                child: const Text('ONE-TIME'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('START SIP'),
              ),
            ),
          ],
        ),
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: AppRadius.bS,
      ),
      child: Text(
        risk.name.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(color: color),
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

class _ReturnItem extends StatelessWidget {
  final String label;
  final String value;
  const _ReturnItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppColors.success)),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
        Text(value, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
