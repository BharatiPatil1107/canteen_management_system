import 'enums.dart';

class ReservationItem {
  final String foodItemId;
  final String foodName;
  final double unitPrice;
  final int quantity;
  final String emoji;

  const ReservationItem({
    required this.foodItemId,
    required this.foodName,
    required this.unitPrice,
    required this.quantity,
    this.emoji = '🍽️',
  });

  double get subtotal => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
        'foodItemId': foodItemId,
        'foodName': foodName,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'emoji': emoji,
      };

  factory ReservationItem.fromJson(Map<String, dynamic> json) =>
      ReservationItem(
        foodItemId: json['foodItemId'] as String,
        foodName: json['foodName'] as String,
        unitPrice: (json['unitPrice'] as num).toDouble(),
        quantity: (json['quantity'] as num).toInt(),
        emoji: json['emoji'] as String? ?? '🍽️',
      );
}

class ReservationModel {
  final String id;
  final String bookingId;
  final String userId;
  final String userName;
  final String employeeCode;
  final String department;
  final String dateKey;
  final MealType mealType;
  final List<ReservationItem> items;
  final ReservationStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String specialNotes;

  const ReservationModel({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.userName,
    required this.employeeCode,
    required this.department,
    required this.dateKey,
    required this.mealType,
    required this.items,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.specialNotes = '',
  });

  double get totalAmount =>
      items.fold(0.0, (sum, item) => sum + item.subtotal);

  int get totalQuantity =>
      items.fold(0, (sum, item) => sum + item.quantity);

  ReservationModel copyWith({
    String? id,
    String? bookingId,
    String? userId,
    String? userName,
    String? employeeCode,
    String? department,
    String? dateKey,
    MealType? mealType,
    List<ReservationItem>? items,
    ReservationStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? specialNotes,
  }) {
    return ReservationModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      employeeCode: employeeCode ?? this.employeeCode,
      department: department ?? this.department,
      dateKey: dateKey ?? this.dateKey,
      mealType: mealType ?? this.mealType,
      items: items ?? this.items,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      specialNotes: specialNotes ?? this.specialNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookingId': bookingId,
        'userId': userId,
        'userName': userName,
        'employeeCode': employeeCode,
        'department': department,
        'dateKey': dateKey,
        'mealType': mealType.name,
        'items': items.map((e) => e.toJson()).toList(),
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'specialNotes': specialNotes,
      };

  factory ReservationModel.fromJson(Map<String, dynamic> json) =>
      ReservationModel(
        id: json['id'] as String,
        bookingId: json['bookingId'] as String,
        userId: json['userId'] as String,
        userName: json['userName'] as String,
        employeeCode: json['employeeCode'] as String,
        department: json['department'] as String,
        dateKey: json['dateKey'] as String,
        mealType: MealType.fromString(json['mealType'] as String),
        items: (json['items'] as List<dynamic>)
            .map((e) => ReservationItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        status: ReservationStatus.fromString(json['status'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
        specialNotes: json['specialNotes'] as String? ?? '',
      );
}
