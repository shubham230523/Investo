enum OrderType { market, limit }
enum OrderStatus { pending, completed, cancelled, failed }
enum OrderSide { buy, sell }

class Order {
  final String id;
  final String stockSymbol;
  final double quantity;
  final double price;
  final OrderType type;
  final OrderStatus status;
  final OrderSide side;
  final DateTime createdAt;
  final DateTime? executedAt;

  const Order({
    required this.id,
    required this.stockSymbol,
    required this.quantity,
    required this.price,
    required this.type,
    required this.status,
    required this.side,
    required this.createdAt,
    this.executedAt,
  });

  Order copyWith({
    OrderStatus? status,
    DateTime? executedAt,
  }) {
    return Order(
      id: id,
      stockSymbol: stockSymbol,
      quantity: quantity,
      price: price,
      type: type,
      status: status ?? this.status,
      side: side,
      createdAt: createdAt,
      executedAt: executedAt ?? this.executedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stockSymbol': stockSymbol,
      'quantity': quantity,
      'price': price,
      'type': type.name,
      'status': status.name,
      'side': side.name,
      'createdAt': createdAt.toIso8601String(),
      'executedAt': executedAt?.toIso8601String(),
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      stockSymbol: json['stockSymbol'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      type: OrderType.values.byName(json['type'] as String),
      status: OrderStatus.values.byName(json['status'] as String),
      side: OrderSide.values.byName(json['side'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      executedAt: json['executedAt'] != null ? DateTime.parse(json['executedAt'] as String) : null,
    );
  }
}
