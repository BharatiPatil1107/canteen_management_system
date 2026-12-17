import 'enums.dart';

class FoodItemModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final int stockQuantity;
  final int lowStockThreshold;
  final int calories;
  final DietaryType dietaryType;
  final List<MealType> mealTypes;
  final bool isAvailable;
  final String emoji;

  const FoodItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.stockQuantity,
    this.lowStockThreshold = 10,
    required this.calories,
    required this.dietaryType,
    required this.mealTypes,
    this.isAvailable = true,
    this.emoji = '🍽️',
  });

  bool get isLowStock => stockQuantity <= lowStockThreshold;
  bool get isOutOfStock => stockQuantity <= 0;

  FoodItemModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? price,
    int? stockQuantity,
    int? lowStockThreshold,
    int? calories,
    DietaryType? dietaryType,
    List<MealType>? mealTypes,
    bool? isAvailable,
    String? emoji,
  }) {
    return FoodItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      calories: calories ?? this.calories,
      dietaryType: dietaryType ?? this.dietaryType,
      mealTypes: mealTypes ?? this.mealTypes,
      isAvailable: isAvailable ?? this.isAvailable,
      emoji: emoji ?? this.emoji,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'price': price,
        'stockQuantity': stockQuantity,
        'lowStockThreshold': lowStockThreshold,
        'calories': calories,
        'dietaryType': dietaryType.name,
        'mealTypes': mealTypes.map((m) => m.name).toList(),
        'isAvailable': isAvailable,
        'emoji': emoji,
      };

  factory FoodItemModel.fromJson(Map<String, dynamic> json) => FoodItemModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        category: json['category'] as String,
        price: (json['price'] as num).toDouble(),
        stockQuantity: (json['stockQuantity'] as num).toInt(),
        lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt() ?? 10,
        calories: (json['calories'] as num).toInt(),
        dietaryType: DietaryType.fromString(json['dietaryType'] as String),
        mealTypes: (json['mealTypes'] as List<dynamic>)
            .map((e) => MealType.fromString(e as String))
            .toList(),
        isAvailable: json['isAvailable'] as bool? ?? true,
        emoji: json['emoji'] as String? ?? '🍽️',
      );
}
