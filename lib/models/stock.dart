import 'stock_chart_point.dart';

class Stock {
  final String symbol;
  final String name;
  final String sector;
  final String description;
  final double currentPrice;
  final double change;
  final double changePercentage;
  
  // Fundamental metrics
  final double marketCap;
  final double peRatio;
  final double pbRatio;
  final double eps;
  final double dividendYield;
  final double roe;
  final double roce;
  final double debtToEquity;
  final int volume;
  final double high52Week;
  final double low52Week;
  final double faceValue;

  // Daily Stats
  final double openPrice;
  final double highPrice;
  final double lowPrice;
  final double prevClosePrice;

  final List<StockChartPoint> priceHistory;

  const Stock({
    required this.symbol,
    required this.name,
    required this.sector,
    required this.description,
    required this.currentPrice,
    required this.change,
    required this.changePercentage,
    required this.marketCap,
    required this.peRatio,
    required this.pbRatio,
    required this.eps,
    required this.dividendYield,
    required this.roe,
    required this.roce,
    required this.debtToEquity,
    required this.volume,
    required this.high52Week,
    required this.low52Week,
    required this.faceValue,
    required this.openPrice,
    required this.highPrice,
    required this.lowPrice,
    required this.prevClosePrice,
    required this.priceHistory,
  });

  bool get isUp => change >= 0;
}
