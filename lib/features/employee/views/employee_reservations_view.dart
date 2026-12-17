import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/enums.dart';
import '../controllers/employee_controller.dart';

class EmployeeReservationsView extends StatelessWidget {
  const EmployeeReservationsView({super.key});

  Color _statusBg(ReservationStatus s) {
    switch (s) {
      case ReservationStatus.reserved:
        return AppColors.infoLight;
      case ReservationStatus.preparing:
        return AppColors.warningLight;
      case ReservationStatus.ready:
        return AppColors.primaryLight;
      case ReservationStatus.completed:
        return AppColors.successLight;
      case ReservationStatus.cancelled:
        return AppColors.errorLight;
    }
  }

  Color _statusFg(ReservationStatus s) {
    switch (s) {
      case ReservationStatus.reserved:
        return AppColors.info;
      case ReservationStatus.preparing:
        return AppColors.warning;
      case ReservationStatus.ready:
        return AppColors.primaryDark;
      case ReservationStatus.completed:
        return AppColors.success;
      case ReservationStatus.cancelled:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EmployeeController>();

    return Obx(() {
      final filter = controller.reservationStatusFilter.value;
      final list = controller.myReservations;

      return Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: filter == 'all',
                  onSelected: (_) =>
                      controller.reservationStatusFilter.value = 'all',
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Active'),
                  selected: filter == 'active',
                  onSelected: (_) =>
                      controller.reservationStatusFilter.value = 'active',
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('History'),
                  selected: filter == 'history',
                  onSelected: (_) =>
                      controller.reservationStatusFilter.value = 'history',
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: list.isEmpty
                ? EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No Reservations Found',
                    message:
                        'You have no reservations matching this filter yet.',
                    actionLabel: 'Browse Menus',
                    onAction: () => controller.navIndex.value = 1,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final res = list[index];
                      final cancelCheck = controller.canCancel(res);

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        res.bookingId,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                      Text(
                                        '${res.mealType.label} • ${res.dateKey} • ${Formatters.dateTime(res.createdAt)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  StatusBadge(
                                    label: res.status.label,
                                    backgroundColor: _statusBg(res.status),
                                    textColor: _statusFg(res.status),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              ...res.items.map(
                                (item) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                          '${item.emoji} ${item.foodName} x${item.quantity}'),
                                      Text(
                                        Formatters.currency(item.subtotal),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (res.specialNotes.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Note: ${res.specialNotes}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total: ${Formatters.currency(res.totalAmount)}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (res.status.isActive)
                                    OutlinedButton.icon(
                                      onPressed: cancelCheck.success
                                          ? () async {
                                              final ok = await showConfirmDialog(
                                                context: context,
                                                title: 'Cancel Reservation?',
                                                message:
                                                    'Cancel ${res.bookingId}? Food portions will be restored to stock.',
                                                confirmLabel: 'Cancel Order',
                                                isDestructive: true,
                                              );
                                              if (!ok) return;
                                              final result = await controller
                                                  .cancelReservation(res.id);
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content:
                                                        Text(result.message),
                                                  ),
                                                );
                                              }
                                            }
                                          : null,
                                      icon: const Icon(Icons.cancel_outlined,
                                          size: 16),
                                      label: Text(cancelCheck.success
                                          ? 'Cancel Order'
                                          : 'Cutoff / Locked'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.error,
                                        side: BorderSide(
                                          color: cancelCheck.success
                                              ? AppColors.error
                                              : AppColors.border,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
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
