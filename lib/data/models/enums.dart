enum UserRole {
  employee('Employee'),
  admin('Admin / Canteen Staff');

  final String label;
  const UserRole(this.label);

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserRole.employee,
    );
  }
}

enum MealType {
  breakfast('Breakfast', '07:30 AM - 10:00 AM'),
  lunch('Lunch', '12:00 PM - 02:30 PM'),
  dinner('Dinner', '06:30 PM - 09:00 PM');

  final String label;
  final String servingWindow;
  const MealType(this.label, this.servingWindow);

  static MealType fromString(String value) {
    return MealType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MealType.lunch,
    );
  }
}

enum ReservationStatus {
  reserved('Reserved'),
  preparing('Preparing'),
  ready('Ready for Pickup'),
  completed('Completed'),
  cancelled('Cancelled');

  final String label;
  const ReservationStatus(this.label);

  bool get isActive =>
      this == ReservationStatus.reserved ||
      this == ReservationStatus.preparing ||
      this == ReservationStatus.ready;

  bool get canCancelByEmployee => this == ReservationStatus.reserved;

  static ReservationStatus fromString(String value) {
    return ReservationStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ReservationStatus.reserved,
    );
  }
}

enum DietaryType {
  veg('Veg'),
  vegan('Vegan'),
  nonVeg('Non-Veg');

  final String label;
  const DietaryType(this.label);

  static DietaryType fromString(String value) {
    return DietaryType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DietaryType.veg,
    );
  }
}

enum NotificationType {
  reservation('Reservation'),
  cancellation('Cancellation'),
  orderStatus('Order Update'),
  menuPublished('Menu Published'),
  lowStock('Low Stock');

  final String label;
  const NotificationType(this.label);

  static NotificationType fromString(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => NotificationType.reservation,
    );
  }
}
