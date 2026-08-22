import 'dart:async';
import 'dart:convert';
import '../models/stock.dart';
import '../models/holding.dart';
import '../models/market_index.dart';
import '../models/stock_price.dart';
import '../models/stock_timeframe.dart';
import '../models/stock_chart_point.dart';
import '../services/stock_repository.dart';
import '../core/storage/storage_service.dart';
import 'mock_data.dart';

class MockStockRepository implements StockRepository {
  final StorageService _storage;
  static const String _holdingsKey = 'user_holdings';
  static const String _stocksCacheKey = 'cached_stocks';

  final List<Stock> _stocks = List.from(MockData.stocks);
  List<Holding> _holdings = [];
  
  final _stockController = StreamController<List<Stock>>.broadcast();
  Stream<List<Stock>> get stockStream => _stockController.stream;

  MockStockRepository(this._storage) {
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    // Load holdings from storage
    final holdingsData = _storage.getString(_holdingsKey);
    if (holdingsData != null) {
      final List<dynamic> decoded = jsonDecode(holdingsData);
      _holdings = decoded.map((e) => Holding.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      _holdings = List.from(MockData.holdings);
    }

    // Load stocks cache if available
    final cachedStocks = _storage.getString(_stocksCacheKey);
    if (cachedStocks != null) {
      final List<dynamic> decoded = jsonDecode(cachedStocks);
      final List<Stock> cached = decoded.map((e) => Stock.fromJson(e as Map<String, dynamic>)).toList();
      // Sync cache with in-memory list
      for (final s in cached) {
        final idx = _stocks.indexWhere((existing) => existing.symbol == s.symbol);
        if (idx != -1) {
          _stocks[idx] = s;
        }
      }
    }
  }

  @override
  Future<List<Stock>> getStocks() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return List.unmodifiable(_stocks);
  }

  @override
  Future<Stock?> getStockBySymbol(String symbol) async {
    try {
      return _stocks.firstWhere((s) => s.symbol == symbol);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Holding>> getHoldings() async {
    return List.unmodifiable(_holdings);
  }

  @override
  Future<List<MarketIndex>> getMarketIndices() async {
    return MockData.indices;
  }

  @override
  Future<StockPrice?> getStockPrice(String symbol) async {
    final stock = await getStockBySymbol(symbol);
    if (stock != null) {
      return StockPrice(
        price: stock.currentPrice,
        change: stock.change,
        changePercentage: stock.changePercentage,
        timestamp: DateTime.now(),
      );
    }
    return null;
  }

  @override
  Future<List<StockChartPoint>> getStockHistory(String symbol, StockTimeframe timeframe) async {
    final stock = await getStockBySymbol(symbol);
    if (stock != null) {
      return MockData.generateHistory(stock.currentPrice, timeframe);
    }
    return [];
  }

  Future<void> addHolding(String symbol, double quantity, double price) async {
    final index = _holdings.indexWhere((h) => h.stock.symbol == symbol);
    if (index != -1) {
      final old = _holdings[index];
      final newQuantity = old.quantity + quantity;
      final newAvgPrice = ((old.averageBuyPrice * old.quantity) + (price * quantity)) / newQuantity;
      _holdings[index] = Holding(
        stock: old.stock,
        quantity: newQuantity,
        averageBuyPrice: newAvgPrice,
      );
    } else {
      final stock = _stocks.firstWhere((s) => s.symbol == symbol);
      _holdings.add(Holding(
        stock: stock,
        quantity: quantity,
        averageBuyPrice: price,
      ));
    }
    await _saveHoldings();
  }

  Future<void> removeHolding(String symbol, double quantity) async {
    final index = _holdings.indexWhere((h) => h.stock.symbol == symbol);
    if (index != -1) {
      final old = _holdings[index];
      final newQuantity = old.quantity - quantity;
      if (newQuantity <= 0) {
        _holdings.removeAt(index);
      } else {
        _holdings[index] = Holding(
          stock: old.stock,
          quantity: newQuantity,
          averageBuyPrice: old.averageBuyPrice,
        );
      }
    }
    await _saveHoldings();
  }

  Future<void> _saveHoldings() async {
    final data = jsonEncode(_holdings.map((e) => e.toJson()).toList());
    await _storage.setString(_holdingsKey, data);
  }

  Future<void> _cacheStocks() async {
    final data = jsonEncode(_stocks.map((e) => e.toJson()).toList());
    await _storage.setString(_stocksCacheKey, data);
  }

  void updateStockPrices(Map<String, double> priceChanges) {
    for (var i = 0; i < _stocks.length; i++) {
      final stock = _stocks[i];
      if (priceChanges.containsKey(stock.symbol)) {
        final changePercent = priceChanges[stock.symbol]!;
        final newPrice = stock.currentPrice * (1 + changePercent / 100);
        final absoluteChange = newPrice - stock.prevClosePrice;
        final absoluteChangePercent = (absoluteChange / stock.prevClosePrice) * 100;
        
        _stocks[i] = stock.copyWith(
          currentPrice: newPrice,
          change: absoluteChange,
          changePercentage: absoluteChangePercent,
        );
      }
    }
    _stockController.add(List.from(_stocks));
    
    // Also update holdings if prices changed
    for (var i = 0; i < _holdings.length; i++) {
      final h = _holdings[i];
      final updatedStock = _stocks.firstWhere((s) => s.symbol == h.stock.symbol);
      _holdings[i] = Holding(
        stock: updatedStock,
        quantity: h.quantity,
        averageBuyPrice: h.averageBuyPrice,
      );
    }
    
    // Periodically cache stocks
    _cacheStocks();
  }
}
