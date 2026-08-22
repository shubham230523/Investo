import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/stock.dart';
import '../../core/storage/storage_service.dart';
import 'stock_provider.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<Stock>>((ref) async {
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final allStocks = await ref.watch(stocksProvider.future);

  if (query.isEmpty) {
    return [];
  }

  // Simulate debouncing/network delay
  await Future.delayed(const Duration(milliseconds: 300));

  return allStocks.where((stock) {
    return stock.symbol.toLowerCase().contains(query) ||
        stock.name.toLowerCase().contains(query) ||
        stock.sector.toLowerCase().contains(query);
  }).toList();
});

final recentSearchesProvider = StateNotifierProvider<RecentSearchesNotifier, List<String>>((ref) {
  return RecentSearchesNotifier(ref.watch(storageServiceProvider));
});

class RecentSearchesNotifier extends StateNotifier<List<String>> {
  final StorageService _storage;
  static const String _key = 'recent_searches';

  RecentSearchesNotifier(this._storage) : super([]) {
    _load();
  }

  void _load() {
    state = _storage.getStringList(_key);
  }

  void add(String query) {
    if (query.trim().isEmpty) return;
    final normalized = query.trim();
    final current = [...state];
    current.remove(normalized);
    current.insert(0, normalized);
    
    // Keep only last 10
    if (current.length > 10) {
      current.removeLast();
    }
    
    state = current;
    _storage.setStringList(_key, current);
  }

  void remove(String query) {
    final current = [...state];
    current.remove(query);
    state = current;
    _storage.setStringList(_key, current);
  }

  void clear() {
    state = [];
    _storage.setStringList(_key, []);
  }
}
