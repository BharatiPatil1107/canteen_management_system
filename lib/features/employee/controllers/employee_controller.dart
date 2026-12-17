import 'package:get/get.dart';
import '../../../data/models/daily_menu_model.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/food_item_model.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/models/reservation_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/canteen_store.dart';

class EmployeeController extends GetxController {
  final CanteenStore _store;

  EmployeeController(this._store);

  final RxInt navIndex = 0.obs;
  final Rx<MealType> selectedMealType = MealType.lunch.obs;
  final RxString searchQuery = ''.obs;
  final Rxn<DietaryType> selectedDietaryFilter = Rxn<DietaryType>();
  final RxString reservationStatusFilter = 'all'.obs;

  // Cart: foodItemId -> quantity for the currently selected mealType
  final RxMap<String, int> cart = <String, int>{}.obs;
  final RxString specialNotes = ''.obs;

  UserModel? get user => _store.currentUser.value;
  String get todayKey => _store.todayKey;

  DailyMenuModel? get currentPublishedMenu =>
      _store.getPublishedMenu(todayKey, selectedMealType.value);

  ActionResult<void> get currentSlotValidation =>
      _store.validateMealSlotForReservation(todayKey, selectedMealType.value);

  List<FoodItemModel> get filteredMenuItems {
    final items =
        _store.getPublishedFoodItemsForMeal(todayKey, selectedMealType.value);
    final q = searchQuery.value.trim().toLowerCase();
    final dietary = selectedDietaryFilter.value;

    return items.where((item) {
      if (dietary != null && item.dietaryType != dietary) return false;
      if (q.isNotEmpty &&
          !item.name.toLowerCase().contains(q) &&
          !item.category.toLowerCase().contains(q) &&
          !item.description.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  int get cartItemCount => cart.values.fold(0, (a, b) => a + b);

  double get cartTotalAmount {
    double total = 0;
    for (final entry in cart.entries) {
      final item =
          _store.foodItems.firstWhereOrNull((f) => f.id == entry.key);
      if (item != null) {
        total += item.price * entry.value;
      }
    }
    return total;
  }

  List<MapEntry<FoodItemModel, int>> get cartEntries {
    final list = <MapEntry<FoodItemModel, int>>[];
    for (final entry in cart.entries) {
      final item =
          _store.foodItems.firstWhereOrNull((f) => f.id == entry.key);
      if (item != null && entry.value > 0) {
        list.add(MapEntry(item, entry.value));
      }
    }
    return list;
  }

  void selectMealType(MealType mealType) {
    if (selectedMealType.value != mealType) {
      selectedMealType.value = mealType;
      cart.clear();
      specialNotes.value = '';
    }
  }

  ActionResult<void> incrementItem(FoodItemModel item) {
    final slotCheck = currentSlotValidation;
    if (!slotCheck.success) return slotCheck;

    final currentQty = cart[item.id] ?? 0;
    final maxAllowed = _store.settings.value.maxItemsPerReservation;
    if (cartItemCount >= maxAllowed) {
      return ActionResult.fail(
        'Maximum $maxAllowed items allowed per reservation.',
      );
    }
    if (currentQty + 1 > item.stockQuantity) {
      return ActionResult.fail(
        'Only ${item.stockQuantity} portions of ${item.name} left in stock.',
      );
    }
    cart[item.id] = currentQty + 1;
    return ActionResult.ok('Added ${item.name}');
  }

  void decrementItem(FoodItemModel item) {
    final currentQty = cart[item.id] ?? 0;
    if (currentQty <= 1) {
      cart.remove(item.id);
    } else {
      cart[item.id] = currentQty - 1;
    }
  }

  void clearCart() {
    cart.clear();
    specialNotes.value = '';
  }

  Future<ActionResult<ReservationModel>> confirmReservation() async {
    final currentUser = user;
    if (currentUser == null) {
      return ActionResult.fail('Please sign in first.');
    }
    final result = await _store.placeReservation(
      user: currentUser,
      dateKey: todayKey,
      mealType: selectedMealType.value,
      itemQuantities: Map<String, int>.from(cart),
      specialNotes: specialNotes.value,
    );
    if (result.success) {
      clearCart();
    }
    return result;
  }

  List<ReservationModel> get myReservations {
    final u = user;
    if (u == null) return [];
    final allMine =
        _store.reservations.where((r) => r.userId == u.id).toList();
    final filter = reservationStatusFilter.value;
    if (filter == 'active') {
      return allMine.where((r) => r.status.isActive).toList();
    }
    if (filter == 'history') {
      return allMine.where((r) => !r.status.isActive).toList();
    }
    return allMine;
  }

  ActionResult<void> canCancel(ReservationModel reservation) =>
      _store.canEmployeeCancel(reservation);

  Future<ActionResult<ReservationModel>> cancelReservation(
      String reservationId) {
    return _store.cancelReservation(reservationId, byAdmin: false);
  }

  List<NotificationModel> get myNotifications {
    final u = user;
    if (u == null) return [];
    return _store.notificationsForUser(u);
  }

  int get unreadNotificationCount =>
      myNotifications.where((n) => !n.isRead).length;

  Future<void> markNotificationRead(String id) =>
      _store.markNotificationRead(id);

  Future<void> markAllNotificationsRead() async {
    final u = user;
    if (u != null) {
      await _store.markAllNotificationsRead(u);
    }
  }

  Future<void> updateDietaryPreference(String preference) async {
    final u = user;
    if (u == null) return;
    await _store.upsertUser(u.copyWith(dietaryPreference: preference));
  }

  // Helper for home dashboard
  DailyMenuModel? publishedMenuFor(MealType type) =>
      _store.getPublishedMenu(todayKey, type);

  bool isCutoffPassedFor(MealType type) => _store.isCutoffPassed(type);

  String cutoffFormatted(MealType type) {
    final c = _store.settings.value.cutoffTimes[type]!;
    final hour = c.hour > 12 ? c.hour - 12 : (c.hour == 0 ? 12 : c.hour);
    final period = c.hour >= 12 ? 'PM' : 'AM';
    final min = c.minute.toString().padLeft(2, '0');
    return '$hour:$min $period';
  }
}
