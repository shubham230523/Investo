class Stock {
  final String symbol;
  final String name;
  final double currentPrice;
  final double change;
  final double changePercentage;
  final List<double> priceHistory;
  final String description;
  final String sector;

  const Stock({
    required this.symbol,
    required this.name,
    required this.currentPrice,
    required this.change,
    required this.changePercentage,
    required this.priceHistory,
    required this.description,
    required this.sector,
  });

  bool get isUp => change >= 0;
}
