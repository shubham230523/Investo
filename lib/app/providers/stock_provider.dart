import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/stock.dart';
import '../../models/holding.dart';
import '../../models/market_index.dart';
import '../../models/portfolio.dart';
import '../../models/stock_price.dart';
import '../../models/news_article.dart';
import '../../models/ipo.dart';
import '../../models/mutual_fund.dart';
import '../../models/stock_timeframe.dart';
import '../../models/stock_chart_point.dart';
import '../../services/stock_repository.dart';
import '../../services/portfolio_service.dart';
import '../../mock/mock_stock_repository.dart';

final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return MockStockRepository();
});

final portfolioServiceProvider = Provider<PortfolioService>((ref) {
  return PortfolioService();
});

final stocksProvider = FutureProvider<List<Stock>>((ref) async {
  return ref.watch(stockRepositoryProvider).getStocks();
});

final stockBySymbolProvider = FutureProvider.family<Stock?, String>((ref, symbol) async {
  return ref.watch(stockRepositoryProvider).getStockBySymbol(symbol);
});

final stockPriceProvider = FutureProvider.family<StockPrice?, String>((ref, symbol) async {
  return ref.watch(stockRepositoryProvider).getStockPrice(symbol);
});

final stockHistoryProvider = FutureProvider.family<List<StockChartPoint>, (String, StockTimeframe)>((ref, arg) async {
  final (symbol, timeframe) = arg;
  return ref.watch(stockRepositoryProvider).getStockHistory(symbol, timeframe);
});

final holdingsProvider = FutureProvider<List<Holding>>((ref) async {
  return ref.watch(stockRepositoryProvider).getHoldings();
});

final portfolioProvider = FutureProvider<Portfolio>((ref) async {
  final holdings = await ref.watch(holdingsProvider.future);
  return Portfolio(holdings: holdings);
});

final portfolioHistoryProvider = FutureProvider.family<List<StockChartPoint>, StockTimeframe>((ref, timeframe) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  if (portfolio.holdings.isEmpty) return [];

  // Combine histories of all holdings
  // For simplicity in mock, we'll just generate a combined walk
  await Future.delayed(const Duration(milliseconds: 500));
  
  final totalValue = portfolio.totalCurrentValue;
  final now = DateTime.now();
  const points = 20; // fixed points for simplicity
  
  return List.generate(points, (i) {
    final time = now.subtract(Duration(days: points - i));
    final factor = 0.95 + (0.1 * (i / points));
    return StockChartPoint(timestamp: time, price: totalValue * factor);
  });
});

final indicesProvider = FutureProvider<List<MarketIndex>>((ref) async {
  return ref.watch(stockRepositoryProvider).getMarketIndices();
});

final newsProvider = FutureProvider<List<NewsArticle>>((ref) async {
  return ref.watch(stockRepositoryProvider).getNews();
});

final iposProvider = FutureProvider<List<IPO>>((ref) async {
  return ref.watch(stockRepositoryProvider).getIPOs();
});

final mutualFundsProvider = FutureProvider<List<MutualFund>>((ref) async {
  return ref.watch(stockRepositoryProvider).getMutualFunds();
});
