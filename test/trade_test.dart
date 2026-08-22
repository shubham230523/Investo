import 'package:flutter_test/flutter_test.dart';
import 'package:stockx/models/order.dart';
import 'package:stockx/models/transaction.dart';

void main() {
  group('Order Model Tests', () {
    test('Order should create with correct values', () {
      final now = DateTime.now();
      final order = Order(
        id: '1',
        stockSymbol: 'RELIANCE',
        quantity: 10,
        price: 2500,
        type: OrderType.market,
        status: OrderStatus.pending,
        side: OrderSide.buy,
        createdAt: now,
      );

      expect(order.id, '1');
      expect(order.stockSymbol, 'RELIANCE');
      expect(order.quantity, 10);
      expect(order.price, 2500);
      expect(order.status, OrderStatus.pending);
    });

    test('Order copyWith should update status', () {
      final now = DateTime.now();
      final order = Order(
        id: '1',
        stockSymbol: 'RELIANCE',
        quantity: 10,
        price: 2500,
        type: OrderType.market,
        status: OrderStatus.pending,
        side: OrderSide.buy,
        createdAt: now,
      );

      final updated = order.copyWith(status: OrderStatus.completed, executedAt: now);
      expect(updated.status, OrderStatus.completed);
      expect(updated.executedAt, now);
    });

    test('Order should support both buy and sell sides', () {
      final now = DateTime.now();
      final buyOrder = Order(
        id: 'buy',
        stockSymbol: 'TCS',
        quantity: 1,
        price: 3900,
        type: OrderType.market,
        status: OrderStatus.pending,
        side: OrderSide.buy,
        createdAt: now,
      );
      
      final sellOrder = Order(
        id: 'sell',
        stockSymbol: 'TCS',
        quantity: 1,
        price: 4000,
        type: OrderType.limit,
        status: OrderStatus.pending,
        side: OrderSide.sell,
        createdAt: now,
      );

      expect(buyOrder.side, OrderSide.buy);
      expect(sellOrder.side, OrderSide.sell);
    });

    test('Order should serialize to and from JSON', () {
      final now = DateTime.now();
      final order = Order(
        id: 'json_test',
        stockSymbol: 'RELIANCE',
        quantity: 5,
        price: 2450.50,
        type: OrderType.limit,
        status: OrderStatus.completed,
        side: OrderSide.buy,
        createdAt: now,
        executedAt: now,
      );

      final json = order.toJson();
      final fromJson = Order.fromJson(json);

      expect(fromJson.id, order.id);
      expect(fromJson.stockSymbol, order.stockSymbol);
      expect(fromJson.quantity, order.quantity);
      expect(fromJson.price, order.price);
      expect(fromJson.type, order.type);
      expect(fromJson.status, order.status);
      expect(fromJson.side, order.side);
      expect(fromJson.createdAt.toIso8601String(), order.createdAt.toIso8601String());
      expect(fromJson.executedAt?.toIso8601String(), order.executedAt?.toIso8601String());
    });
  });

  group('Transaction Model Tests', () {
    test('Transaction should create with correct values', () {
      final now = DateTime.now();
      final tx = Transaction(
        id: 'tx1',
        title: 'Buy RELIANCE',
        amount: 25000,
        quantity: 10,
        stockSymbol: 'RELIANCE',
        type: TransactionType.buy,
        timestamp: now,
      );

      expect(tx.id, 'tx1');
      expect(tx.type, TransactionType.buy);
      expect(tx.status, TransactionStatus.completed);
    });

    test('Transaction should serialize to and from JSON', () {
      final now = DateTime.now();
      final tx = Transaction(
        id: 'tx_json',
        title: 'Dividend',
        amount: 500,
        type: TransactionType.dividend,
        timestamp: now,
      );

      final json = tx.toJson();
      final fromJson = Transaction.fromJson(json);

      expect(fromJson.id, tx.id);
      expect(fromJson.type, tx.type);
      expect(fromJson.timestamp.toIso8601String(), tx.timestamp.toIso8601String());
    });
  });
}
