import '../models/order.dart';

abstract class OrderRepository {
  Future<List<Order>> getOrders();
  Future<void> placeOrder(Order order);
  Future<void> updateOrderStatus(String orderId, OrderStatus status);
}
