import 'stock.dart';

class Holding {
  final Stock stock;
  final double quantity;
  final double averageBuyPrice;

  const Holding({
    required this.stock,
    required this.quantity,
    required this.averageBuyPrice,
  });

  double get investedValue => quantity * averageBuyPrice;
  double get currentValue => quantity * stock.currentPrice;
  double get totalReturns => currentValue - investedValue;
  double get returnsPercentage => (totalReturns / investedValue) * 100;
}
