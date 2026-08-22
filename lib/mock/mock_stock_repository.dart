import '../models/stock.dart';
import '../models/holding.dart';
import '../models/market_index.dart';
import '../services/stock_repository.dart';
import 'mock_data.dart';

class MockStockRepository implements StockRepository {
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
    return MockData.holdings;
  }

  @override
  Future<List<MarketIndex>> getMarketIndices() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return MockData.indices;
  }
}
