import 'dart:convert';
import '../models/notification.dart';
import '../services/notification_repository.dart';
import '../core/storage/storage_service.dart';

class MockNotificationRepository implements NotificationRepository {
  final StorageService _storage;
  static const String _key = 'user_notifications';

  MockNotificationRepository(this._storage);

  @override
  Future<List<AppNotification>> getNotifications() async {
    final data = _storage.getString(_key);
    if (data == null) return [];
    
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> saveNotifications(List<AppNotification> notifications) async {
    final data = jsonEncode(notifications.map((e) => e.toJson()).toList());
    await _storage.setString(_key, data);
  }
}
