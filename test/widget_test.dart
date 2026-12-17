import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:canteen_management_system/app.dart';
import 'package:canteen_management_system/data/repositories/canteen_repository.dart';
import 'package:canteen_management_system/data/services/canteen_store.dart';
import 'package:canteen_management_system/data/services/storage_service.dart';
import 'package:canteen_management_system/features/admin/controllers/admin_controller.dart';
import 'package:canteen_management_system/features/auth/controllers/auth_controller.dart';
import 'package:canteen_management_system/features/employee/controllers/employee_controller.dart';

Future<void> _pumpApp(WidgetTester tester, {Size size = const Size(1280, 800)}) async {
  Get.reset();
  final storage = InMemoryStorage();
  final repository = LocalCanteenRepository(storage);
  final store = await CanteenStore(repository).init();

  // Disable time-of-day cutoff sensitivity for deterministic UI tests
  await store.updateSettings(
    store.settings.value.copyWith(enforceCutoffValidation: false),
  );

  Get.put<CanteenStore>(store, permanent: true);
  Get.put<AuthController>(AuthController(store), permanent: true);
  Get.put<EmployeeController>(EmployeeController(store), permanent: true);
  Get.put<AdminController>(AdminController(store), permanent: true);

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const CanteenApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Employee end-to-end reservation workflow on Desktop',
      (tester) async {
    await _pumpApp(tester, size: const Size(1280, 800));

    // Login screen shows demo accounts
    expect(find.text('Quick Demo Access'), findsOneWidget);
    await tester.tap(find.text('Aarav Sharma'));
    await tester.pumpAndSettle();

    // Employee Dashboard
    expect(find.text('Welcome back, Aarav!'), findsOneWidget);

    // Navigate to Daily Menus
    await tester.tap(find.text('Reserve Today\'s Meal'));
    await tester.pumpAndSettle();

    expect(find.text('Grilled Herb Chicken Bowl'), findsOneWidget);

    // Add first available item to tray
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();

    expect(find.text('Review & Reserve'), findsOneWidget);
    await tester.tap(find.text('Review & Reserve'));
    await tester.pumpAndSettle();

    // Confirm reservation in bottom sheet
    await tester.tap(find.text('Confirm Reservation'));
    await tester.pumpAndSettle();

    expect(find.text('Reservation Confirmed!'), findsOneWidget);
    expect(find.text('BOOKING ID'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  });

  testWidgets('Admin portal renders responsively on Mobile & Tablet',
      (tester) async {
    await _pumpApp(tester, size: const Size(400, 800));

    await tester.tap(find.text('Elena Vance'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Today\'s Orders'), findsOneWidget);
  });
}
