import '../models/price_alert.dart';

abstract class PriceAlertRepository {
  Future<List<PriceAlert>> getAlerts();
  Future<void> saveAlerts(List<PriceAlert> alerts);
}
