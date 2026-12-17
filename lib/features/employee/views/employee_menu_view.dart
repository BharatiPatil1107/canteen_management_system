import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/food_item_card.dart';
import '../../../data/models/enums.dart';
import '../controllers/employee_controller.dart';
import '../widgets/cart_bottom_sheet.dart';

class EmployeeMenuView extends StatelessWidget {
  const EmployeeMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EmployeeController>();

    return Obx(() {
      final selectedMeal = controller.selectedMealType.value;
      final menu = controller.currentPublishedMenu;
      final slotCheck = controller.currentSlotValidation;
      final items = controller.filteredMenuItems;
      final cartCount = controller.cartItemCount;
      final cartTotal = controller.cartTotalAmount;
      final cols = Responsive.gridColumns(context, maxColumns: 3);

      return Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: MealType.values.map((meal) {
                      final isSelected = meal == selectedMeal;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(meal.label),
                          selected: isSelected,
                          onSelected: (_) => controller.selectMealType(meal),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search dishes or categories...',
                          prefixIcon: Icon(Icons.search),
                          isDense: true,
                        ),
                        onChanged: (v) => controller.searchQuery.value = v,
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<DietaryType?>(
                      tooltip: 'Filter by Dietary Preference',
                      initialValue: controller.selectedDietaryFilter.value,
                      onSelected: (val) =>
                          controller.selectedDietaryFilter.value = val,
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: null,
                          child: Text('All Dietary'),
                        ),
                        ...DietaryType.values.map(
                          (d) => PopupMenuItem(
                            value: d,
                            child: Text(d.label),
                          ),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.filter_list, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              controller.selectedDietaryFilter.value?.label ??
                                  'All',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (menu != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: slotCheck.success
                          ? AppColors.primaryLight.withValues(alpha: 0.5)
                          : AppColors.warningLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          slotCheck.success
                              ? Icons.info_outline
                              : Icons.lock_clock,
                          size: 16,
                          color: slotCheck.success
                              ? AppColors.primaryDark
                              : AppColors.warning,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            slotCheck.success
                                ? '${selectedMeal.servingWindow} • Cutoff ${controller.cutoffFormatted(selectedMeal)}${menu.notes.isNotEmpty ? ' • ${menu.notes}' : ''}'
                                : slotCheck.message,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: slotCheck.success
                                  ? AppColors.primaryDark
                                  : AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: menu == null
                ? EmptyState(
                    icon: Icons.unpublished_outlined,
                    title: '${selectedMeal.label} Menu Not Published',
                    message:
                        'Canteen staff has not published today\'s ${selectedMeal.label.toLowerCase()} menu yet. Please check back soon.',
                  )
                : items.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: 'No Matching Dishes',
                        message:
                            'Try clearing your search or dietary filter.',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 230,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final qty = controller.cart[item.id] ?? 0;
                          final canOrder =
                              slotCheck.success && item.stockQuantity > 0;

                          return FoodItemCard(
                            item: item,
                            bottomBar: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  qty > 0
                                      ? 'In Tray: $qty'
                                      : (item.stockQuantity > 0
                                          ? 'Available'
                                          : 'Sold Out'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: qty > 0
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                if (qty == 0)
                                  ElevatedButton.icon(
                                    onPressed: canOrder
                                        ? () {
                                            final res = controller
                                                .incrementItem(item);
                                            if (!res.success) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(res.message)),
                                              );
                                            }
                                          }
                                        : null,
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Add'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                    ),
                                  )
                                else
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton.outlined(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () =>
                                            controller.decrementItem(item),
                                        icon: const Icon(Icons.remove,
                                            size: 16),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        child: Text(
                                          '$qty',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      IconButton.filled(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: canOrder
                                            ? () {
                                                final res = controller
                                                    .incrementItem(item);
                                                if (!res.success) {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content:
                                                          Text(res.message),
                                                    ),
                                                  );
                                                }
                                              }
                                            : null,
                                        icon: const Icon(Icons.add, size: 16),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
          if (cartCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$cartCount item${cartCount > 1 ? 's' : ''} in ${selectedMeal.label} tray',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Total: ${Formatters.currency(cartTotal)}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => const CartBottomSheet(),
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: const Text('Review & Reserve'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }
}
