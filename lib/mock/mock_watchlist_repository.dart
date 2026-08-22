import 'dart:convert';
import '../models/watchlist.dart';
import '../services/watchlist_repository.dart';
import '../core/storage/storage_service.dart';

class MockWatchlistRepository implements WatchlistRepository {
  final StorageService _storage;
  static const String _key = 'user_watchlists';

  MockWatchlistRepository(this._storage);

  @override
  Future<List<Watchlist>> getWatchlists() async {
    final data = _storage.getString(_key);
    if (data == null) {
      // Default watchlist
      return [
        const Watchlist(
          id: 'default',
          name: 'My Watchlist',
          symbols: ['RELIANCE', 'TCS', 'AAPL', 'NVDA', 'ZOMATO'],
        ),
      ];
    }
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Watchlist.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final data = jsonEncode(watchlists.map((e) => e.toJson()).toList());
    await _storage.setString(_key, data);
  }
}
