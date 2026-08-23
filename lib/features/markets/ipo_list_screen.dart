import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../app/providers/ipo_provider.dart';
import '../../models/ipo.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/widgets/empty_widget.dart';
import '../../core/utils/responsive_layout.dart';

class IPOListScreen extends ConsumerWidget {
  const IPOListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iposAsync = ref.watch(ipoListProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('IPOs'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Open'),
              Tab(text: 'Upcoming'),
              Tab(text: 'Closed'),
            ],
          ),
        ),
        body: MaxWidthContainer(
          maxWidth: 800,
          child: iposAsync.when(
            data: (ipos) => TabBarView(
              children: [
                _IPOList(ipos: ipos.where((i) => i.status == IPOStatus.open).toList()),
                _IPOList(ipos: ipos.where((i) => i.status == IPOStatus.upcoming).toList()),
                _IPOList(ipos: ipos.where((i) => i.status == IPOStatus.closed).toList()),
              ],
            ),
            loading: () => const LoadingWidget(),
            error: (err, _) => const AppErrorWidget(message: 'Failed to load IPOs'),
          ),
        ),
      ),
    );
  }
}

class _IPOList extends StatelessWidget {
  final List<IPO> ipos;

  const _IPOList({required this.ipos});

  @override
  Widget build(BuildContext context) {
    if (ipos.isEmpty) {
      return const EmptyWidget(
        title: 'No IPOs found',
        message: 'There are no IPOs in this category at the moment.',
        icon: Icons.new_releases_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.m),
      itemCount: ipos.length,
      itemBuilder: (context, index) {
        final ipo = ipos[index];
        return _IPOTile(ipo: ipo);
      },
    );
  }
}

class _IPOTile extends StatelessWidget {
  final IPO ipo;

  const _IPOTile({required this.ipo});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM');
    final statusColor = _getStatusColor(ipo.status);

    return Semantics(
      label: '${ipo.companyName} IPO, price range ${ipo.priceRange}. Status is ${ipo.status.name}. Subscription status is ${ipo.subscriptionStatus}.',
      button: true,
      onTap: () => context.push('/ipo/${ipo.id}'),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: InkWell(
          onTap: () => context.push('/ipo/${ipo.id}'),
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
                      child: Text(
                        ipo.companyName,
                        style: AppTypography.labelLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withAlpha(20),
                        borderRadius: AppRadius.bS,
                      ),
                      child: Text(
                        ipo.status.name.toUpperCase(),
                        style: AppTypography.labelSmall.copyWith(
                          color: statusColor,
                          fontSize: 8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMetric('Price Range', ipo.priceRange),
                    _buildMetric('Lot Size', '${ipo.lotSize} Shares'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${dateFormat.format(ipo.openDate)} - ${dateFormat.format(ipo.closeDate)}',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                    if (ipo.status == IPOStatus.closed)
                      Text(
                        'Sub: ${ipo.subscriptionStatus}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 10),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Color _getStatusColor(IPOStatus status) {
    switch (status) {
      case IPOStatus.open:
        return AppColors.success;
      case IPOStatus.upcoming:
        return AppColors.primary;
      case IPOStatus.closed:
        return AppColors.textSecondary;
    }
  }
}
