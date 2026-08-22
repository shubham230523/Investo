import '../models/stock.dart';
import '../models/holding.dart';
import '../models/market_index.dart';

abstract class StockRepository {
  Future<List<Stock>> getStocks();
  Future<Stock?> getStockBySymbol(String symbol);
  Future<List<Holding>> getHoldings();
  Future<List<MarketIndex>> getMarketIndices();
}
