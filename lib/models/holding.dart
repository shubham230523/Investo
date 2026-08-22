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

  Map<String, dynamic> toJson() {
    return {
      'stock': stock.toJson(),
      'quantity': quantity,
      'averageBuyPrice': averageBuyPrice,
    };
  }

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      stock: Stock.fromJson(json['stock'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num).toDouble(),
      averageBuyPrice: (json['averageBuyPrice'] as num).toDouble(),
    );
  }
}
