import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/admin_controller.dart';
import 'admin_dashboard_view.dart';
import 'admin_employees_view.dart';
import 'admin_food_crud_view.dart';
import 'admin_inventory_view.dart';
import 'admin_menu_builder_view.dart';
import 'admin_reports_view.dart';
import 'admin_reservations_view.dart';
import 'admin_settings_view.dart';

class AdminShellView extends StatelessWidget {
  const AdminShellView({super.key});

  static const _titles = [
    'Admin Dashboard',
    'Daily Menu Builder',
    'Food Catalog (CRUD)',
    'Inventory & Stock',
    'Reservations & Orders',
    'Employee Directory',
    'Reports & CSV Export',
    'Canteen Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminController>();
    final auth = Get.find<AuthController>();

    return Obx(() {
      final index = controller.navIndex.value;
      final lowStockCount = controller.lowStockItems.length;
      final user = auth.currentUser;

      final pages = const [
        AdminDashboardView(),
        AdminMenuBuilderView(),
        AdminFoodCrudView(),
        AdminInventoryView(),
        AdminReservationsView(),
        AdminEmployeesView(),
        AdminReportsView(),
        AdminSettingsView(),
      ];

      return AdaptiveScaffold(
        title: _titles[index],
        subtitle: user != null ? '${user.name} • Canteen Admin' : null,
        selectedIndex: index,
        onDestinationSelected: (i) => controller.navIndex.value = i,
        destinations: [
          const NavDestinationItem(
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
          ),
          const NavDestinationItem(
            label: 'Daily Menus',
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.calendar_today,
          ),
          const NavDestinationItem(
            label: 'Food Items',
            icon: Icons.fastfood_outlined,
            selectedIcon: Icons.fastfood,
          ),
          NavDestinationItem(
            label: 'Inventory',
            icon: Icons.inventory_2_outlined,
            selectedIcon: Icons.inventory_2,
            badgeCount: lowStockCount,
          ),
          const NavDestinationItem(
            label: 'Reservations',
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long,
          ),
          const NavDestinationItem(
            label: 'Employees',
            icon: Icons.people_outline,
            selectedIcon: Icons.people,
          ),
          const NavDestinationItem(
            label: 'Reports',
            icon: Icons.bar_chart_outlined,
            selectedIcon: Icons.bar_chart,
          ),
          const NavDestinationItem(
            label: 'Settings',
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings,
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
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.admin_panel_settings,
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
                      'Admin Console',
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
