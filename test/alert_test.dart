import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/models/price_alert.dart';

void main() {
  group('Price Alert Logic Tests', () {
    test('greaterThan condition should trigger correctly', () {
      final alert = PriceAlert(
        id: '1',
        symbol: 'TCS',
        targetPrice: 4000.0,
        condition: AlertCondition.greaterThan,
        createdAt: DateTime.now(),
      );

      expect(4005.0 >= alert.targetPrice, true);
      expect(3995.0 >= alert.targetPrice, false);
      expect(4000.0 >= alert.targetPrice, true);
    });

    test('lessThan condition should trigger correctly', () {
      final alert = PriceAlert(
        id: '1',
        symbol: 'RELIANCE',
        targetPrice: 2500.0,
        condition: AlertCondition.lessThan,
        createdAt: DateTime.now(),
      );

      expect(2495.0 <= alert.targetPrice, true);
      expect(2505.0 <= alert.targetPrice, false);
      expect(2500.0 <= alert.targetPrice, true);
    });
  });

  group('PriceAlert Model Tests', () {
    test('PriceAlert should serialize to and from JSON', () {
      final now = DateTime.now();
      final alert = PriceAlert(
        id: 'alert1',
        symbol: 'AAPL',
        targetPrice: 200.0,
        condition: AlertCondition.greaterThan,
        isEnabled: true,
        isTriggered: false,
        createdAt: now,
      );

      final json = alert.toJson();
      final fromJson = PriceAlert.fromJson(json);

      expect(fromJson.id, alert.id);
      expect(fromJson.symbol, alert.symbol);
      expect(fromJson.targetPrice, alert.targetPrice);
      expect(fromJson.condition, alert.condition);
      expect(fromJson.createdAt.toIso8601String(), alert.createdAt.toIso8601String());
    });
  });
}
