import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/enums.dart';
import '../../../data/services/canteen_store.dart';
import '../controllers/admin_controller.dart';

class AdminMenuBuilderView extends StatelessWidget {
  const AdminMenuBuilderView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();
    final store = Get.find<CanteenStore>();

    return Obx(() {
      final selectedMeal = controller.menuBuilderMealType.value;
      final menu = controller.getMenuForBuilder(selectedMeal);
      final allFoods = store.foodItems;

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: MealType.values.map((m) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(m.label),
                    selected: m == selectedMeal,
                    onSelected: (_) =>
                        controller.menuBuilderMealType.value = m,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${selectedMeal.label} Menu (${menu.dateKey})',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${menu.foodItemIds.length} dishes selected',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      StatusBadge(
                        label: menu.isPublished ? 'Published' : 'Draft',
                        backgroundColor: menu.isPublished
                            ? AppColors.successLight
                            : AppColors.surfaceVariant,
                        textColor: menu.isPublished
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Publish Menu to Employees'),
                    subtitle: const Text(
                        'Only published menus are visible in the Employee portal'),
                    value: menu.isPublished,
                    onChanged: (_) =>
                        controller.toggleMenuPublished(selectedMeal),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Lock Reservations'),
                    subtitle: const Text(
                        'Prevents new bookings and employee cancellations for this slot'),
                    value: menu.isLocked,
                    onChanged: (_) =>
                        controller.toggleMenuLocked(selectedMeal),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Select Dishes for This Menu',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...allFoods.map((food) {
            final isIncluded = menu.foodItemIds.contains(food.id);
            final recommended = food.mealTypes.contains(selectedMeal);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: CheckboxListTile(
                value: isIncluded,
                onChanged: (_) =>
                    controller.toggleFoodInMenu(selectedMeal, food.id),
                secondary: Text(food.emoji, style: const TextStyle(fontSize: 24)),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        food.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (recommended)
                      const StatusBadge(
                        label: 'Match',
                        backgroundColor: AppColors.primaryLight,
                        textColor: AppColors.primaryDark,
                      ),
                  ],
                ),
                subtitle: Text(
                  '${food.category} • ${Formatters.currency(food.price)} • Stock: ${food.stockQuantity}',
                ),
              ),
            );
          }),
        ],
      );
    });
  }
}
