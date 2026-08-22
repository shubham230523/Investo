import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/watchlist.dart';
import '../../models/stock.dart';
import '../../services/watchlist_repository.dart';
import '../../mock/mock_watchlist_repository.dart';
import '../../core/storage/storage_service.dart';
import 'stock_provider.dart';

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  return MockWatchlistRepository(ref.watch(storageServiceProvider));
});

final watchlistProvider = StateNotifierProvider<WatchlistNotifier, List<Watchlist>>((ref) {
  return WatchlistNotifier(ref.watch(watchlistRepositoryProvider));
});

class WatchlistNotifier extends StateNotifier<List<Watchlist>> {
  final WatchlistRepository _repository;

  WatchlistNotifier(this._repository) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _repository.getWatchlists();
  }

  Future<void> createWatchlist(String name) async {
    final newWatchlist = Watchlist(
      id: const Uuid().v4(),
      name: name,
      symbols: [],
    );
    state = [...state, newWatchlist];
    await _repository.saveWatchlists(state);
  }

  Future<void> renameWatchlist(String id, String newName) async {
    state = [
      for (final wl in state)
        if (wl.id == id) wl.copyWith(name: newName) else wl
    ];
    await _repository.saveWatchlists(state);
  }

  Future<void> deleteWatchlist(String id) async {
    state = state.where((wl) => wl.id != id).toList();
    await _repository.saveWatchlists(state);
  }

  Future<void> toggleStock(String watchlistId, String symbol) async {
    state = [
      for (final wl in state)
        if (wl.id == watchlistId)
          wl.copyWith(
            symbols: wl.symbols.contains(symbol)
                ? wl.symbols.where((s) => s != symbol).toList()
                : [...wl.symbols, symbol],
          )
        else
          wl
    ];
    await _repository.saveWatchlists(state);
  }

  Future<void> reorderStocks(String watchlistId, int oldIndex, int newIndex) async {
    state = [
      for (final wl in state)
        if (wl.id == watchlistId)
          _reorder(wl, oldIndex, newIndex)
        else
          wl
    ];
    await _repository.saveWatchlists(state);
  }

  Watchlist _reorder(Watchlist wl, int oldIndex, int newIndex) {
    final symbols = [...wl.symbols];
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = symbols.removeAt(oldIndex);
    symbols.insert(newIndex, item);
    return wl.copyWith(symbols: symbols);
  }

  bool isStockInAnyWatchlist(String symbol) {
    return state.any((wl) => wl.symbols.contains(symbol));
  }
}

final watchlistStocksProvider = FutureProvider.family<List<Stock>, String>((ref, watchlistId) async {
  final watchlists = ref.watch(watchlistProvider);
  final watchlist = watchlists.firstWhere((wl) => wl.id == watchlistId);
  final allStocks = await ref.watch(stocksProvider.future);
  
  // Return in the order defined in the watchlist
  return watchlist.symbols.map((symbol) {
    return allStocks.firstWhere((s) => s.symbol == symbol);
  }).toList();
});
