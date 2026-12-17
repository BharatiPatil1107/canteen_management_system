import '../../core/constants/storage_keys.dart';
import '../demo/demo_data.dart';
import '../models/canteen_settings_model.dart';
import '../models/daily_menu_model.dart';
import '../models/food_item_model.dart';
import '../models/notification_model.dart';
import '../models/reservation_model.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

abstract class CanteenRepository {
  Future<void> ensureInitialized();
  Future<void> resetToDemoData();

  String? getCurrentUserId();
  Future<void> setCurrentUserId(String? userId);

  List<UserModel> getUsers();
  Future<void> saveUsers(List<UserModel> users);

  List<FoodItemModel> getFoodItems();
  Future<void> saveFoodItems(List<FoodItemModel> items);

  List<DailyMenuModel> getDailyMenus();
  Future<void> saveDailyMenus(List<DailyMenuModel> menus);

  List<ReservationModel> getReservations();
  Future<void> saveReservations(List<ReservationModel> reservations);

  List<NotificationModel> getNotifications();
  Future<void> saveNotifications(List<NotificationModel> notifications);

  CanteenSettingsModel getSettings();
  Future<void> saveSettings(CanteenSettingsModel settings);
}

class LocalCanteenRepository implements CanteenRepository {
  final AppStorage _storage;

  LocalCanteenRepository(this._storage);

  @override
  Future<void> ensureInitialized() async {
    final initialized = _storage.read<bool>(StorageKeys.initialized) ?? false;
    if (!initialized) {
      await resetToDemoData();
    }
  }

  @override
  Future<void> resetToDemoData() async {
    final now = DateTime.now();
    await saveUsers(DemoData.initialUsers());
    await saveFoodItems(DemoData.initialFoodItems());
    await saveDailyMenus(DemoData.initialDailyMenus(now));
    await saveReservations(DemoData.initialReservations(now));
    await saveNotifications(DemoData.initialNotifications(now));
    await saveSettings(DemoData.initialSettings());
    await _storage.write(StorageKeys.initialized, true);
  }

  @override
  String? getCurrentUserId() => _storage.read<String>(StorageKeys.currentUserId);

  @override
  Future<void> setCurrentUserId(String? userId) async {
    if (userId == null) {
      await _storage.remove(StorageKeys.currentUserId);
    } else {
      await _storage.write(StorageKeys.currentUserId, userId);
    }
  }

  @override
  List<UserModel> getUsers() {
    final raw = _storage.read<List<dynamic>>(StorageKeys.users) ?? [];
    return raw
        .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveUsers(List<UserModel> users) =>
      _storage.write(StorageKeys.users, users.map((e) => e.toJson()).toList());

  @override
  List<FoodItemModel> getFoodItems() {
    final raw = _storage.read<List<dynamic>>(StorageKeys.foodItems) ?? [];
    return raw
        .map(
            (e) => FoodItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveFoodItems(List<FoodItemModel> items) => _storage.write(
      StorageKeys.foodItems, items.map((e) => e.toJson()).toList());

  @override
  List<DailyMenuModel> getDailyMenus() {
    final raw = _storage.read<List<dynamic>>(StorageKeys.dailyMenus) ?? [];
    return raw
        .map((e) =>
            DailyMenuModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveDailyMenus(List<DailyMenuModel> menus) => _storage.write(
      StorageKeys.dailyMenus, menus.map((e) => e.toJson()).toList());

  @override
  List<ReservationModel> getReservations() {
    final raw = _storage.read<List<dynamic>>(StorageKeys.reservations) ?? [];
    return raw
        .map((e) =>
            ReservationModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveReservations(List<ReservationModel> reservations) =>
      _storage.write(StorageKeys.reservations,
          reservations.map((e) => e.toJson()).toList());

  @override
  List<NotificationModel> getNotifications() {
    final raw = _storage.read<List<dynamic>>(StorageKeys.notifications) ?? [];
    return raw
        .map((e) =>
            NotificationModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveNotifications(List<NotificationModel> notifications) =>
      _storage.write(StorageKeys.notifications,
          notifications.map((e) => e.toJson()).toList());

  @override
  CanteenSettingsModel getSettings() {
    final raw = _storage.read<Map<dynamic, dynamic>>(StorageKeys.settings);
    if (raw == null) return DemoData.initialSettings();
    return CanteenSettingsModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> saveSettings(CanteenSettingsModel settings) =>
      _storage.write(StorageKeys.settings, settings.toJson());
}
