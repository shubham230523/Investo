import 'stock.dart';
import '../services/portfolio_calculator.dart';

class Holding {
  final Stock stock;
  final double quantity;
  final double averageBuyPrice;

  const Holding({
    required this.stock,
    required this.quantity,
    required this.averageBuyPrice,
  });

  double get investedValue => PortfolioCalculator.calculateInvestedValue(quantity, averageBuyPrice);
  double get currentValue => PortfolioCalculator.calculateCurrentValue(quantity, stock.currentPrice);
  double get totalReturns => PortfolioCalculator.calculateProfitLoss(currentValue, investedValue);
  double get returnsPercentage => PortfolioCalculator.calculateProfitLossPercentage(totalReturns, investedValue);
  
  // Explicit names as requested
  double get pnl => totalReturns;
  double get pnlPercentage => returnsPercentage;
}
