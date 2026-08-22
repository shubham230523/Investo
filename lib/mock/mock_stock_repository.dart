import '../models/stock.dart';
import '../models/holding.dart';
import '../models/market_index.dart';
import '../models/stock_price.dart';
import '../models/news_article.dart';
import '../models/ipo.dart';
import '../models/mutual_fund.dart';
import '../models/stock_timeframe.dart';
import '../models/stock_chart_point.dart';
import '../services/stock_repository.dart';
import 'mock_data.dart';

class MockStockRepository implements StockRepository {
  final List<Holding> _holdings = List.from(MockData.holdings);

  @override
  Future<List<Stock>> getStocks() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return MockData.stocks;
  }

  @override
  Future<Stock?> getStockBySymbol(String symbol) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return MockData.stocks.firstWhere((s) => s.symbol == symbol);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Holding>> getHoldings() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.unmodifiable(_holdings);
  }

  @override
  Future<List<MarketIndex>> getMarketIndices() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return MockData.indices;
  }

  @override
  Future<StockPrice?> getStockPrice(String symbol) async {
    final stock = await getStockBySymbol(symbol);
    if (stock != null) {
      return StockPrice(
        price: stock.currentPrice,
        change: stock.change,
        changePercentage: stock.changePercentage,
        timestamp: DateTime.now(),
      );
    }
    return null;
  }

  @override
  Future<List<NewsArticle>> getNews() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return MockData.news;
  }

  @override
  Future<List<IPO>> getIPOs() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return MockData.ipos;
  }

  @override
  Future<List<MutualFund>> getMutualFunds() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return MockData.mutualFunds;
  }

  @override
  Future<List<StockChartPoint>> getStockHistory(String symbol, StockTimeframe timeframe) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final stock = await getStockBySymbol(symbol);
    if (stock != null) {
      return MockData.generateHistory(stock.currentPrice, timeframe);
    }
    return [];
  }

  Future<void> addHolding(String symbol, double quantity, double price) async {
    final index = _holdings.indexWhere((h) => h.stock.symbol == symbol);
    if (index != -1) {
      final old = _holdings[index];
      final newQuantity = old.quantity + quantity;
      final newAvgPrice = ((old.averageBuyPrice * old.quantity) + (price * quantity)) / newQuantity;
      _holdings[index] = Holding(
        stock: old.stock,
        quantity: newQuantity,
        averageBuyPrice: newAvgPrice,
      );
    } else {
      final stock = MockData.stocks.firstWhere((s) => s.symbol == symbol);
      _holdings.add(Holding(
        stock: stock,
        quantity: quantity,
        averageBuyPrice: price,
      ));
    }
  }

  Future<void> removeHolding(String symbol, double quantity) async {
    final index = _holdings.indexWhere((h) => h.stock.symbol == symbol);
    if (index != -1) {
      final old = _holdings[index];
      final newQuantity = old.quantity - quantity;
      if (newQuantity <= 0) {
        _holdings.removeAt(index);
      } else {
        _holdings[index] = Holding(
          stock: old.stock,
          quantity: newQuantity,
          averageBuyPrice: old.averageBuyPrice,
        );
      }
    }
  }
}
