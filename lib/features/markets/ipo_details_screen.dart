import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers/ipo_provider.dart';
import '../../models/ipo.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../core/utils/responsive_layout.dart';

class IPODetailsScreen extends ConsumerWidget {
  final String ipoId;

  const IPODetailsScreen({
    super.key,
    required this.ipoId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ipoAsync = ref.watch(ipoByIdProvider(ipoId));

    return ipoAsync.when(
      data: (ipo) {
        if (ipo == null) {
          return const Scaffold(
            body: Center(child: Text('IPO not found')),
          );
        }

        final dateFormat = DateFormat('dd MMM yyyy');

        return Scaffold(
          appBar: AppBar(
            title: const Text('IPO Details'),
          ),
          body: MaxWidthContainer(
            maxWidth: 800,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(ipo),
                  const SizedBox(height: 32),
                  _buildTimeline(ipo, dateFormat),
                  const SizedBox(height: 32),
                  _buildDetailsGrid(ipo),
                  const SizedBox(height: 32),
                  if (ipo.description != null) ...[
                    Text('About the Company', style: AppTypography.h3),
                    const SizedBox(height: 16),
                    Text(
                      ipo.description!,
                      style: AppTypography.bodyMedium.copyWith(
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ],
              ),
            ),
          ),
          bottomNavigationBar: MaxWidthContainer(
            maxWidth: 800,
            child: _buildBottomAction(context, ipo),
          ),
        );
      },
      loading: () => const Scaffold(body: LoadingWidget()),
      error: (err, _) => const Scaffold(body: AppErrorWidget(message: 'Error loading IPO details')),
    );
  }

  Widget _buildHeader(IPO ipo) {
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
                  Text(ipo.companyName, style: AppTypography.h2),
                  Text(ipo.symbol, style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            _StatusBadge(status: ipo.status),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(10),
            borderRadius: AppRadius.bM,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _DetailItem(label: 'Price Range', value: ipo.priceRange),
              _DetailItem(label: 'Issue Size', value: '₹${ipo.issueSize} Cr'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(IPO ipo, DateFormat df) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('IPO Timeline', style: AppTypography.h3),
        const SizedBox(height: 16),
        _TimelineItem(label: 'IPO Open', date: df.format(ipo.openDate), isCompleted: ipo.openDate.isBefore(DateTime.now())),
        _TimelineItem(label: 'IPO Close', date: df.format(ipo.closeDate), isCompleted: ipo.closeDate.isBefore(DateTime.now())),
        if (ipo.listingDate != null)
          _TimelineItem(
            label: 'Listing Date',
            date: df.format(ipo.listingDate!),
            isCompleted: ipo.listingDate!.isBefore(DateTime.now()),
            isLast: true,
          ),
      ],
    );
  }

  Widget _buildDetailsGrid(IPO ipo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Issue Details', style: AppTypography.h3),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _DetailRow(label: 'Lot Size', value: '${ipo.lotSize} Shares'),
            _DetailRow(label: 'Min Amount', value: '₹${_calculateMinAmount(ipo)}'),
            _DetailRow(label: 'Subscription', value: ipo.subscriptionStatus),
          ],
        ),
      ],
    );
  }

  String _calculateMinAmount(IPO ipo) {
    final lowerPrice = double.tryParse(ipo.priceRange.split('-')[0].replaceAll('₹', '').trim()) ?? 0;
    return (lowerPrice * ipo.lotSize).toStringAsFixed(0);
  }

  Widget _buildBottomAction(BuildContext context, IPO ipo) {
    if (ipo.status != IPOStatus.open) return const SizedBox.shrink();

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
        child: ElevatedButton(
          onPressed: () {},
          child: const Text('APPLY FOR IPO'),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final IPOStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: AppRadius.bS,
      ),
      child: Text(
        status.name.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(color: color),
      ),
    );
  }

  Color _getStatusColor(IPOStatus status) {
    switch (status) {
      case IPOStatus.open: return AppColors.success;
      case IPOStatus.upcoming: return AppColors.primary;
      case IPOStatus.closed: return AppColors.textSecondary;
    }
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String value;
  const _DetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
        Text(value, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String label;
  final String date;
  final bool isCompleted;
  final bool isLast;

  const _TimelineItem({
    required this.label,
    required this.date,
    required this.isCompleted,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.primary : AppColors.divider,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: isCompleted ? AppColors.primary : AppColors.divider,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
              Text(date, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
              if (!isLast) const SizedBox(height: 16),
            ],
          ),
        ),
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
