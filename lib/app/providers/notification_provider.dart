import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/notification.dart';
import '../../services/notification_repository.dart';
import '../../mock/mock_notification_repository.dart';
import '../../core/storage/storage_service.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return MockNotificationRepository(ref.watch(storageServiceProvider));
});

final notificationsProvider = StateNotifierProvider<NotificationsNotifier, List<AppNotification>>((ref) {
  return NotificationsNotifier(ref.watch(notificationRepositoryProvider));
});

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  final NotificationRepository _repository;

  NotificationsNotifier(this._repository) : super([]) {
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    state = await _repository.getNotifications();
  }

  Future<void> addNotification(AppNotification notification) async {
    state = [notification, ...state];
    await _repository.saveNotifications(state);
  }

  Future<void> markAsRead(String id) async {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n
    ];
    await _repository.saveNotifications(state);
  }

  Future<void> markAllAsRead() async {
    state = [
      for (final n in state) n.copyWith(isRead: true)
    ];
    await _repository.saveNotifications(state);
  }

  Future<void> deleteNotification(String id) async {
    state = state.where((n) => n.id != id).toList();
    await _repository.saveNotifications(state);
  }
}

final unreadNotificationsCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});
