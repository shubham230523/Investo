import 'dart:convert';
import '../models/order.dart';
import '../services/order_repository.dart';
import '../core/storage/storage_service.dart';

class MockOrderRepository implements OrderRepository {
  final StorageService _storage;
  static const String _key = 'user_orders';

  MockOrderRepository(this._storage);

  @override
  Future<List<Order>> getOrders() async {
    final data = _storage.getString(_key);
    if (data == null) return [];
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> placeOrder(Order order) async {
    final orders = await getOrders();
    final updated = [order, ...orders];
    await _save(updated);
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final orders = await getOrders();
    final index = orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      final List<Order> updated = List.from(orders);
      updated[index] = updated[index].copyWith(
        status: status,
        executedAt: status == OrderStatus.completed ? DateTime.now() : null,
      );
      await _save(updated);
    }
  }

  Future<void> _save(List<Order> orders) async {
    final data = jsonEncode(orders.map((e) => e.toJson()).toList());
    await _storage.setString(_key, data);
  }
}
