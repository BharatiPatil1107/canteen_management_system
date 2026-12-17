import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../data/models/enums.dart';
import '../../../data/services/canteen_store.dart';
import '../controllers/admin_controller.dart';

class AdminReportsView extends StatelessWidget {
  const AdminReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();
    final store = Get.find<CanteenStore>();

    return Obx(() {
      final csv = controller.generateReservationsCsv();
      final totalRev = store.reservations
          .where((r) => r.status != ReservationStatus.cancelled)
          .fold<double>(0, (s, r) => s + r.totalAmount);
      final completedCount = store.reservations
          .where((r) => r.status == ReservationStatus.completed)
          .length;
      final cancelledCount = store.reservations
          .where((r) => r.status == ReservationStatus.cancelled)
          .length;

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 240,
                child: StatCard(
                  title: 'Cumulative Revenue',
                  value: Formatters.currency(totalRev),
                  icon: Icons.attach_money,
                  color: AppColors.success,
                ),
              ),
              SizedBox(
                width: 240,
                child: StatCard(
                  title: 'Completed Orders',
                  value: '$completedCount',
                  icon: Icons.check_circle_outline,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(
                width: 240,
                child: StatCard(
                  title: 'Cancelled Orders',
                  value: '$cancelledCount',
                  icon: Icons.cancel_outlined,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Reservations CSV Export',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await CsvExporter.copyToClipboard(csv);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'CSV report copied to clipboard!'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('Copy CSV'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SelectableText(
                        csv,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ),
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
