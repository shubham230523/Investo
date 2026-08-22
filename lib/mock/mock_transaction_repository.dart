import 'dart:convert';
import '../models/transaction.dart';
import '../services/transaction_repository.dart';
import '../core/storage/storage_service.dart';

class MockTransactionRepository implements TransactionRepository {
  final StorageService _storage;
  static const String _key = 'user_transactions';

  MockTransactionRepository(this._storage);

  @override
  Future<List<Transaction>> getTransactions() async {
    final data = _storage.getString(_key);
    if (data == null) return [];
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> addTransaction(Transaction transaction) async {
    final transactions = await getTransactions();
    final updated = [transaction, ...transactions];
    await _save(updated);
  }

  Future<void> _save(List<Transaction> transactions) async {
    final data = jsonEncode(transactions.map((e) => e.toJson()).toList());
    await _storage.setString(_key, data);
  }
}
