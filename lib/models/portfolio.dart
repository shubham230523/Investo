import 'holding.dart';
import '../services/portfolio_calculator.dart';

class Portfolio {
  final List<Holding> holdings;

  const Portfolio({required this.holdings});

  double get totalInvestedValue => PortfolioCalculator.calculateTotalInvestedValue(holdings);

  double get totalCurrentValue => PortfolioCalculator.calculateTotalCurrentValue(holdings);

  double get totalReturns => PortfolioCalculator.calculateProfitLoss(totalCurrentValue, totalInvestedValue);

  double get totalReturnsPercentage => PortfolioCalculator.calculateProfitLossPercentage(totalReturns, totalInvestedValue);
}
