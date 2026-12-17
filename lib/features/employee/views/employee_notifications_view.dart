import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/enums.dart';
import '../controllers/employee_controller.dart';

class EmployeeNotificationsView extends StatelessWidget {
  const EmployeeNotificationsView({super.key});

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.reservation:
        return Icons.check_circle_outline;
      case NotificationType.cancellation:
        return Icons.cancel_outlined;
      case NotificationType.orderStatus:
        return Icons.local_dining;
      case NotificationType.menuPublished:
        return Icons.restaurant_menu;
      case NotificationType.lowStock:
        return Icons.warning_amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EmployeeController>();

    return Obx(() {
      final list = controller.myNotifications;
      final unread = controller.unreadNotificationCount;

      if (list.isEmpty) {
        return const EmptyState(
          icon: Icons.notifications_none,
          title: 'No Notifications',
          message: 'Reservation updates and menu alerts will appear here.',
        );
      }

      return Column(
        children: [
          if (unread > 0)
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$unread unread notification${unread > 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: controller.markAllNotificationsRead,
                    icon: const Icon(Icons.done_all, size: 16),
                    label: const Text('Mark all read'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final notif = list[index];
                return Card(
                  color: notif.isRead
                      ? AppColors.surface
                      : AppColors.primaryLight.withValues(alpha: 0.25),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: notif.isRead
                          ? AppColors.surfaceVariant
                          : AppColors.primaryLight,
                      child: Icon(
                        _iconFor(notif.type),
                        color: notif.isRead
                            ? AppColors.textSecondary
                            : AppColors.primaryDark,
                      ),
                    ),
                    title: Text(
                      notif.title,
                      style: TextStyle(
                        fontWeight:
                            notif.isRead ? FontWeight.w600 : FontWeight.w800,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(notif.message),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.dateTime(notif.createdAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    trailing: notif.isRead
                        ? null
                        : IconButton(
                            tooltip: 'Mark as read',
                            icon: const Icon(Icons.mark_email_read_outlined),
                            onPressed: () =>
                                controller.markNotificationRead(notif.id),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
