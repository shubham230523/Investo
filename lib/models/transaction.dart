enum TransactionType { buy, sell, deposit, withdraw }

class Transaction {
  final String id;
  final String title;
  final String? description;
  final double amount;
  final TransactionType type;
  final DateTime timestamp;

  const Transaction({
    required this.id,
    required this.title,
    this.description,
    required this.amount,
    required this.type,
    required this.timestamp,
  });
}
