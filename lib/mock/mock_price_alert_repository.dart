import 'dart:convert';
import '../models/price_alert.dart';
import '../services/price_alert_repository.dart';
import '../core/storage/storage_service.dart';

class MockPriceAlertRepository implements PriceAlertRepository {
  final StorageService _storage;
  static const String _key = 'user_price_alerts';

  MockPriceAlertRepository(this._storage);

  @override
  Future<List<PriceAlert>> getAlerts() async {
    final data = _storage.getString(_key);
    if (data == null) return [];
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => PriceAlert.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> saveAlerts(List<PriceAlert> alerts) async {
    final data = jsonEncode(alerts.map((e) => e.toJson()).toList());
    await _storage.setString(_key, data);
  }
}
