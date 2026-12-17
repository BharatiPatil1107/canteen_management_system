import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/enums.dart';
import '../controllers/admin_controller.dart';

class AdminReservationsView extends StatelessWidget {
  const AdminReservationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Obx(() {
      final list = controller.filteredReservations;

      return Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search by Booking ID, employee name or code...',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (v) =>
                      controller.reservationSearchQuery.value = v,
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All Statuses'),
                        selected:
                            controller.reservationStatusFilter.value == null,
                        onSelected: (_) =>
                            controller.reservationStatusFilter.value = null,
                      ),
                      const SizedBox(width: 6),
                      ...ReservationStatus.values.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(s.label),
                            selected:
                                controller.reservationStatusFilter.value == s,
                            onSelected: (_) =>
                                controller.reservationStatusFilter.value = s,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No Matching Reservations',
                    message: 'Try clearing your search or status filter.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final r = list[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${r.bookingId} • ${r.userName} (${r.employeeCode})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  StatusBadge(
                                    label: r.mealType.label,
                                    backgroundColor: AppColors.primaryLight,
                                    textColor: AppColors.primaryDark,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                r.items
                                    .map((i) => '${i.foodName} x${i.quantity}')
                                    .join(', '),
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${r.dateKey} • ${Formatters.currency(r.totalAmount)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  DropdownButton<ReservationStatus>(
                                    value: r.status,
                                    underline: const SizedBox.shrink(),
                                    items: ReservationStatus.values
                                        .map(
                                          (s) => DropdownMenuItem(
                                            value: s,
                                            child: Text(s.label),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: r.status ==
                                                ReservationStatus.cancelled ||
                                            r.status ==
                                                ReservationStatus.completed
                                        ? null
                                        : (newStatus) async {
                                            if (newStatus == null ||
                                                newStatus == r.status) {
                                              return;
                                            }
                                            final res = await controller
                                                .updateOrderStatus(
                                                    r.id, newStatus);
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(res.message)),
                                              );
                                            }
                                          },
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
