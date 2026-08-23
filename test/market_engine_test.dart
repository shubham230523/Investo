import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/models/stock.dart';

void main() {
  group('Market Engine Calculation Tests', () {
    test('Price update should calculate correct absolute and percentage change', () {
      const initialPrice = 100.0;
      const prevClose = 95.0;
      const changePercent = 5.0; // +5%

      const newPrice = initialPrice * (1 + changePercent / 100);
      expect(newPrice, 105.0);

      const absoluteChange = newPrice - prevClose;
      expect(absoluteChange, 10.0);

      const absoluteChangePercent = (absoluteChange / prevClose) * 100;
      expect(absoluteChangePercent, closeTo(10.526, 0.01));
    });

    test('Negative price update should calculate correct absolute and percentage change', () {
      const initialPrice = 100.0;
      const prevClose = 105.0;
      const changePercent = -2.0; // -2%

      const newPrice = initialPrice * (1 + changePercent / 100);
      expect(newPrice, 98.0);

      const absoluteChange = newPrice - prevClose;
      expect(absoluteChange, -7.0);

      const absoluteChangePercent = (absoluteChange / prevClose) * 100;
      expect(absoluteChangePercent, closeTo(-6.666, 0.01));
    });
  });

  group('Stock copyWith Tests', () {
    test('copyWith should update only specified fields', () {
      const stock = Stock(
        symbol: 'TEST',
        name: 'Test',
        sector: 'Tech',
        description: '',
        currentPrice: 100,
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
      );

      final updated = stock.copyWith(currentPrice: 110, change: 10);
      
      expect(updated.symbol, 'TEST');
      expect(updated.currentPrice, 110);
      expect(updated.change, 10);
      expect(updated.sector, 'Tech');
    });
  });
}
