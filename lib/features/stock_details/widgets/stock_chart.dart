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
import '../../../core/widgets/shimmer_loading.dart';

class StockChart extends ConsumerStatefulWidget {
  final String symbol;
  final bool isUp;

  const StockChart({
    super.key,
    required this.symbol,
    required this.isUp,
  });

  @override
  ConsumerState<StockChart> createState() => _StockChartState();
}

class _StockChartState extends ConsumerState<StockChart> {
  StockTimeframe _selectedTimeframe = StockTimeframe.oneMonth;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(stockHistoryProvider((widget.symbol, _selectedTimeframe)));
    final color = widget.isUp ? AppColors.stockUp : AppColors.stockDown;

    return Column(
      children: [
        SizedBox(
          height: 250,
          child: historyAsync.when(
            data: (history) => _buildChart(history, color),
            loading: () => const ShimmerLoading(width: double.infinity, height: 250),
            error: (_, __) => const Center(child: Text('Error loading chart')),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        _buildTimeframeSelector(),
      ],
    );
  }

  Widget _buildTimeframeSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: StockTimeframe.values.map((tf) {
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

  double _getBottomInterval(int length) {
    if (length <= 7) return 1;
    if (length <= 30) return 5;
    return (length / 5).floorToDouble();
  }

  String _formatDate(DateTime date, StockTimeframe tf) {
    switch (tf) {
      case StockTimeframe.oneDay:
        return '${date.hour}:00';
      case StockTimeframe.oneWeek:
      case StockTimeframe.oneMonth:
        return '${date.day}/${date.month}';
      case StockTimeframe.threeMonths:
      case StockTimeframe.sixMonths:
        return _getMonthName(date.month);
      case StockTimeframe.oneYear:
      case StockTimeframe.fiveYears:
      case StockTimeframe.max:
        return date.year.toString();
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  Widget _buildChart(List<StockChartPoint> history, Color color) {
    if (history.isEmpty) return const Center(child: Text('No data available'));

    final spots = history.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.price);
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.divider.withAlpha(50),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: _getBottomInterval(spots.length),
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < history.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      _formatDate(history[value.toInt()].timestamp, _selectedTimeframe),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: spots.length.toDouble() - 1,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: color,
            barWidth: 2,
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
