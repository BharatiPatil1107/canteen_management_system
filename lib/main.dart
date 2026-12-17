import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app.dart';
import 'data/repositories/canteen_repository.dart';
import 'data/services/canteen_store.dart';
import 'data/services/storage_service.dart';
import 'features/admin/controllers/admin_controller.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/employee/controllers/employee_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  final repository = LocalCanteenRepository(GetStorageAdapter());
  final store = await CanteenStore(repository).init();

  Get.put<CanteenStore>(store, permanent: true);
  Get.put<AuthController>(AuthController(store), permanent: true);
  Get.put<EmployeeController>(EmployeeController(store), permanent: true);
  Get.put<AdminController>(AdminController(store), permanent: true);

  runApp(const CanteenApp());
}
