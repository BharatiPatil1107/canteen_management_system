import 'enums.dart';

class DailyMenuModel {
  final String id;
  final String dateKey; // yyyy-MM-dd
  final MealType mealType;
  final List<String> foodItemIds;
  final bool isPublished;
  final bool isLocked;
  final String notes;

  const DailyMenuModel({
    required this.id,
    required this.dateKey,
    required this.mealType,
    required this.foodItemIds,
    this.isPublished = false,
    this.isLocked = false,
    this.notes = '',
  });

  DailyMenuModel copyWith({
    String? id,
    String? dateKey,
    MealType? mealType,
    List<String>? foodItemIds,
    bool? isPublished,
    bool? isLocked,
    String? notes,
  }) {
    return DailyMenuModel(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      mealType: mealType ?? this.mealType,
      foodItemIds: foodItemIds ?? this.foodItemIds,
      isPublished: isPublished ?? this.isPublished,
      isLocked: isLocked ?? this.isLocked,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateKey': dateKey,
        'mealType': mealType.name,
        'foodItemIds': foodItemIds,
        'isPublished': isPublished,
        'isLocked': isLocked,
        'notes': notes,
      };

  factory DailyMenuModel.fromJson(Map<String, dynamic> json) => DailyMenuModel(
        id: json['id'] as String,
        dateKey: json['dateKey'] as String,
        mealType: MealType.fromString(json['mealType'] as String),
        foodItemIds: (json['foodItemIds'] as List<dynamic>).cast<String>(),
        isPublished: json['isPublished'] as bool? ?? false,
        isLocked: json['isLocked'] as bool? ?? false,
        notes: json['notes'] as String? ?? '',
      );
}
