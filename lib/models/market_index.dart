class MarketIndex {
  final String name;
  final double value;
  final double change;
  final double changePercentage;

  const MarketIndex({
    required this.name,
    required this.value,
    required this.change,
    required this.changePercentage,
  });

  bool get isUp => change >= 0;
}
