import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers/stock_provider.dart';
import '../../../models/stock_timeframe.dart';
import '../../../models/stock_chart_point.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/widgets/loading_widget.dart';

class PortfolioChart extends ConsumerStatefulWidget {
  const PortfolioChart({super.key});

  @override
  ConsumerState<PortfolioChart> createState() => _PortfolioChartState();
}

class _PortfolioChartState extends ConsumerState<PortfolioChart> {
  StockTimeframe _selectedTimeframe = StockTimeframe.oneMonth;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(portfolioHistoryProvider(_selectedTimeframe));

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: historyAsync.when(
            data: (history) => _buildChart(history),
            loading: () => const Center(child: LoadingWidget()),
            error: (_, __) => const Center(child: Text('Error loading chart')),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        _buildTimeframeSelector(),
      ],
    );
  }

  Widget _buildTimeframeSelector() {
    final tfs = [
      StockTimeframe.oneDay,
      StockTimeframe.oneWeek,
      StockTimeframe.oneMonth,
      StockTimeframe.oneYear,
      StockTimeframe.fiveYears,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tfs.map((tf) {
          final isSelected = _selectedTimeframe == tf;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(tf.label),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedTimeframe = tf);
                }
              },
              selectedColor: AppColors.primary,
              labelStyle: AppTypography.labelMedium.copyWith(
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              showCheckmark: false,
              shape: RoundedRectangleBorder(borderRadius: AppRadius.bM),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChart(List<StockChartPoint> history) {
    if (history.isEmpty) return const Center(child: Text('No data available'));

    final spots = history.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.price);
    }).toList();

    const color = AppColors.primary;

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: spots.length.toDouble() - 1,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  color.withAlpha(50),
                  color.withAlpha(0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (spot) => AppColors.primary,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '₹${spot.y.toStringAsFixed(2)}',
                  AppTypography.labelMedium.copyWith(color: Colors.white),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
