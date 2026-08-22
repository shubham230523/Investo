import '../models/stock.dart';
import '../models/holding.dart';
import '../models/market_index.dart';
import '../models/stock_price.dart';
import '../models/news_article.dart';
import '../models/ipo.dart';
import '../models/mutual_fund.dart';
import '../models/stock_timeframe.dart';
import '../models/stock_chart_point.dart';

abstract class StockRepository {
  Future<List<Stock>> getStocks();
  Future<Stock?> getStockBySymbol(String symbol);
  Future<List<Holding>> getHoldings();
  Future<List<MarketIndex>> getMarketIndices();
  Future<StockPrice?> getStockPrice(String symbol);
  Future<List<NewsArticle>> getNews();
  Future<List<IPO>> getIPOs();
  Future<List<MutualFund>> getMutualFunds();
  Future<List<StockChartPoint>> getStockHistory(String symbol, StockTimeframe timeframe);
}
