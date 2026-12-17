import 'enums.dart';

class MealCutoffTime {
  final int hour;
  final int minute;

  const MealCutoffTime({required this.hour, required this.minute});

  Map<String, dynamic> toJson() => {'hour': hour, 'minute': minute};

  factory MealCutoffTime.fromJson(Map<String, dynamic> json) => MealCutoffTime(
        hour: (json['hour'] as num).toInt(),
        minute: (json['minute'] as num).toInt(),
      );
}

class CanteenSettingsModel {
  final bool enforceCutoffValidation;
  final Map<MealType, MealCutoffTime> cutoffTimes;
  final int maxItemsPerReservation;
  final bool enableAutoNotifications;

  const CanteenSettingsModel({
    this.enforceCutoffValidation = true,
    required this.cutoffTimes,
    this.maxItemsPerReservation = 5,
    this.enableAutoNotifications = true,
  });

  factory CanteenSettingsModel.defaults() => const CanteenSettingsModel(
        enforceCutoffValidation: true,
        cutoffTimes: {
          MealType.breakfast: MealCutoffTime(hour: 9, minute: 30),
          MealType.lunch: MealCutoffTime(hour: 23, minute: 30),
          MealType.dinner: MealCutoffTime(hour: 23, minute: 59),
        },
        maxItemsPerReservation: 5,
        enableAutoNotifications: true,
      );

  CanteenSettingsModel copyWith({
    bool? enforceCutoffValidation,
    Map<MealType, MealCutoffTime>? cutoffTimes,
    int? maxItemsPerReservation,
    bool? enableAutoNotifications,
  }) {
    return CanteenSettingsModel(
      enforceCutoffValidation:
          enforceCutoffValidation ?? this.enforceCutoffValidation,
      cutoffTimes: cutoffTimes ?? this.cutoffTimes,
      maxItemsPerReservation:
          maxItemsPerReservation ?? this.maxItemsPerReservation,
      enableAutoNotifications:
          enableAutoNotifications ?? this.enableAutoNotifications,
    );
  }

  Map<String, dynamic> toJson() => {
        'enforceCutoffValidation': enforceCutoffValidation,
        'cutoffTimes': cutoffTimes.map((k, v) => MapEntry(k.name, v.toJson())),
        'maxItemsPerReservation': maxItemsPerReservation,
        'enableAutoNotifications': enableAutoNotifications,
      };

  factory CanteenSettingsModel.fromJson(Map<String, dynamic> json) {
    final rawCutoffs = json['cutoffTimes'] as Map<String, dynamic>? ?? {};
    final cutoffs = <MealType, MealCutoffTime>{};
    for (final meal in MealType.values) {
      if (rawCutoffs.containsKey(meal.name)) {
        cutoffs[meal] = MealCutoffTime.fromJson(
          rawCutoffs[meal.name] as Map<String, dynamic>,
        );
      } else {
        cutoffs[meal] = CanteenSettingsModel.defaults().cutoffTimes[meal]!;
      }
    }
    return CanteenSettingsModel(
      enforceCutoffValidation:
          json['enforceCutoffValidation'] as bool? ?? true,
      cutoffTimes: cutoffs,
      maxItemsPerReservation:
          (json['maxItemsPerReservation'] as num?)?.toInt() ?? 5,
      enableAutoNotifications:
          json['enableAutoNotifications'] as bool? ?? true,
    );
  }
}
