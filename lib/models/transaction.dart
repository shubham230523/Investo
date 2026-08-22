enum TransactionType { buy, sell, deposit, withdraw, dividend }
enum TransactionStatus { completed, pending, failed }

class Transaction {
  final String id;
  final String title;
  final String? description;
  final double amount;
  final double? quantity;
  final String? stockSymbol;
  final TransactionType type;
  final TransactionStatus status;
  final DateTime timestamp;

  const Transaction({
    required this.id,
    required this.title,
    this.description,
    required this.amount,
    this.quantity,
    this.stockSymbol,
    required this.type,
    this.status = TransactionStatus.completed,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'amount': amount,
      'quantity': quantity,
      'stockSymbol': stockSymbol,
      'type': type.name,
      'status': status.name,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      amount: (json['amount'] as num).toDouble(),
      quantity: json['quantity'] != null ? (json['quantity'] as num).toDouble() : null,
      stockSymbol: json['stockSymbol'] as String?,
      type: TransactionType.values.byName(json['type'] as String),
      status: TransactionStatus.values.byName(json['status'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
