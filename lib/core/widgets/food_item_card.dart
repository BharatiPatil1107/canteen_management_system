import 'package:flutter/material.dart';
import '../../data/models/enums.dart';
import '../../data/models/food_item_model.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';

class FoodItemCard extends StatelessWidget {
  final FoodItemModel item;
  final Widget? trailingAction;
  final Widget? bottomBar;

  const FoodItemCard({
    super.key,
    required this.item,
    this.trailingAction,
    this.bottomBar,
  });

  Color _dietaryBg(DietaryType type) {
    switch (type) {
      case DietaryType.veg:
        return AppColors.successLight;
      case DietaryType.vegan:
        return const Color(0xFFD1FAE5);
      case DietaryType.nonVeg:
        return AppColors.errorLight;
    }
  }

  Color _dietaryFg(DietaryType type) {
    switch (type) {
      case DietaryType.veg:
        return AppColors.success;
      case DietaryType.vegan:
        return const Color(0xFF047857);
      case DietaryType.nonVeg:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = item.stockQuantity <= 0;
    final isLowStock = item.isLowStock && !isOutOfStock;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            Formatters.currency(item.price),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (trailingAction != null) ...[
                  const SizedBox(width: 8),
                  trailingAction!,
                ],
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                StatusBadge(
                  label: item.dietaryType.label,
                  backgroundColor: _dietaryBg(item.dietaryType),
                  textColor: _dietaryFg(item.dietaryType),
                ),
                StatusBadge(
                  label: item.category,
                  backgroundColor: AppColors.surfaceVariant,
                  textColor: AppColors.textSecondary,
                ),
                StatusBadge(
                  label: '${item.calories} kcal',
                  backgroundColor: AppColors.infoLight,
                  textColor: AppColors.info,
                ),
                StatusBadge(
                  label: isOutOfStock
                      ? 'Out of Stock'
                      : isLowStock
                          ? 'Low: ${item.stockQuantity} left'
                          : '${item.stockQuantity} in stock',
                  backgroundColor: isOutOfStock
                      ? AppColors.errorLight
                      : isLowStock
                          ? AppColors.warningLight
                          : AppColors.successLight,
                  textColor: isOutOfStock
                      ? AppColors.error
                      : isLowStock
                          ? AppColors.warning
                          : AppColors.success,
                ),
              ],
            ),
            if (bottomBar != null) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 10),
              bottomBar!,
            ],
          ],
        ),
      ),
    );
  }
}
