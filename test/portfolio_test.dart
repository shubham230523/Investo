import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/models/holding.dart';
import 'package:stockx/models/portfolio.dart';
import 'package:stockx/models/stock.dart';
import 'package:stockx/services/portfolio_calculator.dart';

void main() {
  group('PortfolioCalculator Tests', () {
    test('calculateCurrentValue should return quantity * currentPrice', () {
      expect(PortfolioCalculator.calculateCurrentValue(10, 100), 1000);
    });

    test('calculateInvestedValue should return quantity * averagePrice', () {
      expect(PortfolioCalculator.calculateInvestedValue(10, 90), 900);
    });

    test('calculateProfitLoss should return currentValue - investedValue', () {
      expect(PortfolioCalculator.calculateProfitLoss(100, 90), 10);
    });

    test('calculateProfitLossPercentage should return correct percentage', () {
      expect(PortfolioCalculator.calculateProfitLossPercentage(10, 100), 10);
      expect(PortfolioCalculator.calculateProfitLossPercentage(-10, 100), -10);
      expect(PortfolioCalculator.calculateProfitLossPercentage(0, 100), 0);
      expect(PortfolioCalculator.calculateProfitLossPercentage(10, 0), 0);
    });
  });

  group('Holding Model Tests', () {
    const mockStock = Stock(
      symbol: 'TEST',
      name: 'Test Stock',
      sector: 'Tech',
      description: 'Desc',
      currentPrice: 110.0,
      change: 10.0,
      changePercentage: 10.0,
      marketCap: 1000,
      peRatio: 10,
      pbRatio: 1,
      eps: 1,
      dividendYield: 0,
      roe: 0,
      roce: 0,
      debtToEquity: 0,
      volume: 100,
      high52Week: 120,
      low52Week: 80,
      faceValue: 1,
      openPrice: 100,
      highPrice: 115,
      lowPrice: 95,
      prevClosePrice: 100,
      priceHistory: [],
    );

    test('Holding should calculate values correctly', () {
      const holding = Holding(
        stock: mockStock,
        quantity: 10,
        averageBuyPrice: 100.0,
      );

      expect(holding.investedValue, 1000.0);
      expect(holding.currentValue, 1100.0);
      expect(holding.pnl, 100.0);
      expect(holding.pnlPercentage, 10.0);
    });
  });

  group('Portfolio Model Tests', () {
    Stock createMockStock(String symbol, double price) {
      return Stock(
        symbol: symbol,
        name: 'Name',
        sector: 'Sector',
        description: 'Desc',
        currentPrice: price,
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
    }

    test('Portfolio should calculate totals correctly', () {
      final h1 = Holding(
        stock: createMockStock('S1', 110),
        quantity: 10,
        averageBuyPrice: 100,
      );
      final h2 = Holding(
        stock: createMockStock('S2', 90),
        quantity: 20,
        averageBuyPrice: 100,
      );

      final portfolio = Portfolio(holdings: [h1, h2]);

      // h1: inv=1000, curr=1100, pnl=100
      // h2: inv=2000, curr=1800, pnl=-200
      // Total: inv=3000, curr=2900, pnl=-100
      
      expect(portfolio.totalInvestedValue, 3000.0);
      expect(portfolio.totalCurrentValue, 2900.0);
      expect(portfolio.totalReturns, -100.0);
      expect(portfolio.totalReturnsPercentage, closeTo(-3.33, 0.01));
    });
  });
}
