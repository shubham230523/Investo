import '../models/stock.dart';
import '../models/holding.dart';
import '../models/market_index.dart';
import '../models/stock_price.dart';
import '../models/stock_timeframe.dart';
import '../models/stock_chart_point.dart';

abstract class StockRepository {
  Future<List<Stock>> getStocks();
  Future<Stock?> getStockBySymbol(String symbol);
  Future<List<Holding>> getHoldings();
  Future<List<MarketIndex>> getMarketIndices();
  Future<StockPrice?> getStockPrice(String symbol);
  Future<List<StockChartPoint>> getStockHistory(String symbol, StockTimeframe timeframe);
}
