import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/order.dart';
import '../../models/transaction.dart';
import '../../models/notification.dart';
import '../../services/order_repository.dart';
import '../../services/transaction_repository.dart';
import '../../mock/mock_order_repository.dart';
import '../../mock/mock_transaction_repository.dart';
import 'auth_provider.dart';
import 'stock_provider.dart';
import 'notification_provider.dart';
import '../../core/storage/storage_service.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return MockOrderRepository(ref.watch(storageServiceProvider));
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return MockTransactionRepository(ref.watch(storageServiceProvider));
});

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<Order>>((ref) {
  return OrdersNotifier(ref.watch(orderRepositoryProvider));
});

class OrdersNotifier extends StateNotifier<List<Order>> {
  final OrderRepository _repository;
  OrdersNotifier(this._repository) : super([]) {
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    state = await _repository.getOrders();
  }

  Future<void> addOrder(Order order) async {
    state = [order, ...state];
    await _repository.placeOrder(order);
  }

  Future<void> markCompleted(String id) async {
    await _repository.updateOrderStatus(id, OrderStatus.completed);
    state = [
      for (final o in state)
        if (o.id == id) o.copyWith(status: OrderStatus.completed, executedAt: DateTime.now()) else o
    ];
  }

  Future<void> cancelOrder(String id) async {
    await _repository.updateOrderStatus(id, OrderStatus.cancelled);
    state = [
      for (final o in state)
        if (o.id == id) o.copyWith(status: OrderStatus.cancelled) else o
    ];
  }
}

final transactionsProvider = StateNotifierProvider<TransactionsNotifier, List<Transaction>>((ref) {
  return TransactionsNotifier(ref.watch(transactionRepositoryProvider));
});

class TransactionsNotifier extends StateNotifier<List<Transaction>> {
  final TransactionRepository _repository;
  TransactionsNotifier(this._repository) : super([]) {
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    state = await _repository.getTransactions();
  }

  Future<void> addTransaction(Transaction transaction) async {
    state = [transaction, ...state];
    await _repository.addTransaction(transaction);
  }
}

// Manages the actual trading logic
final tradeExecutionProvider = Provider((ref) => TradeExecutionService(ref));

class TradeExecutionService {
  final Ref _ref;
  TradeExecutionService(this._ref);

  Future<void> buyStock({
    required String symbol,
    required double quantity,
    required double price,
    required OrderType type,
    required double totalCost,
  }) async {
    final orderId = const Uuid().v4();
    final now = DateTime.now();

    final order = Order(
      id: orderId,
      stockSymbol: symbol,
      quantity: quantity,
      price: price,
      type: type,
      status: OrderStatus.pending,
      side: OrderSide.buy,
      createdAt: now,
    );

    // 1. Place Pending Order
    await _ref.read(ordersProvider.notifier).addOrder(order);

    // Simulate network/execution delay
    Timer(const Duration(seconds: 2), () async {
      // 2. Update Order Status
      await _ref.read(ordersProvider.notifier).markCompleted(orderId);

      // 3. Update User Balance
      final authNotifier = _ref.read(authStateProvider.notifier);
      final currentUser = _ref.read(authStateProvider).value;
      if (currentUser != null) {
        authNotifier.updateBalance(currentUser.balance - totalCost);
      }

      // 4. Update Holdings
      final stockRepo = _ref.read(stockRepositoryProvider);
      await stockRepo.addHolding(symbol, quantity, price);
      _ref.invalidate(holdingsProvider);
      
      // 5. Create Transaction
      await _ref.read(transactionsProvider.notifier).addTransaction(Transaction(
        id: const Uuid().v4(),
        title: 'Buy $symbol',
        description: 'Purchased $quantity shares of $symbol',
        amount: totalCost,
        quantity: quantity,
        stockSymbol: symbol,
        type: TransactionType.buy,
        timestamp: DateTime.now(),
      ));

      // 6. Create Notification
      await _ref.read(notificationsProvider.notifier).addNotification(AppNotification(
        id: const Uuid().v4(),
        title: 'Order Executed',
        message: 'Your buy order for $quantity shares of $symbol has been completed.',
        timestamp: DateTime.now(),
        type: NotificationType.orderExecuted,
      ));
    });
  }

  Future<void> sellStock({
    required String symbol,
    required double quantity,
    required double price,
    required OrderType type,
    required double totalProceeds,
  }) async {
    final orderId = const Uuid().v4();
    final now = DateTime.now();

    final order = Order(
      id: orderId,
      stockSymbol: symbol,
      quantity: quantity,
      price: price,
      type: type,
      status: OrderStatus.pending,
      side: OrderSide.sell,
      createdAt: now,
    );

    // 1. Place Pending Order
    await _ref.read(ordersProvider.notifier).addOrder(order);

    // Simulate network/execution delay
    Timer(const Duration(seconds: 2), () async {
      // 2. Update Order Status
      await _ref.read(ordersProvider.notifier).markCompleted(orderId);

      // 3. Update User Balance
      final authNotifier = _ref.read(authStateProvider.notifier);
      final currentUser = _ref.read(authStateProvider).value;
      if (currentUser != null) {
        authNotifier.updateBalance(currentUser.balance + totalProceeds);
      }

      // 4. Update Holdings
      final stockRepo = _ref.read(stockRepositoryProvider);
      await stockRepo.removeHolding(symbol, quantity);
      _ref.invalidate(holdingsProvider);

      // 5. Create Transaction
      await _ref.read(transactionsProvider.notifier).addTransaction(Transaction(
            id: const Uuid().v4(),
            title: 'Sell $symbol',
            description: 'Sold $quantity shares of $symbol',
            amount: totalProceeds,
            quantity: quantity,
            stockSymbol: symbol,
            type: TransactionType.sell,
            timestamp: DateTime.now(),
          ));

      // 6. Create Notification
      await _ref.read(notificationsProvider.notifier).addNotification(AppNotification(
            id: const Uuid().v4(),
            title: 'Order Executed',
            message: 'Your sell order for $quantity shares of $symbol has been completed.',
            timestamp: DateTime.now(),
            type: NotificationType.orderExecuted,
          ));
    });
  }
}
