import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/enums.dart';
import '../controllers/admin_controller.dart';

class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Obx(() {
      final cols = Responsive.gridColumns(context, maxColumns: 4);
      final lowStock = controller.lowStockItems;
      final breakdown = controller.mealBreakdownToday;
      final maxMeal =
          breakdown.values.fold<int>(1, (a, b) => a > b ? a : b);

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (lowStock.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: AppColors.warning),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${lowStock.length} item${lowStock.length > 1 ? 's' : ''} running low on stock: ${lowStock.map((e) => '${e.name} (${e.stockQuantity})').join(', ')}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => controller.navIndex.value = 3,
                    child: const Text('Restock'),
                  ),
                ],
              ),
            ),
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: Responsive.isMobile(context) ? 2.8 : 2.1,
            children: [
              StatCard(
                title: 'Today\'s Orders',
                value: '${controller.totalTodayOrders}',
                subtitle: '${controller.totalTodayMeals} total portions',
                icon: Icons.receipt_long,
                color: AppColors.primary,
                onTap: () => controller.navIndex.value = 4,
              ),
              StatCard(
                title: 'Today\'s Revenue',
                value: Formatters.currency(controller.totalTodayRevenue),
                subtitle: 'Confirmed & active',
                icon: Icons.payments_outlined,
                color: AppColors.success,
                onTap: () => controller.navIndex.value = 6,
              ),
              StatCard(
                title: 'Low-Stock Alerts',
                value: '${lowStock.length}',
                subtitle: 'Items below threshold',
                icon: Icons.inventory_2_outlined,
                color: lowStock.isNotEmpty ? AppColors.warning : AppColors.info,
                onTap: () => controller.navIndex.value = 3,
              ),
              StatCard(
                title: 'Active Employees',
                value: '${controller.activeEmployeesCount}',
                subtitle: 'Registered staff',
                icon: Icons.people_outline,
                color: AppColors.info,
                onTap: () => controller.navIndex.value = 5,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today\'s Meal Slot Breakdown (Portions)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  ...MealType.values.map((meal) {
                    final count = breakdown[meal] ?? 0;
                    final menu = controller.getMenuForBuilder(meal);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    meal.label,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(
                                    label: menu.isPublished
                                        ? (menu.isLocked
                                            ? 'Locked'
                                            : 'Published')
                                        : 'Draft',
                                    backgroundColor: menu.isPublished
                                        ? (menu.isLocked
                                            ? AppColors.errorLight
                                            : AppColors.successLight)
                                        : AppColors.surfaceVariant,
                                    textColor: menu.isPublished
                                        ? (menu.isLocked
                                            ? AppColors.error
                                            : AppColors.success)
                                        : AppColors.textSecondary,
                                  ),
                                ],
                              ),
                              Text(
                                '$count portions',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: count / maxMeal,
                              minHeight: 8,
                              backgroundColor: AppColors.surfaceVariant,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Reservations',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => controller.navIndex.value = 4,
                child: const Text('Manage All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...controller.filteredReservations.take(4).map(
                (r) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      '${r.bookingId} • ${r.userName}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${r.mealType.label} • ${r.totalQuantity} items • ${Formatters.currency(r.totalAmount)}',
                    ),
                    trailing: StatusBadge(
                      label: r.status.label,
                      backgroundColor: AppColors.infoLight,
                      textColor: AppColors.info,
                    ),
                  ),
                ),
              ),
        ],
      );
    });
  }
}
