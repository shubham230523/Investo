import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/models/stock.dart';

void main() {
  group('Search Logic Tests', () {
    final List<Stock> mockStocks = [
      const Stock(
        symbol: 'RELIANCE',
        name: 'Reliance Industries Ltd',
        sector: 'Energy',
        description: '',
        currentPrice: 2400,
        change: 0,
        changePercentage: 0,
        marketCap: 0,
        peRatio: 0,
        pbRatio: 0,
        eps: 0,
        dividendYield: 0,
        roe: 0,
        roce: 0,
        debtToEquity: 0,
        volume: 0,
        high52Week: 0,
        low52Week: 0,
        faceValue: 0,
        openPrice: 0,
        highPrice: 0,
        lowPrice: 0,
        prevClosePrice: 0,
        priceHistory: [],
      ),
      const Stock(
        symbol: 'TCS',
        name: 'Tata Consultancy Services',
        sector: 'IT Services',
        description: '',
        currentPrice: 3800,
        change: 0,
        changePercentage: 0,
        marketCap: 0,
        peRatio: 0,
        pbRatio: 0,
        eps: 0,
        dividendYield: 0,
        roe: 0,
        roce: 0,
        debtToEquity: 0,
        volume: 0,
        high52Week: 0,
        low52Week: 0,
        faceValue: 0,
        openPrice: 0,
        highPrice: 0,
        lowPrice: 0,
        prevClosePrice: 0,
        priceHistory: [],
      ),
    ];

    test('Searching by symbol should return correct stock', () {
      final results = mockStocks.where((s) => s.symbol.toLowerCase().contains('rel')).toList();
      expect(results.length, 1);
      expect(results[0].symbol, 'RELIANCE');
    });

    test('Searching by name should return correct stock', () {
      final results = mockStocks.where((s) => s.name.toLowerCase().contains('tata')).toList();
      expect(results.length, 1);
      expect(results[0].symbol, 'TCS');
    });

    test('Searching by sector should return correct stock', () {
      final results = mockStocks.where((s) => s.sector.toLowerCase().contains('it')).toList();
      expect(results.length, 1);
      expect(results[0].symbol, 'TCS');
    });

    test('Searching with no matches should return empty list', () {
      final results = mockStocks.where((s) => s.symbol.toLowerCase().contains('xyz')).toList();
      expect(results.isEmpty, true);
    });
   group('Recent Searches Logic', () {
    test('Adding new query should put it at top', () {
      final recent = ['RELIANCE', 'TCS'];
      const query = 'INFY';
      final updated = [query, ...recent.where((q) => q != query)];
      expect(updated[0], 'INFY');
      expect(updated.length, 3);
    });

    test('Adding existing query should move it to top', () {
      final recent = ['RELIANCE', 'TCS', 'INFY'];
      const query = 'TCS';
      final updated = [query, ...recent.where((q) => q != query)];
      expect(updated[0], 'TCS');
      expect(updated.length, 3);
    });
  });
  });
}
