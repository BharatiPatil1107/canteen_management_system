import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/employee_controller.dart';

class EmployeeProfileView extends StatelessWidget {
  const EmployeeProfileView({super.key});

  static const _dietaryOptions = [
    'No Restrictions',
    'Veg',
    'Vegan',
    'Gluten-Free',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EmployeeController>();
    final auth = Get.find<AuthController>();

    return Obx(() {
      final user = controller.user;
      if (user == null) return const SizedBox.shrink();

      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primaryLight,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0] : 'E',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.designation} • ${user.department}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        StatusBadge(
                          label: user.employeeCode,
                          backgroundColor: AppColors.primaryLight,
                          textColor: AppColors.primaryDark,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Corporate Email'),
                  subtitle: Text(user.email),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Phone'),
                  subtitle: Text(user.phone.isEmpty ? 'Not set' : user.phone),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.restaurant_outlined),
                  title: const Text('Dietary Preference'),
                  subtitle: Text(user.dietaryPreference),
                  trailing: DropdownButton<String>(
                    value: _dietaryOptions.contains(user.dietaryPreference)
                        ? user.dietaryPreference
                        : _dietaryOptions.first,
                    underline: const SizedBox.shrink(),
                    items: _dietaryOptions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        controller.updateDietaryPreference(val);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: auth.signOut,
              icon: const Icon(Icons.logout, color: AppColors.error),
              label: const Text(
                'Sign Out / Switch Demo Account',
                style: TextStyle(color: AppColors.error),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
              ),
            ),
          ),
        ],
      );
    });
  }
}
