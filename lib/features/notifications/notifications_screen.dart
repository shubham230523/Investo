import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers/notification_provider.dart';
import '../../models/notification.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_radius.dart';
import '../../core/widgets/empty_widget.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(notificationsProvider.notifier).markAllAsRead(),
              child: const Text('Mark all as read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyWidget(
              title: 'No Notifications',
              message: 'You are all caught up!',
              icon: Icons.notifications_none_rounded,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.m),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _NotificationTile(notification: notification);
              },
            ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  final AppNotification notification;

  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('dd MMM, hh:mm a');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: AppRadius.bM,
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(notificationsProvider.notifier).deleteNotification(notification.id);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: notification.isRead 
            ? null 
            : (isDark ? AppColors.primary.withAlpha(20) : AppColors.primary.withAlpha(10)),
        child: ListTile(
          onTap: () {
            if (!notification.isRead) {
              ref.read(notificationsProvider.notifier).markAsRead(notification.id);
            }
          },
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getTypeColor(notification.type).withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getTypeIcon(notification.type),
              color: _getTypeColor(notification.type),
              size: 20,
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  notification.title,
                  style: AppTypography.labelLarge.copyWith(
                    fontWeight: notification.isRead ? FontWeight.w600 : FontWeight.w800,
                  ),
                ),
              ),
              if (!notification.isRead)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                notification.message,
                style: AppTypography.bodySmall.copyWith(
                  color: notification.isRead ? AppColors.textSecondary : (isDark ? Colors.white70 : AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                dateFormat.format(notification.timestamp),
                style: AppTypography.bodySmall.copyWith(fontSize: 10, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.orderExecuted:
        return Icons.check_circle_outline_rounded;
      case NotificationType.priceAlert:
        return Icons.notification_important_outlined;
      case NotificationType.marketUpdate:
        return Icons.trending_up_rounded;
      case NotificationType.portfolioUpdate:
        return Icons.pie_chart_outline_rounded;
      case NotificationType.ipoUpdate:
        return Icons.new_releases_outlined;
      case NotificationType.system:
        return Icons.info_outline_rounded;
    }
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.orderExecuted:
        return AppColors.success;
      case NotificationType.priceAlert:
        return AppColors.warning;
      case NotificationType.marketUpdate:
        return AppColors.primary;
      case NotificationType.portfolioUpdate:
        return AppColors.accent;
      case NotificationType.ipoUpdate:
        return Colors.purple;
      case NotificationType.system:
        return AppColors.textSecondary;
    }
  }
}
