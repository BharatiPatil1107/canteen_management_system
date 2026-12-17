import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/employee_controller.dart';
import 'employee_home_view.dart';
import 'employee_menu_view.dart';
import 'employee_notifications_view.dart';
import 'employee_profile_view.dart';
import 'employee_reservations_view.dart';

class EmployeeShellView extends StatelessWidget {
  const EmployeeShellView({super.key});

  static const _titles = [
    'Employee Dashboard',
    'Daily Menus',
    'My Reservations',
    'Notifications',
    'My Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EmployeeController>();
    final auth = Get.find<AuthController>();

    return Obx(() {
      final index = controller.navIndex.value;
      final unread = controller.unreadNotificationCount;
      final user = controller.user;

      final pages = const [
        EmployeeHomeView(),
        EmployeeMenuView(),
        EmployeeReservationsView(),
        EmployeeNotificationsView(),
        EmployeeProfileView(),
      ];

      return AdaptiveScaffold(
        title: _titles[index],
        subtitle: user != null ? '${user.name} (${user.employeeCode})' : null,
        selectedIndex: index,
        onDestinationSelected: (i) => controller.navIndex.value = i,
        destinations: [
          const NavDestinationItem(
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
          ),
          const NavDestinationItem(
            label: 'Menus',
            icon: Icons.restaurant_menu_outlined,
            selectedIcon: Icons.restaurant_menu,
          ),
          const NavDestinationItem(
            label: 'Orders',
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long,
          ),
          NavDestinationItem(
            label: 'Alerts',
            icon: Icons.notifications_outlined,
            selectedIcon: Icons.notifications,
            badgeCount: unread,
          ),
          const NavDestinationItem(
            label: 'Profile',
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
          ),
        ],
        actions: [
          IconButton(
            tooltip: 'Sign Out / Switch Role',
            icon: const Icon(Icons.logout),
            onPressed: auth.signOut,
          ),
        ],
        sidebarHeader: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.restaurant_menu,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Employee Portal',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        sidebarFooter: Padding(
          padding: const EdgeInsets.all(12),
          child: ListTile(
            dense: true,
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text(
              'Sign Out',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: auth.signOut,
          ),
        ),
        body: pages[index],
      );
    });
  }
}
