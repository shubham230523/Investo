class StockPrice {
  final double price;
  final double change;
  final double changePercentage;
  final DateTime timestamp;

  const StockPrice({
    required this.price,
    required this.change,
    required this.changePercentage,
    required this.timestamp,
  });
}
