import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/services/canteen_store.dart';
import '../controllers/admin_controller.dart';

class AdminInventoryView extends StatelessWidget {
  const AdminInventoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();
    final store = Get.find<CanteenStore>();

    return Obx(() {
      final items = store.foodItems.toList()
        ..sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));
      final lowCount = controller.lowStockItems.length;

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (lowCount > 0)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: AppColors.error),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '$lowCount item${lowCount > 1 ? 's' : ''} at or below low-stock threshold. Use quick restock buttons below.',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ...items.map((item) {
            final isOut = item.isOutOfStock;
            final isLow = item.isLowStock && !isOut;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Text(item.emoji, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              StatusBadge(
                                label: isOut
                                    ? 'Out of Stock (0)'
                                    : isLow
                                        ? 'Low: ${item.stockQuantity}'
                                        : 'In Stock: ${item.stockQuantity}',
                                backgroundColor: isOut
                                    ? AppColors.errorLight
                                    : isLow
                                        ? AppColors.warningLight
                                        : AppColors.successLight,
                                textColor: isOut
                                    ? AppColors.error
                                    : isLow
                                        ? AppColors.warning
                                        : AppColors.success,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Alert ≤ ${item.lowStockThreshold}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: 4,
                      children: [
                        OutlinedButton(
                          onPressed: () => controller.adjustStock(item.id, -5),
                          child: const Text('-5'),
                        ),
                        OutlinedButton(
                          onPressed: () => controller.adjustStock(item.id, -1),
                          child: const Text('-1'),
                        ),
                        ElevatedButton(
                          onPressed: () => controller.adjustStock(item.id, 5),
                          child: const Text('+5'),
                        ),
                        ElevatedButton(
                          onPressed: () => controller.adjustStock(item.id, 15),
                          child: const Text('+15'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      );
    });
  }
}
