import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../controllers/admin_controller.dart';
import '../widgets/employee_form_dialog.dart';

class AdminEmployeesView extends StatelessWidget {
  const AdminEmployeesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();

    return Obx(() {
      final list = controller.filteredEmployees;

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
                      hintText: 'Search employees by name, code, department...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (v) => controller.employeeSearchQuery.value = v,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => const EmployeeFormDialog(),
                  ),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add Employee'),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.people_outline,
                    title: 'No Employees Found',
                    message: 'Add an employee or clear your search.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final emp = list[index];
                      final ordersCount =
                          controller.reservationCountForUser(emp.id);
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: emp.isActive
                                ? AppColors.primaryLight
                                : AppColors.surfaceVariant,
                            child: Text(
                              emp.name.isNotEmpty ? emp.name[0] : 'E',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: emp.isActive
                                    ? AppColors.primaryDark
                                    : AppColors.textMuted,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${emp.name} (${emp.employeeCode})',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              StatusBadge(
                                label: emp.isActive ? 'Active' : 'Inactive',
                                backgroundColor: emp.isActive
                                    ? AppColors.successLight
                                    : AppColors.errorLight,
                                textColor: emp.isActive
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ],
                          ),
                          subtitle: Text(
                            '${emp.department} • ${emp.designation} • $ordersCount orders',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => showDialog(
                                  context: context,
                                  builder: (_) =>
                                      EmployeeFormDialog(existing: emp),
                                ),
                              ),
                              Switch(
                                value: emp.isActive,
                                onChanged: (_) =>
                                    controller.toggleEmployeeActive(emp.id),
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
