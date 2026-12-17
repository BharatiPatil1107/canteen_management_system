import 'package:get/get.dart';
import '../../core/utils/formatters.dart';
import '../models/canteen_settings_model.dart';
import '../models/daily_menu_model.dart';
import '../models/enums.dart';
import '../models/food_item_model.dart';
import '../models/notification_model.dart';
import '../models/reservation_model.dart';
import '../models/user_model.dart';
import '../repositories/canteen_repository.dart';

class ActionResult<T> {
  final bool success;
  final String message;
  final T? data;

  const ActionResult({required this.success, required this.message, this.data});

  factory ActionResult.ok(String message, [T? data]) =>
      ActionResult(success: true, message: message, data: data);

  factory ActionResult.fail(String message) =>
      ActionResult(success: false, message: message);
}

class CanteenStore extends GetxService {
  final CanteenRepository repository;

  CanteenStore(this.repository);

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxList<UserModel> users = <UserModel>[].obs;
  final RxList<FoodItemModel> foodItems = <FoodItemModel>[].obs;
  final RxList<DailyMenuModel> dailyMenus = <DailyMenuModel>[].obs;
  final RxList<ReservationModel> reservations = <ReservationModel>[].obs;
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final Rx<CanteenSettingsModel> settings = CanteenSettingsModel.defaults().obs;

  Future<CanteenStore> init() async {
    await repository.ensureInitialized();
    loadAll();
    return this;
  }

  void loadAll() {
    users.assignAll(repository.getUsers());
    foodItems.assignAll(repository.getFoodItems());
    dailyMenus.assignAll(repository.getDailyMenus());
    reservations.assignAll(repository.getReservations());
    notifications.assignAll(repository.getNotifications());
    settings.value = repository.getSettings();

    final savedUserId = repository.getCurrentUserId();
    if (savedUserId != null) {
      currentUser.value = users.firstWhereOrNull((u) => u.id == savedUserId);
    }
  }

  String get todayKey => Formatters.dateKey(DateTime.now());

  // --- Auth ---
  Future<ActionResult<UserModel>> loginAsUser(String userId) async {
    final user = users.firstWhereOrNull((u) => u.id == userId);
    if (user == null) return ActionResult.fail('User not found.');
    if (!user.isActive) {
      return ActionResult.fail(
        'This account is inactive. Contact Canteen Admin.',
      );
    }
    currentUser.value = user;
    await repository.setCurrentUserId(user.id);
    return ActionResult.ok('Signed in as ${user.name}', user);
  }

  Future<void> logout() async {
    currentUser.value = null;
    await repository.setCurrentUserId(null);
  }

  // --- Menu & Cutoff Logic ---
  DailyMenuModel? getMenu(String dateKey, MealType mealType) {
    return dailyMenus.firstWhereOrNull(
      (m) => m.dateKey == dateKey && m.mealType == mealType,
    );
  }

  DailyMenuModel? getPublishedMenu(String dateKey, MealType mealType) {
    final menu = getMenu(dateKey, mealType);
    if (menu == null || !menu.isPublished) return null;
    return menu;
  }

  bool isCutoffPassed(MealType mealType, {DateTime? now}) {
    final cfg = settings.value;
    if (!cfg.enforceCutoffValidation) return false;
    final current = now ?? DateTime.now();
    final cutoff =
        cfg.cutoffTimes[mealType] ??
        CanteenSettingsModel.defaults().cutoffTimes[mealType]!;
    final cutoffDt = DateTime(
      current.year,
      current.month,
      current.day,
      cutoff.hour,
      cutoff.minute,
    );
    return current.isAfter(cutoffDt);
  }

  ActionResult<void> validateMealSlotForReservation(
    String dateKey,
    MealType mealType, {
    DateTime? now,
  }) {
    final menu = getPublishedMenu(dateKey, mealType);
    if (menu == null) {
      return ActionResult.fail('${mealType.label} menu is not published yet.');
    }
    if (menu.isLocked) {
      return ActionResult.fail(
        '${mealType.label} reservations are locked by Canteen Staff.',
      );
    }
    if (isCutoffPassed(mealType, now: now)) {
      final cutoff = settings.value.cutoffTimes[mealType]!;
      return ActionResult.fail(
        'Cutoff time (${Formatters.timeOfDay(cutoff.hour, cutoff.minute)}) has passed for ${mealType.label}.',
      );
    }
    return ActionResult.ok('Slot open');
  }

  List<FoodItemModel> getPublishedFoodItemsForMeal(
    String dateKey,
    MealType mealType,
  ) {
    final menu = getPublishedMenu(dateKey, mealType);
    if (menu == null) return [];
    return menu.foodItemIds
        .map((id) => foodItems.firstWhereOrNull((f) => f.id == id))
        .whereType<FoodItemModel>()
        .where((f) => f.isAvailable)
        .toList();
  }

  // --- Reservation & Stock Deduction ---
  Future<ActionResult<ReservationModel>> placeReservation({
    required UserModel user,
    required String dateKey,
    required MealType mealType,
    required Map<String, int> itemQuantities,
    String specialNotes = '',
    DateTime? now,
  }) async {
    if (!user.isActive) {
      return ActionResult.fail('Your employee account is inactive.');
    }

    final slotCheck = validateMealSlotForReservation(
      dateKey,
      mealType,
      now: now,
    );
    if (!slotCheck.success) {
      return ActionResult.fail(slotCheck.message);
    }

    if (itemQuantities.isEmpty) {
      return ActionResult.fail('Please select at least one food item.');
    }

    final totalQty = itemQuantities.values.fold(0, (a, b) => a + b);
    if (totalQty <= 0) {
      return ActionResult.fail('Total quantity must be greater than zero.');
    }
    if (totalQty > settings.value.maxItemsPerReservation) {
      return ActionResult.fail(
        'Maximum ${settings.value.maxItemsPerReservation} items allowed per reservation.',
      );
    }

    final menu = getPublishedMenu(dateKey, mealType)!;
    final reservationItems = <ReservationItem>[];
    final updatedFoodMap = {for (final f in foodItems) f.id: f};

    for (final entry in itemQuantities.entries) {
      final qty = entry.value;
      if (qty <= 0) continue;

      if (!menu.foodItemIds.contains(entry.key)) {
        return ActionResult.fail('Selected item is not on today\'s menu.');
      }

      final food = updatedFoodMap[entry.key];
      if (food == null || !food.isAvailable) {
        return ActionResult.fail('A selected item is no longer available.');
      }
      if (food.stockQuantity < qty) {
        return ActionResult.fail(
          'Insufficient stock for ${food.name}. Only ${food.stockQuantity} left.',
        );
      }

      reservationItems.add(
        ReservationItem(
          foodItemId: food.id,
          foodName: food.name,
          unitPrice: food.price,
          quantity: qty,
          emoji: food.emoji,
        ),
      );
      updatedFoodMap[food.id] = food.copyWith(
        stockQuantity: food.stockQuantity - qty,
      );
    }

    final timestamp = now ?? DateTime.now();
    final bookingId = _generateBookingId(timestamp);
    final reservation = ReservationModel(
      id: 'res_${timestamp.millisecondsSinceEpoch}',
      bookingId: bookingId,
      userId: user.id,
      userName: user.name,
      employeeCode: user.employeeCode,
      department: user.department,
      dateKey: dateKey,
      mealType: mealType,
      items: reservationItems,
      status: ReservationStatus.reserved,
      createdAt: timestamp,
      specialNotes: specialNotes.trim(),
    );

    // Commit stock deduction & reservation
    foodItems.assignAll(
      foodItems.map((f) => updatedFoodMap[f.id] ?? f).toList(),
    );
    reservations.insert(0, reservation);
    await repository.saveFoodItems(foodItems);
    await repository.saveReservations(reservations);

    if (settings.value.enableAutoNotifications) {
      await _addNotification(
        userId: user.id,
        title: 'Reservation Confirmed ($bookingId)',
        message:
            'Your ${mealType.label} order (${reservation.totalQuantity} items) is confirmed.',
        type: NotificationType.reservation,
      );

      // Emit low stock alerts for any item that fell to/below threshold
      for (final item in reservationItems) {
        final updated = updatedFoodMap[item.foodItemId];
        if (updated != null && updated.isLowStock) {
          await _addNotification(
            userId: 'admin',
            title: 'Low Stock Alert: ${updated.name}',
            message:
                '${updated.name} has only ${updated.stockQuantity} portions remaining.',
            type: NotificationType.lowStock,
          );
        }
      }
    }

    return ActionResult.ok('Reservation confirmed!', reservation);
  }

  String _generateBookingId(DateTime dt) {
    final datePart =
        '${dt.year}${dt.month.toString().padLeft(2, '0')}${dt.day.toString().padLeft(2, '0')}';
    final seq = (reservations.length + 1).toString().padLeft(3, '0');
    return 'BK-$datePart-$seq';
  }

  // --- Cancellation & Stock Restoration ---
  ActionResult<void> canEmployeeCancel(
    ReservationModel reservation, {
    DateTime? now,
  }) {
    if (!reservation.status.canCancelByEmployee) {
      return ActionResult.fail(
        'Cannot cancel an order with status "${reservation.status.label}".',
      );
    }
    final menu = getMenu(reservation.dateKey, reservation.mealType);
    if (menu != null && menu.isLocked) {
      return ActionResult.fail(
        '${reservation.mealType.label} slot is locked. Contact Canteen Staff.',
      );
    }
    if (isCutoffPassed(reservation.mealType, now: now)) {
      return ActionResult.fail(
        'Cancellation cutoff time has passed for ${reservation.mealType.label}.',
      );
    }
    return ActionResult.ok('Eligible for cancellation');
  }

  Future<ActionResult<ReservationModel>> cancelReservation(
    String reservationId, {
    required bool byAdmin,
    DateTime? now,
  }) async {
    final index = reservations.indexWhere((r) => r.id == reservationId);
    if (index == -1) return ActionResult.fail('Reservation not found.');

    final existing = reservations[index];
    if (existing.status == ReservationStatus.cancelled) {
      return ActionResult.fail('Reservation is already cancelled.');
    }
    if (existing.status == ReservationStatus.completed) {
      return ActionResult.fail('Completed orders cannot be cancelled.');
    }

    if (!byAdmin) {
      final check = canEmployeeCancel(existing, now: now);
      if (!check.success) return ActionResult.fail(check.message);
    }

    // Restore stock for all items in the reservation
    final updatedFoodMap = {for (final f in foodItems) f.id: f};
    for (final item in existing.items) {
      final food = updatedFoodMap[item.foodItemId];
      if (food != null) {
        updatedFoodMap[food.id] = food.copyWith(
          stockQuantity: food.stockQuantity + item.quantity,
        );
      }
    }

    final updated = existing.copyWith(
      status: ReservationStatus.cancelled,
      updatedAt: now ?? DateTime.now(),
    );

    foodItems.assignAll(
      foodItems.map((f) => updatedFoodMap[f.id] ?? f).toList(),
    );
    reservations[index] = updated;
    await repository.saveFoodItems(foodItems);
    await repository.saveReservations(reservations);

    if (settings.value.enableAutoNotifications) {
      await _addNotification(
        userId: existing.userId,
        title: 'Reservation Cancelled (${existing.bookingId})',
        message: byAdmin
            ? 'Your ${existing.mealType.label} reservation was cancelled by Canteen Staff. Stock restored.'
            : 'Your ${existing.mealType.label} reservation was cancelled and stock restored.',
        type: NotificationType.cancellation,
      );
    }

    return ActionResult.ok(
      'Reservation cancelled and ${existing.totalQuantity} portions restored to stock.',
      updated,
    );
  }

  // --- Admin Order Status ---
  Future<ActionResult<ReservationModel>> updateReservationStatus(
    String reservationId,
    ReservationStatus newStatus,
  ) async {
    if (newStatus == ReservationStatus.cancelled) {
      return cancelReservation(reservationId, byAdmin: true);
    }
    final index = reservations.indexWhere((r) => r.id == reservationId);
    if (index == -1) return ActionResult.fail('Reservation not found.');

    final existing = reservations[index];
    if (existing.status == ReservationStatus.cancelled) {
      return ActionResult.fail('Cancelled reservations cannot be updated.');
    }

    final updated = existing.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );
    reservations[index] = updated;
    await repository.saveReservations(reservations);

    if (settings.value.enableAutoNotifications) {
      await _addNotification(
        userId: existing.userId,
        title: 'Order ${newStatus.label} (${existing.bookingId})',
        message:
            'Your ${existing.mealType.label} order status is now "${newStatus.label}".',
        type: NotificationType.orderStatus,
      );
    }

    return ActionResult.ok('Order marked as ${newStatus.label}.', updated);
  }

  // --- Admin Menu Builder ---
  Future<void> saveDailyMenu(DailyMenuModel menu) async {
    final index = dailyMenus.indexWhere(
      (m) => m.dateKey == menu.dateKey && m.mealType == menu.mealType,
    );
    final wasPublished = index != -1 && dailyMenus[index].isPublished;

    if (index == -1) {
      dailyMenus.add(menu);
    } else {
      dailyMenus[index] = menu;
    }
    await repository.saveDailyMenus(dailyMenus);

    if (!wasPublished &&
        menu.isPublished &&
        settings.value.enableAutoNotifications) {
      await _addNotification(
        userId: 'all',
        title: '${menu.mealType.label} Menu Published',
        message:
            'Today\'s ${menu.mealType.label} menu is now live with ${menu.foodItemIds.length} items.',
        type: NotificationType.menuPublished,
      );
    }
  }

  Future<void> toggleMenuLock(String dateKey, MealType mealType) async {
    final menu = getMenu(dateKey, mealType);
    if (menu == null) return;
    await saveDailyMenu(menu.copyWith(isLocked: !menu.isLocked));
  }

  // --- Food Item CRUD & Inventory ---
  Future<void> upsertFoodItem(FoodItemModel item) async {
    final index = foodItems.indexWhere((f) => f.id == item.id);
    if (index == -1) {
      foodItems.add(item);
    } else {
      foodItems[index] = item;
    }
    await repository.saveFoodItems(foodItems);
  }

  Future<void> deleteFoodItem(String foodItemId) async {
    foodItems.removeWhere((f) => f.id == foodItemId);
    // Remove from any daily menus
    final updatedMenus = dailyMenus
        .map(
          (m) => m.copyWith(
            foodItemIds: m.foodItemIds.where((id) => id != foodItemId).toList(),
          ),
        )
        .toList();
    dailyMenus.assignAll(updatedMenus);
    await repository.saveFoodItems(foodItems);
    await repository.saveDailyMenus(dailyMenus);
  }

  Future<void> adjustStock(String foodItemId, int delta) async {
    final index = foodItems.indexWhere((f) => f.id == foodItemId);
    if (index == -1) return;
    final item = foodItems[index];
    final nextQty = (item.stockQuantity + delta).clamp(0, 9999);
    foodItems[index] = item.copyWith(stockQuantity: nextQty);
    await repository.saveFoodItems(foodItems);
  }

  // --- Employee Management ---
  Future<void> upsertUser(UserModel user) async {
    final index = users.indexWhere((u) => u.id == user.id);
    if (index == -1) {
      users.add(user);
    } else {
      users[index] = user;
    }
    if (currentUser.value?.id == user.id) {
      currentUser.value = user;
    }
    await repository.saveUsers(users);
  }

  Future<void> toggleUserActive(String userId) async {
    final index = users.indexWhere((u) => u.id == userId);
    if (index == -1) return;
    final user = users[index];
    final updated = user.copyWith(isActive: !user.isActive);
    users[index] = updated;
    await repository.saveUsers(users);
  }

  // --- Notifications ---
  List<NotificationModel> notificationsForUser(UserModel user) {
    if (user.role == UserRole.admin) {
      return notifications.toList();
    }
    return notifications
        .where((n) => n.userId == user.id || n.userId == 'all')
        .toList();
  }

  Future<void> markNotificationRead(String notificationId) async {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1) return;
    notifications[index] = notifications[index].copyWith(isRead: true);
    await repository.saveNotifications(notifications);
  }

  Future<void> markAllNotificationsRead(UserModel user) async {
    final updated = notifications.map((n) {
      if (user.role == UserRole.admin ||
          n.userId == user.id ||
          n.userId == 'all') {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();
    notifications.assignAll(updated);
    await repository.saveNotifications(notifications);
  }

  Future<void> _addNotification({
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
  }) async {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      title: title,
      message: message,
      type: type,
      createdAt: DateTime.now(),
    );
    notifications.insert(0, notif);
    await repository.saveNotifications(notifications);
  }

  // --- Settings & Reset ---
  Future<void> updateSettings(CanteenSettingsModel newSettings) async {
    settings.value = newSettings;
    await repository.saveSettings(newSettings);
  }

  Future<void> resetDemoData() async {
    final currentId = currentUser.value?.id;
    await repository.resetToDemoData();
    loadAll();
    if (currentId != null) {
      final matched = users.firstWhereOrNull((u) => u.id == currentId);
      currentUser.value = matched;
      await repository.setCurrentUserId(matched?.id);
    }
  }
}
