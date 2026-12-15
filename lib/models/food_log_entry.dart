enum MealType { breakfast, lunch, dinner, snacks }

class FoodLogEntry {
  final String id;
  final String foodName;

  // Nutrition values per 100 grams.
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbohydratesPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double sugarPer100g;
  final double sodiumPer100g; // mg

  // Actual amount consumed.
  final double consumedGrams;

  final MealType mealType;
  final DateTime loggedAt;

  const FoodLogEntry({
    required this.id,
    required this.foodName,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbohydratesPer100g,
    required this.fatPer100g,
    required this.consumedGrams,
    required this.mealType,
    required this.loggedAt,
    this.fiberPer100g = 0,
    this.sugarPer100g = 0,
    this.sodiumPer100g = 0,
  });

  FoodLogEntry copyWith({double? consumedGrams, MealType? mealType}) {
    return FoodLogEntry(
      id: id,
      foodName: foodName,
      caloriesPer100g: caloriesPer100g,
      proteinPer100g: proteinPer100g,
      carbohydratesPer100g: carbohydratesPer100g,
      fatPer100g: fatPer100g,
      fiberPer100g: fiberPer100g,
      sugarPer100g: sugarPer100g,
      sodiumPer100g: sodiumPer100g,
      consumedGrams: consumedGrams ?? this.consumedGrams,
      mealType: mealType ?? this.mealType,
      loggedAt: loggedAt,
    );
  }

  // Calculate nutrition based on consumed grams.
  double get calories => caloriesPer100g * consumedGrams / 100;

  double get protein => proteinPer100g * consumedGrams / 100;

  double get carbohydrates => carbohydratesPer100g * consumedGrams / 100;

  double get fat => fatPer100g * consumedGrams / 100;

  double get fiber => fiberPer100g * consumedGrams / 100;

  double get sugar => sugarPer100g * consumedGrams / 100;

  double get sodium => sodiumPer100g * consumedGrams / 100;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodName': foodName,
      'caloriesPer100g': caloriesPer100g,
      'proteinPer100g': proteinPer100g,
      'carbohydratesPer100g': carbohydratesPer100g,
      'fatPer100g': fatPer100g,
      'fiberPer100g': fiberPer100g,
      'sugarPer100g': sugarPer100g,
      'sodiumPer100g': sodiumPer100g,
      'consumedGrams': consumedGrams,
      'mealType': mealType.name,
      'loggedAt': loggedAt.toIso8601String(),
    };
  }

  factory FoodLogEntry.fromJson(Map<String, dynamic> json) {
    return FoodLogEntry(
      id: json['id'] as String,
      foodName: json['foodName'] as String,
      caloriesPer100g: (json['caloriesPer100g'] as num).toDouble(),
      proteinPer100g: (json['proteinPer100g'] as num).toDouble(),
      carbohydratesPer100g: (json['carbohydratesPer100g'] as num).toDouble(),
      fatPer100g: (json['fatPer100g'] as num).toDouble(),
      fiberPer100g: (json['fiberPer100g'] as num?)?.toDouble() ?? 0,
      sugarPer100g: (json['sugarPer100g'] as num?)?.toDouble() ?? 0,
      sodiumPer100g: (json['sodiumPer100g'] as num?)?.toDouble() ?? 0,
      consumedGrams: (json['consumedGrams'] as num).toDouble(),
      mealType: MealType.values.firstWhere(
        (type) => type.name == json['mealType'],
      ),
      loggedAt: DateTime.parse(json['loggedAt'] as String),
    );
  }
}
