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

  Stock copyWith({
    String? symbol,
    String? name,
    String? sector,
    String? description,
    double? currentPrice,
    double? change,
    double? changePercentage,
    double? marketCap,
    double? peRatio,
    double? pbRatio,
    double? eps,
    double? dividendYield,
    double? roe,
    double? roce,
    double? debtToEquity,
    int? volume,
    double? high52Week,
    double? low52Week,
    double? faceValue,
    double? openPrice,
    double? highPrice,
    double? lowPrice,
    double? prevClosePrice,
    List<StockChartPoint>? priceHistory,
  }) {
    return Stock(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      sector: sector ?? this.sector,
      description: description ?? this.description,
      currentPrice: currentPrice ?? this.currentPrice,
      change: change ?? this.change,
      changePercentage: changePercentage ?? this.changePercentage,
      marketCap: marketCap ?? this.marketCap,
      peRatio: peRatio ?? this.peRatio,
      pbRatio: pbRatio ?? this.pbRatio,
      eps: eps ?? this.eps,
      dividendYield: dividendYield ?? this.dividendYield,
      roe: roe ?? this.roe,
      roce: roce ?? this.roce,
      debtToEquity: debtToEquity ?? this.debtToEquity,
      volume: volume ?? this.volume,
      high52Week: high52Week ?? this.high52Week,
      low52Week: low52Week ?? this.low52Week,
      faceValue: faceValue ?? this.faceValue,
      openPrice: openPrice ?? this.openPrice,
      highPrice: highPrice ?? this.highPrice,
      lowPrice: lowPrice ?? this.lowPrice,
      prevClosePrice: prevClosePrice ?? this.prevClosePrice,
      priceHistory: priceHistory ?? this.priceHistory,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'sector': sector,
      'description': description,
      'currentPrice': currentPrice,
      'change': change,
      'changePercentage': changePercentage,
      'marketCap': marketCap,
      'peRatio': peRatio,
      'pbRatio': pbRatio,
      'eps': eps,
      'dividendYield': dividendYield,
      'roe': roe,
      'roce': roce,
      'debtToEquity': debtToEquity,
      'volume': volume,
      'high52Week': high52Week,
      'low52Week': low52Week,
      'faceValue': faceValue,
      'openPrice': openPrice,
      'highPrice': highPrice,
      'lowPrice': lowPrice,
      'prevClosePrice': prevClosePrice,
    };
  }

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      sector: json['sector'] as String,
      description: json['description'] as String,
      currentPrice: (json['currentPrice'] as num).toDouble(),
      change: (json['change'] as num).toDouble(),
      changePercentage: (json['changePercentage'] as num).toDouble(),
      marketCap: (json['marketCap'] as num).toDouble(),
      peRatio: (json['peRatio'] as num).toDouble(),
      pbRatio: (json['pbRatio'] as num).toDouble(),
      eps: (json['eps'] as num).toDouble(),
      dividendYield: (json['dividendYield'] as num).toDouble(),
      roe: (json['roe'] as num).toDouble(),
      roce: (json['roce'] as num).toDouble(),
      debtToEquity: (json['debtToEquity'] as num).toDouble(),
      volume: json['volume'] as int,
      high52Week: (json['high52Week'] as num).toDouble(),
      low52Week: (json['low52Week'] as num).toDouble(),
      faceValue: (json['faceValue'] as num).toDouble(),
      openPrice: (json['openPrice'] as num).toDouble(),
      highPrice: (json['highPrice'] as num).toDouble(),
      lowPrice: (json['lowPrice'] as num).toDouble(),
      prevClosePrice: (json['prevClosePrice'] as num).toDouble(),
      priceHistory: [], // Not persisted for simplicity in this step
    );
  }
}
