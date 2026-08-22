import 'holding.dart';

class Portfolio {
  final List<Holding> holdings;

  const Portfolio({required this.holdings});

  double get totalInvestedValue =>
      holdings.fold(0, (sum, holding) => sum + holding.investedValue);

  double get totalCurrentValue =>
      holdings.fold(0, (sum, holding) => sum + holding.currentValue);

  double get totalReturns => totalCurrentValue - totalInvestedValue;

  double get totalReturnsPercentage =>
      totalInvestedValue == 0 ? 0 : (totalReturns / totalInvestedValue) * 100;
}
