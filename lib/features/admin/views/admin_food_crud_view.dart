import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/food_item_card.dart';
import '../controllers/admin_controller.dart';
import '../widgets/food_item_form_dialog.dart';

class AdminFoodCrudView extends StatelessWidget {
  const AdminFoodCrudView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Obx(() {
      final items = controller.filteredFoodItems;
      final cols = Responsive.gridColumns(context, maxColumns: 3);

      return Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search food catalog...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (v) => controller.foodSearchQuery.value = v,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => const FoodItemFormDialog(),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Dish'),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.fastfood_outlined,
                    title: 'No Food Items',
                    message: 'Add a dish to populate your canteen catalog.',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 235,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, index) {
                      final item = items[index];
                      return FoodItemCard(
                        item: item,
                        trailingAction: PopupMenuButton<String>(
                          onSelected: (action) async {
                            if (action == 'edit') {
                              await showDialog(
                                context: context,
                                builder: (_) =>
                                    FoodItemFormDialog(existing: item),
                              );
                            } else if (action == 'toggle') {
                              await controller.saveFoodItem(
                                item.copyWith(isAvailable: !item.isAvailable),
                              );
                            } else if (action == 'delete') {
                              final ok = await showConfirmDialog(
                                context: context,
                                title: 'Delete ${item.name}?',
                                message:
                                    'This removes the dish from the catalog and all daily menus.',
                                confirmLabel: 'Delete',
                                isDestructive: true,
                              );
                              if (ok) {
                                await controller.deleteFoodItem(item.id);
                              }
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit Dish'),
                            ),
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text(item.isAvailable
                                  ? 'Mark Unavailable'
                                  : 'Mark Available'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete',
                                  style: TextStyle(color: AppColors.error)),
                            ),
                          ],
                        ),
                        bottomBar: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.mealTypes.map((m) => m.label).join(', '),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              item.isAvailable ? 'Active' : 'Hidden',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: item.isAvailable
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                          ],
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
