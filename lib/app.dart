import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/models/enums.dart';
import 'data/services/canteen_store.dart';
import 'features/admin/views/admin_shell_view.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/auth/views/login_view.dart';
import 'features/employee/views/employee_shell_view.dart';

class CanteenApp extends StatelessWidget {
  const CanteenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Obx(() {
        final user = auth.currentUserRx.value;
        if (user == null) {
          return const LoginView();
        }
        if (user.role == UserRole.admin) {
          return const AdminShellView();
        }
        return const EmployeeShellView();
      }),
    );
  }
}

void registerControllers(CanteenStore store) {
  Get.put<CanteenStore>(store, permanent: true);
  Get.put<AuthController>(AuthController(store), permanent: true);
}
