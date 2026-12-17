import 'package:get/get.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../data/models/canteen_settings_model.dart';
import '../../../data/models/daily_menu_model.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/food_item_model.dart';
import '../../../data/models/reservation_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/canteen_store.dart';

class AdminController extends GetxController {
  final CanteenStore _store;

  AdminController(this._store);

  final RxInt navIndex = 0.obs;

  // Filters
  final Rx<MealType> menuBuilderMealType = MealType.lunch.obs;
  final RxString foodSearchQuery = ''.obs;
  final RxString reservationSearchQuery = ''.obs;
  final Rxn<MealType> reservationMealFilter = Rxn<MealType>();
  final Rxn<ReservationStatus> reservationStatusFilter =
      Rxn<ReservationStatus>();
  final RxString employeeSearchQuery = ''.obs;

  String get todayKey => _store.todayKey;

  // --- Analytics ---
  List<ReservationModel> get todayReservations =>
      _store.reservations.where((r) => r.dateKey == todayKey).toList();

  int get totalTodayOrders => todayReservations
      .where((r) => r.status != ReservationStatus.cancelled)
      .length;

  int get totalTodayMeals => todayReservations
      .where((r) => r.status != ReservationStatus.cancelled)
      .fold(0, (sum, r) => sum + r.totalQuantity);

  double get totalTodayRevenue => todayReservations
      .where((r) => r.status != ReservationStatus.cancelled)
      .fold(0.0, (sum, r) => sum + r.totalAmount);

  List<FoodItemModel> get lowStockItems =>
      _store.foodItems.where((f) => f.isLowStock).toList();

  int get activeEmployeesCount => _store.users
      .where((u) => u.role == UserRole.employee && u.isActive)
      .length;

  Map<MealType, int> get mealBreakdownToday {
    final map = {for (final m in MealType.values) m: 0};
    for (final r in todayReservations) {
      if (r.status != ReservationStatus.cancelled) {
        map[r.mealType] = (map[r.mealType] ?? 0) + r.totalQuantity;
      }
    }
    return map;
  }

  // --- Daily Menu Builder ---
  DailyMenuModel getMenuForBuilder(MealType mealType) {
    return _store.getMenu(todayKey, mealType) ??
        DailyMenuModel(
          id: 'menu_${todayKey}_${mealType.name}',
          dateKey: todayKey,
          mealType: mealType,
          foodItemIds: const [],
          isPublished: false,
          isLocked: false,
        );
  }

  Future<void> toggleFoodInMenu(MealType mealType, String foodItemId) async {
    final menu = getMenuForBuilder(mealType);
    final ids = List<String>.from(menu.foodItemIds);
    if (ids.contains(foodItemId)) {
      ids.remove(foodItemId);
    } else {
      ids.add(foodItemId);
    }
    await _store.saveDailyMenu(menu.copyWith(foodItemIds: ids));
  }

  Future<void> toggleMenuPublished(MealType mealType) async {
    final menu = getMenuForBuilder(mealType);
    await _store.saveDailyMenu(menu.copyWith(isPublished: !menu.isPublished));
  }

  Future<void> toggleMenuLocked(MealType mealType) async {
    final menu = getMenuForBuilder(mealType);
    await _store.saveDailyMenu(menu.copyWith(isLocked: !menu.isLocked));
  }

  Future<void> updateMenuNotes(MealType mealType, String notes) async {
    final menu = getMenuForBuilder(mealType);
    await _store.saveDailyMenu(menu.copyWith(notes: notes));
  }

  // --- Food Item CRUD ---
  List<FoodItemModel> get filteredFoodItems {
    final q = foodSearchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return _store.foodItems.toList();
    return _store.foodItems
        .where((f) =>
            f.name.toLowerCase().contains(q) ||
            f.category.toLowerCase().contains(q))
        .toList();
  }

  Future<void> saveFoodItem(FoodItemModel item) => _store.upsertFoodItem(item);

  Future<void> deleteFoodItem(String id) => _store.deleteFoodItem(id);

  Future<void> adjustStock(String id, int delta) =>
      _store.adjustStock(id, delta);

  // --- Reservations ---
  List<ReservationModel> get filteredReservations {
    final q = reservationSearchQuery.value.trim().toLowerCase();
    final meal = reservationMealFilter.value;
    final status = reservationStatusFilter.value;

    return _store.reservations.where((r) {
      if (meal != null && r.mealType != meal) return false;
      if (status != null && r.status != status) return false;
      if (q.isNotEmpty &&
          !r.bookingId.toLowerCase().contains(q) &&
          !r.userName.toLowerCase().contains(q) &&
          !r.employeeCode.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<ActionResult<ReservationModel>> updateOrderStatus(
    String reservationId,
    ReservationStatus newStatus,
  ) =>
      _store.updateReservationStatus(reservationId, newStatus);

  // --- Employees ---
  List<UserModel> get filteredEmployees {
    final q = employeeSearchQuery.value.trim().toLowerCase();
    final employees =
        _store.users.where((u) => u.role == UserRole.employee).toList();
    if (q.isEmpty) return employees;
    return employees
        .where((u) =>
            u.name.toLowerCase().contains(q) ||
            u.employeeCode.toLowerCase().contains(q) ||
            u.department.toLowerCase().contains(q))
        .toList();
  }

  int reservationCountForUser(String userId) =>
      _store.reservations.where((r) => r.userId == userId).length;

  Future<void> saveEmployee(UserModel user) => _store.upsertUser(user);

  Future<void> toggleEmployeeActive(String userId) =>
      _store.toggleUserActive(userId);

  // --- Reports & CSV ---
  String generateReservationsCsv() {
    final rows = <List<String>>[
      [
        'Booking ID',
        'Date',
        'Meal Type',
        'Employee Code',
        'Employee Name',
        'Department',
        'Items',
        'Total Qty',
        'Total Amount',
        'Status',
      ],
      ..._store.reservations.map((r) => [
            r.bookingId,
            r.dateKey,
            r.mealType.label,
            r.employeeCode,
            r.userName,
            r.department,
            r.items.map((i) => '${i.foodName} x${i.quantity}').join('; '),
            '${r.totalQuantity}',
            r.totalAmount.toStringAsFixed(2),
            r.status.label,
          ]),
    ];
    return CsvExporter.buildCsv(rows);
  }

  // --- Settings ---
  CanteenSettingsModel get settings => _store.settings.value;

  Future<void> updateSettings(CanteenSettingsModel newSettings) =>
      _store.updateSettings(newSettings);

  Future<void> resetDemoData() => _store.resetDemoData();
}
