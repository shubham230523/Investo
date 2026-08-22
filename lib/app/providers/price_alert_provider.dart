import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/price_alert.dart';
import '../../services/price_alert_repository.dart';
import '../../mock/mock_price_alert_repository.dart';
import '../../core/storage/storage_service.dart';

final priceAlertRepositoryProvider = Provider<PriceAlertRepository>((ref) {
  return MockPriceAlertRepository(ref.watch(storageServiceProvider));
});

final priceAlertProvider = StateNotifierProvider<PriceAlertNotifier, List<PriceAlert>>((ref) {
  return PriceAlertNotifier(ref.watch(priceAlertRepositoryProvider));
});

class PriceAlertNotifier extends StateNotifier<List<PriceAlert>> {
  final PriceAlertRepository _repository;

  PriceAlertNotifier(this._repository) : super([]) {
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    state = await _repository.getAlerts();
  }

  Future<void> createAlert({
    required String symbol,
    required double targetPrice,
    required AlertCondition condition,
  }) async {
    final alert = PriceAlert(
      id: const Uuid().v4(),
      symbol: symbol,
      targetPrice: targetPrice,
      condition: condition,
      createdAt: DateTime.now(),
    );
    state = [...state, alert];
    await _repository.saveAlerts(state);
  }

  Future<void> toggleAlert(String id) async {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(isEnabled: !a.isEnabled) else a
    ];
    await _repository.saveAlerts(state);
  }

  Future<void> deleteAlert(String id) async {
    state = state.where((a) => a.id != id).toList();
    await _repository.saveAlerts(state);
  }

  Future<void> markAsTriggered(String id) async {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(isTriggered: true, isEnabled: false) else a
    ];
    await _repository.saveAlerts(state);
  }
}
