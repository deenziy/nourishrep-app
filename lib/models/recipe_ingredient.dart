
import 'food_item.dart';

class RecipeIngredient {
  final FoodItem food;
  final double grams;

  const RecipeIngredient({
    required this.food,
    required this.grams,
  });

  double get calories => food.calories * grams / 100;
  double get protein => food.protein * grams / 100;
  double get carbohydrates => food.carbohydrates * grams / 100;
  double get fat => food.fat * grams / 100;
  double get fiber => food.fiber * grams / 100;
  double get sugar => food.sugar * grams / 100;
  double get sodium => food.sodium * grams / 100;

  Map<String, dynamic> toJson() {
    return {
      'food': food.toJson(),
      'grams': grams,
    };
  }

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      food: FoodItem.fromJson(
        Map<String, dynamic>.from(json['food'] as Map),
      ),
      grams: (json['grams'] as num).toDouble(),
    );
  }
}
