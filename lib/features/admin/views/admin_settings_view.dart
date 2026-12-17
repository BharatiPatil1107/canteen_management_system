import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../data/models/canteen_settings_model.dart';
import '../../../data/models/enums.dart';
import '../controllers/admin_controller.dart';

class AdminSettingsView extends StatelessWidget {
  const AdminSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Obx(() {
      final cfg = controller.settings;

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Enforce Reservation Cutoff Times'),
                  subtitle: const Text(
                    'Disable to test bookings at any hour during client demos',
                  ),
                  value: cfg.enforceCutoffValidation,
                  onChanged: (val) => controller.updateSettings(
                    cfg.copyWith(enforceCutoffValidation: val),
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Automatic Notifications'),
                  subtitle: const Text(
                    'Notify employees on booking, cancellation, and status updates',
                  ),
                  value: cfg.enableAutoNotifications,
                  onChanged: (val) => controller.updateSettings(
                    cfg.copyWith(enableAutoNotifications: val),
                  ),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Max Items Per Reservation'),
                  subtitle:
                      Text('${cfg.maxItemsPerReservation} portions maximum'),
                  trailing: DropdownButton<int>(
                    value: cfg.maxItemsPerReservation,
                    underline: const SizedBox.shrink(),
                    items: [2, 3, 5, 8, 10]
                        .map((n) =>
                            DropdownMenuItem(value: n, child: Text('$n')))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        controller.updateSettings(
                          cfg.copyWith(maxItemsPerReservation: val),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Meal Cutoff Times',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                ...MealType.values.map((meal) {
                  final cutoff = cfg.cutoffTimes[meal]!;
                  return ListTile(
                    title: Text(meal.label),
                    subtitle: Text('Serving: ${meal.servingWindow}'),
                    trailing: OutlinedButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                              hour: cutoff.hour, minute: cutoff.minute),
                        );
                        if (picked != null) {
                          final updated = Map<MealType, MealCutoffTime>.from(
                              cfg.cutoffTimes);
                          updated[meal] = MealCutoffTime(
                              hour: picked.hour, minute: picked.minute);
                          await controller
                              .updateSettings(cfg.copyWith(cutoffTimes: updated));
                        }
                      },
                      child: Text(
                          Formatters.timeOfDay(cutoff.hour, cutoff.minute)),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await showConfirmDialog(
                context: context,
                title: 'Reset Demo Data?',
                message:
                    'This restores all menus, food stock, reservations, and settings to the initial demo state.',
                confirmLabel: 'Reset Data',
                isDestructive: true,
              );
              if (ok) {
                await controller.resetDemoData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Demo data restored to defaults.')),
                  );
                }
              }
            },
            icon: const Icon(Icons.restart_alt, color: AppColors.error),
            label: const Text(
              'Reset Demo Data to Initial State',
              style: TextStyle(color: AppColors.error),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.error),
            ),
          ),
        ],
      );
    });
  }
}
