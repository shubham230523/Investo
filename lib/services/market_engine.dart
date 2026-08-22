import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../mock/mock_stock_repository.dart';
import '../models/price_alert.dart';
import '../models/notification.dart';
import '../app/providers/price_alert_provider.dart';
import '../app/providers/notification_provider.dart';

class MockMarketEngine {
  final MockStockRepository _repository;
  final Ref _ref;
  Timer? _timer;
  bool _isEnabled = false;
  final _random = Random();

  MockMarketEngine(this._repository, this._ref);

  bool get isEnabled => _isEnabled;

  void start() {
    if (_isEnabled) return;
    _isEnabled = true;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _tick());
  }

  void stop() {
    _isEnabled = false;
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    final Map<String, double> priceChanges = {};
    
    _repository.getStocks().then((stocks) {
      final List<dynamic> mutableStocks = List.from(stocks)..shuffle(_random);
      
      final count = _random.nextInt(10) + 5;
      final targets = mutableStocks.take(count).toList();

      for (final stock in targets) {
        final change = (_random.nextDouble() * 1.0) - 0.5;
        priceChanges[stock.symbol] = change;
      }
      _repository.updateStockPrices(priceChanges);
      
      // After updating prices, evaluate alerts
      _evaluateAlerts();
    });
  }

  void _evaluateAlerts() {
    final alerts = _ref.read(priceAlertProvider);
    _repository.getStocks().then((stocks) {
      for (final alert in alerts) {
        if (!alert.isEnabled || alert.isTriggered) continue;

        final stock = stocks.where((s) => s.symbol == alert.symbol).firstOrNull;
        if (stock == null) continue;

        bool triggered = false;
        if (alert.condition == AlertCondition.greaterThan && stock.currentPrice >= alert.targetPrice) {
          triggered = true;
        } else if (alert.condition == AlertCondition.lessThan && stock.currentPrice <= alert.targetPrice) {
          triggered = true;
        }

        if (triggered) {
          _triggerAlert(alert, stock.currentPrice);
        }
      }
    });
  }

  void _triggerAlert(PriceAlert alert, double currentPrice) {
    // 1. Mark as triggered
    _ref.read(priceAlertProvider.notifier).markAsTriggered(alert.id);

    // 2. Create notification
    final conditionText = alert.condition == AlertCondition.greaterThan ? 'crossed above' : 'dropped below';
    _ref.read(notificationsProvider.notifier).addNotification(AppNotification(
      id: const Uuid().v4(),
      title: 'Price Alert Triggered',
      message: '${alert.symbol} has $conditionText ₹${alert.targetPrice.toStringAsFixed(2)}. Current price: ₹${currentPrice.toStringAsFixed(2)}',
      timestamp: DateTime.now(),
      type: NotificationType.priceAlert,
    ));
  }
}
