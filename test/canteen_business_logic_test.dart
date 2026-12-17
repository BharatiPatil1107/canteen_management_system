import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:canteen_management_system/data/models/canteen_settings_model.dart';
import 'package:canteen_management_system/data/models/enums.dart';
import 'package:canteen_management_system/data/models/food_item_model.dart';
import 'package:canteen_management_system/data/repositories/canteen_repository.dart';
import 'package:canteen_management_system/data/services/canteen_store.dart';
import 'package:canteen_management_system/data/services/storage_service.dart';
import 'package:canteen_management_system/features/admin/controllers/admin_controller.dart';
import 'package:canteen_management_system/features/auth/controllers/auth_controller.dart';
import 'package:canteen_management_system/features/employee/controllers/employee_controller.dart';

void main() {
  late InMemoryStorage storage;
  late LocalCanteenRepository repository;
  late CanteenStore store;
  late AdminController admin;

  setUp(() async {
    Get.reset();
    storage = InMemoryStorage();
    repository = LocalCanteenRepository(storage);
    store = await CanteenStore(repository).init();
    Get.put<CanteenStore>(store);
    Get.put<AuthController>(AuthController(store));
    Get.put<EmployeeController>(EmployeeController(store));
    admin = Get.put<AdminController>(AdminController(store));
  });

  tearDown(Get.reset);

  test('Menu publishing controls visibility in Employee view', () async {
    final today = store.todayKey;
    expect(store.getPublishedMenu(today, MealType.lunch), isNotNull);

    // Unpublish lunch menu via Admin
    await admin.toggleMenuPublished(MealType.lunch);
    expect(store.getPublishedMenu(today, MealType.lunch), isNull);
    expect(store.getPublishedFoodItemsForMeal(today, MealType.lunch), isEmpty);

    // Re-publish lunch menu
    await admin.toggleMenuPublished(MealType.lunch);
    expect(store.getPublishedMenu(today, MealType.lunch), isNotNull);
    expect(
      store.getPublishedFoodItemsForMeal(today, MealType.lunch),
      isNotEmpty,
    );
  });

  test('Reservation deducts stock, generates Booking ID, and cancellation restores stock',
      () async {
    final employee =
        store.users.firstWhere((u) => u.id == 'u_emp_1');
    final lunchItem =
        store.foodItems.firstWhere((f) => f.id == 'f_ln_1');
    final initialStock = lunchItem.stockQuantity;

    // Use a morning timestamp before lunch cutoff
    final beforeCutoff = DateTime(2026, 11, 25, 10, 0);

    final res = await store.placeReservation(
      user: employee,
      dateKey: store.todayKey,
      mealType: MealType.lunch,
      itemQuantities: {lunchItem.id: 2},
      now: beforeCutoff,
    );

    expect(res.success, isTrue);
    expect(res.data, isNotNull);
    expect(res.data!.bookingId, startsWith('BK-'));

    final afterReserveStock =
        store.foodItems.firstWhere((f) => f.id == lunchItem.id).stockQuantity;
    expect(afterReserveStock, equals(initialStock - 2));

    // Employee cancels before cutoff -> stock restored
    final cancelRes = await store.cancelReservation(
      res.data!.id,
      byAdmin: false,
      now: beforeCutoff,
    );
    expect(cancelRes.success, isTrue);
    expect(cancelRes.data!.status, equals(ReservationStatus.cancelled));

    final restoredStock =
        store.foodItems.firstWhere((f) => f.id == lunchItem.id).stockQuantity;
    expect(restoredStock, equals(initialStock));
  });

  test('Stock availability validation rejects over-ordering', () async {
    final employee = store.users.firstWhere((u) => u.id == 'u_emp_1');
    // f_ln_3 has stockQuantity = 7 in demo data
    final lowItem = store.foodItems.firstWhere((f) => f.id == 'f_ln_3');
    // Increase maxItemsPerReservation so stock check is hit first
    await store.updateSettings(
      store.settings.value.copyWith(maxItemsPerReservation: 20),
    );

    final res = await store.placeReservation(
      user: employee,
      dateKey: store.todayKey,
      mealType: MealType.lunch,
      itemQuantities: {lowItem.id: lowItem.stockQuantity + 1},
      now: DateTime(2026, 11, 25, 10, 0),
    );

    expect(res.success, isFalse);
    expect(res.message, contains('Insufficient stock'));
  });

  test('Reservation locking and cutoff time validation block bookings',
      () async {
    final employee = store.users.firstWhere((u) => u.id == 'u_emp_1');
    final lunchItem = store.foodItems.firstWhere((f) => f.id == 'f_ln_1');

    // Lock lunch menu
    await admin.toggleMenuLocked(MealType.lunch);
    final lockedRes = await store.placeReservation(
      user: employee,
      dateKey: store.todayKey,
      mealType: MealType.lunch,
      itemQuantities: {lunchItem.id: 1},
      now: DateTime(2026, 11, 25, 10, 0),
    );
    expect(lockedRes.success, isFalse);
    expect(lockedRes.message, contains('locked'));

    // Unlock and test cutoff
    await admin.toggleMenuLocked(MealType.lunch);
    await store.updateSettings(
      store.settings.value.copyWith(
        enforceCutoffValidation: true,
        cutoffTimes: {
          ...store.settings.value.cutoffTimes,
          MealType.lunch: const MealCutoffTime(hour: 11, minute: 0),
        },
      ),
    );

    final afterCutoffRes = await store.placeReservation(
      user: employee,
      dateKey: store.todayKey,
      mealType: MealType.lunch,
      itemQuantities: {lunchItem.id: 1},
      now: DateTime(2026, 11, 25, 11, 30),
    );
    expect(afterCutoffRes.success, isFalse);
    expect(afterCutoffRes.message, contains('Cutoff time'));
  });

  test('Admin order status updates and CSV export work accurately', () async {
    final res = await admin.updateOrderStatus(
      'res_1',
      ReservationStatus.preparing,
    );
    expect(res.success, isTrue);
    expect(res.data!.status, equals(ReservationStatus.preparing));

    final csv = admin.generateReservationsCsv();
    expect(csv, contains('Booking ID,Date,Meal Type'));
    expect(csv, contains('BK-20261125-001'));
  });

  test('Food item CRUD and persistence across store re-init', () async {
    const newItem = FoodItemModel(
      id: 'f_custom_1',
      name: 'Quinoa Salad Bowl',
      description: 'Fresh quinoa with roasted veggies.',
      category: 'Salads',
      price: 5.25,
      stockQuantity: 12,
      calories: 320,
      dietaryType: DietaryType.vegan,
      mealTypes: [MealType.lunch],
    );
    await admin.saveFoodItem(newItem);

    // Re-initialize store from same storage
    final reloadedStore = await CanteenStore(repository).init();
    expect(
      reloadedStore.foodItems.any((f) => f.id == 'f_custom_1'),
      isTrue,
    );
  });
}
