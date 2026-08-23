import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/models/watchlist.dart';

void main() {
  group('Watchlist Model Tests', () {
    test('Watchlist should create with correct values', () {
      const wl = Watchlist(
        id: '1',
        name: 'Tech',
        symbols: ['AAPL', 'MSFT'],
      );

      expect(wl.id, '1');
      expect(wl.name, 'Tech');
      expect(wl.symbols.length, 2);
    });

    test('Watchlist copyWith should update values correctly', () {
      const wl = Watchlist(
        id: '1',
        name: 'Tech',
        symbols: ['AAPL'],
      );

      final updated = wl.copyWith(name: 'Top Tech', symbols: ['AAPL', 'GOOGL']);
      
      expect(updated.id, '1');
      expect(updated.name, 'Top Tech');
      expect(updated.symbols.length, 2);
    });

    test('Watchlist should serialize to and from JSON', () {
      const wl = Watchlist(
        id: 'wl_json',
        name: 'JSON List',
        symbols: ['TSLA', 'NVDA'],
      );

      final json = wl.toJson();
      final fromJson = Watchlist.fromJson(json);

      expect(fromJson.id, wl.id);
      expect(fromJson.name, wl.name);
      expect(fromJson.symbols, wl.symbols);
    });
  });

  group('Watchlist Logic Tests', () {
    test('Toggling a stock in symbols list', () {
      final symbols = ['AAPL', 'MSFT'];
      const target = 'GOOGL';
      
      // Add
      final added = symbols.contains(target) 
          ? symbols.where((s) => s != target).toList()
          : [...symbols, target];
      expect(added.contains('GOOGL'), true);
      expect(added.length, 3);

      // Remove
      const removeTarget = 'AAPL';
      final removed = added.where((s) => s != removeTarget).toList();
      expect(removed.contains('AAPL'), false);
      expect(removed.length, 2);
    });

    test('Reordering symbols', () {
      final symbols = ['A', 'B', 'C'];
      // Move 'A' to index 2
      final item = symbols.removeAt(0);
      symbols.insert(1, item); // newIndex was 2, but after remove it's 1 if we follow reorderable list logic
      
      expect(symbols[0], 'B');
      expect(symbols[1], 'A');
      expect(symbols[2], 'C');
    });
  });
}
