
import 'recipe_ingredient.dart';

class Recipe {
  final String id;
  final String name;
  final List<RecipeIngredient> ingredients;
  final int servings;

  // Actual final weight after cooking, if known.
  final double? cookedWeightGrams;

  const Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    this.servings = 1,
    this.cookedWeightGrams,
  });

  double get totalCalories =>
      ingredients.fold(0, (sum, item) => sum + item.calories);

  double get totalProtein =>
      ingredients.fold(0, (sum, item) => sum + item.protein);

  double get totalCarbohydrates =>
      ingredients.fold(0, (sum, item) => sum + item.carbohydrates);

  double get totalFat =>
      ingredients.fold(0, (sum, item) => sum + item.fat);

  double get totalFiber =>
      ingredients.fold(0, (sum, item) => sum + item.fiber);

  double get totalSugar =>
      ingredients.fold(0, (sum, item) => sum + item.sugar);

  double get totalSodium =>
      ingredients.fold(0, (sum, item) => sum + item.sodium);

  double get totalIngredientWeight =>
      ingredients.fold(0, (sum, item) => sum + item.grams);

  // Nutrition per serving.
  double get caloriesPerServing => totalCalories / servings;
  double get proteinPerServing => totalProtein / servings;
  double get carbohydratesPerServing => totalCarbohydrates / servings;
  double get fatPerServing => totalFat / servings;

  // Nutrition per 100 g of the finished recipe.
  // Only available when the user provides the final cooked weight.
  double? get caloriesPer100g =>
      cookedWeightGrams != null && cookedWeightGrams! > 0
          ? totalCalories * 100 / cookedWeightGrams!
          : null;

  double? get proteinPer100g =>
      cookedWeightGrams != null && cookedWeightGrams! > 0
          ? totalProtein * 100 / cookedWeightGrams!
          : null;

  double? get carbohydratesPer100g =>
      cookedWeightGrams != null && cookedWeightGrams! > 0
          ? totalCarbohydrates * 100 / cookedWeightGrams!
          : null;

  double? get fatPer100g =>
      cookedWeightGrams != null && cookedWeightGrams! > 0
          ? totalFat * 100 / cookedWeightGrams!
          : null;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ingredients': ingredients.map((item) => item.toJson()).toList(),
      'servings': servings,
      'cookedWeightGrams': cookedWeightGrams,
    };
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      name: json['name'] as String,
      ingredients: (json['ingredients'] as List)
          .map(
            (item) => RecipeIngredient.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      servings: (json['servings'] as num?)?.toInt() ?? 1,
      cookedWeightGrams:
          (json['cookedWeightGrams'] as num?)?.toDouble(),
    );
  }
}
