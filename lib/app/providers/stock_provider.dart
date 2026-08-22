import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/stock.dart';
import '../../models/holding.dart';
import '../../models/market_index.dart';
import '../../services/stock_repository.dart';
import '../../mock/mock_stock_repository.dart';

final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return MockStockRepository();
});

final stocksProvider = FutureProvider<List<Stock>>((ref) async {
  return ref.watch(stockRepositoryProvider).getStocks();
});

final holdingsProvider = FutureProvider<List<Holding>>((ref) async {
  return ref.watch(stockRepositoryProvider).getHoldings();
});

final indicesProvider = FutureProvider<List<MarketIndex>>((ref) async {
  return ref.watch(stockRepositoryProvider).getMarketIndices();
});
