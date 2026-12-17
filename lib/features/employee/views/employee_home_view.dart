import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/enums.dart';
import '../controllers/employee_controller.dart';

class EmployeeHomeView extends StatelessWidget {
  const EmployeeHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EmployeeController>();

    return Obx(() {
      final user = controller.user;
      final activeOrders = controller.myReservations
          .where((r) => r.status.isActive)
          .toList();
      final totalOrders = controller.myReservations.length;
      final unread = controller.unreadNotificationCount;
      final cols = Responsive.gridColumns(context, maxColumns: 3);

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, ${user?.name.split(' ').first ?? 'Employee'}!',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${Formatters.date(DateTime.now())} • ${user?.department ?? ''}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                        ),
                        onPressed: () => controller.navIndex.value = 1,
                        icon: const Icon(Icons.restaurant_menu, size: 18),
                        label: const Text('Reserve Today\'s Meal'),
                      ),
                    ],
                  ),
                ),
                if (!Responsive.isMobile(context))
                  const Icon(
                    Icons.fastfood_rounded,
                    size: 72,
                    color: Colors.white24,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: Responsive.isMobile(context) ? 2.8 : 2.2,
            children: [
              StatCard(
                title: 'Active Reservations',
                value: '${activeOrders.length}',
                subtitle: 'Ready or in progress',
                icon: Icons.receipt_long,
                color: AppColors.primary,
                onTap: () => controller.navIndex.value = 2,
              ),
              StatCard(
                title: 'Total Orders',
                value: '$totalOrders',
                subtitle: 'All-time meal bookings',
                icon: Icons.history,
                color: AppColors.info,
                onTap: () => controller.navIndex.value = 2,
              ),
              StatCard(
                title: 'Unread Alerts',
                value: '$unread',
                subtitle: 'Order & menu updates',
                icon: Icons.notifications_active,
                color: AppColors.secondary,
                onTap: () => controller.navIndex.value = 3,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Today\'s Meal Windows',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: Responsive.isMobile(context) ? 2.0 : 1.55,
            children: MealType.values.map((meal) {
              final menu = controller.publishedMenuFor(meal);
              final cutoffPassed = controller.isCutoffPassedFor(meal);
              final isLocked = menu?.isLocked ?? false;
              final isPublished = menu != null;

              String statusLabel = 'Not Published';
              Color statusBg = AppColors.surfaceVariant;
              Color statusFg = AppColors.textSecondary;

              if (isPublished) {
                if (isLocked) {
                  statusLabel = 'Locked';
                  statusBg = AppColors.errorLight;
                  statusFg = AppColors.error;
                } else if (cutoffPassed) {
                  statusLabel = 'Cutoff Passed';
                  statusBg = AppColors.warningLight;
                  statusFg = AppColors.warning;
                } else {
                  statusLabel = 'Open for Booking';
                  statusBg = AppColors.successLight;
                  statusFg = AppColors.success;
                }
              }

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              meal.label,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: statusLabel,
                            backgroundColor: statusBg,
                            textColor: statusFg,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Serving: ${meal.servingWindow}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'Cutoff: ${controller.cutoffFormatted(meal)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            controller.selectMealType(meal);
                            controller.navIndex.value = 1;
                          },
                          child: Text(
                            isPublished
                                ? 'View Menu (${menu.foodItemIds.length} items)'
                                : 'Check Menu',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (activeOrders.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Active Reservations',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () => controller.navIndex.value = 2,
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...activeOrders
                .take(2)
                .map(
                  (res) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primaryLight,
                        child: const Icon(
                          Icons.confirmation_number,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      title: Text(
                        '${res.bookingId} • ${res.mealType.label}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        res.items
                            .map((i) => '${i.foodName} x${i.quantity}')
                            .join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: StatusBadge(
                        label: res.status.label,
                        backgroundColor: AppColors.infoLight,
                        textColor: AppColors.info,
                      ),
                      onTap: () => controller.navIndex.value = 2,
                    ),
                  ),
                ),
          ],
        ],
      );
    });
  }
}
