import 'package:flutter/material.dart';
import '../../../models/portfolio.dart';
import '../../../services/portfolio_service.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';

enum AllocationType { stocks, sectors, marketCap }

class AllocationSection extends StatefulWidget {
  final Portfolio portfolio;
  final PortfolioService service;

  const AllocationSection({
    super.key,
    required this.portfolio,
    required this.service,
  });

  @override
  State<AllocationSection> createState() => _AllocationSectionState();
}

class _AllocationSectionState extends State<AllocationSection> {
  AllocationType _selectedType = AllocationType.stocks;

  @override
  Widget build(BuildContext context) {
    List<AllocationItem> items;
    switch (_selectedType) {
      case AllocationType.stocks:
        items = widget.service.getStockAllocation(widget.portfolio);
        break;
      case AllocationType.sectors:
        items = widget.service.getSectorAllocation(widget.portfolio);
        break;
      case AllocationType.marketCap:
        items = widget.service.getMarketCapAllocation(widget.portfolio);
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Allocation', style: AppTypography.h3),
            _buildTypeToggle(),
          ],
        ),
        const SizedBox(height: 24),
        ...items.take(5).map((item) => _buildAllocationRow(item)),
        if (items.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '+ ${items.length - 5} more',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
          ),
      ],
    );
  }

  Widget _buildTypeToggle() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkDivider.withAlpha(100) : AppColors.divider.withAlpha(50),
        borderRadius: AppRadius.bM,
      ),
      child: Row(
        children: [
          _buildToggleItem('Stocks', AllocationType.stocks),
          _buildToggleItem('Sectors', AllocationType.sectors),
          _buildToggleItem('Cap', AllocationType.marketCap),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String label, AllocationType type) {
    final isSelected = _selectedType == type;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? (isDark ? AppColors.darkSurface : Colors.white) : Colors.transparent,
          borderRadius: AppRadius.bS,
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.black.withAlpha(isSelected ? 20 : 0),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ] : null,
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildAllocationRow(AllocationItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(item.label, style: AppTypography.bodyMedium),
              Text('${item.percentage.toStringAsFixed(1)}%', style: AppTypography.labelMedium),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: AppRadius.bFull,
            child: LinearProgressIndicator(
              value: item.percentage / 100,
              backgroundColor: AppColors.divider.withAlpha(50),
              color: AppColors.primary,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
