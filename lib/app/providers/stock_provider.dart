import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/stock.dart';
import '../../models/holding.dart';
import '../../models/market_index.dart';
import '../../models/portfolio.dart';
import '../../models/stock_price.dart';
import '../../models/stock_timeframe.dart';
import '../../models/stock_chart_point.dart';
import '../../services/portfolio_service.dart';
import '../../services/market_engine.dart';
import '../../mock/mock_stock_repository.dart';
import '../../core/storage/storage_service.dart';

final stockRepositoryProvider = Provider<MockStockRepository>((ref) {
  return MockStockRepository(ref.watch(storageServiceProvider));
});

final marketEngineProvider = Provider<MockMarketEngine>((ref) {
  final repo = ref.watch(stockRepositoryProvider);
  return MockMarketEngine(repo, ref);
});

final portfolioServiceProvider = Provider<PortfolioService>((ref) {
  return PortfolioService();
});

final stocksProvider = StreamProvider<List<Stock>>((ref) {
  final repo = ref.watch(stockRepositoryProvider);
  // Initial data trigger
  repo.getStocks().then((stocks) => repo.updateStockPrices({}));
  return repo.stockStream;
});

final stocksListProvider = FutureProvider<List<Stock>>((ref) async {
  final stocksStream = ref.watch(stocksProvider);
  return stocksStream.value ?? await ref.watch(stockRepositoryProvider).getStocks();
});

final stockBySymbolProvider = FutureProvider.family<Stock?, String>((ref, symbol) async {
  final stocks = await ref.watch(stocksListProvider.future);
  try {
    return stocks.firstWhere((s) => s.symbol == symbol);
  } catch (e) {
    return null;
  }
});

final stockPriceProvider = FutureProvider.family<StockPrice?, String>((ref, symbol) async {
  return ref.watch(stockRepositoryProvider).getStockPrice(symbol);
});

final stockHistoryProvider = FutureProvider.family<List<StockChartPoint>, (String, StockTimeframe)>((ref, arg) async {
  final (symbol, timeframe) = arg;
  return ref.watch(stockRepositoryProvider).getStockHistory(symbol, timeframe);
});

final holdingsProvider = FutureProvider<List<Holding>>((ref) async {
  // Watch stocksProvider to refresh holdings when prices change
  ref.watch(stocksProvider);
  return ref.watch(stockRepositoryProvider).getHoldings();
});

final portfolioProvider = FutureProvider<Portfolio>((ref) async {
  final holdings = await ref.watch(holdingsProvider.future);
  return Portfolio(holdings: holdings);
});

final portfolioHistoryProvider = FutureProvider.family<List<StockChartPoint>, StockTimeframe>((ref, timeframe) async {
  final portfolio = await ref.watch(portfolioProvider.future);
  if (portfolio.holdings.isEmpty) return [];

  final totalValue = portfolio.totalCurrentValue;
  final now = DateTime.now();
  const points = 20;
  
  return List.generate(points, (i) {
    final time = now.subtract(Duration(days: points - i));
    final factor = 0.95 + (0.1 * (i / points));
    return StockChartPoint(timestamp: time, price: totalValue * factor);
  });
});

final indicesProvider = FutureProvider<List<MarketIndex>>((ref) async {
  return ref.watch(stockRepositoryProvider).getMarketIndices();
});
