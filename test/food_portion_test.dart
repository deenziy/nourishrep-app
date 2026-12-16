// Unit tests for the nutrition of a logged portion (FoodLogEntry).
// Food values are stored per 100 g, so each getter scales them by the grams
// the user actually ate.
import 'package:flutter_test/flutter_test.dart';
import 'package:nourishrep_app/models/food_log_entry.dart';

FoodLogEntry buildEntry({double grams = 150}) {
  return FoodLogEntry(
    id: '1',
    foodName: 'Dada ayam panggang',
    caloriesPer100g: 165,
    proteinPer100g: 31,
    carbohydratesPer100g: 0,
    fatPer100g: 3.6,
    sodiumPer100g: 75,
    consumedGrams: grams,
    mealType: MealType.lunch,
    loggedAt: DateTime(2026, 12, 15, 12),
  );
}

void main() {
  group('portion calculation', () {
    test('150 g is 1.5x the per-100 g values', () {
      // Arrange
      final entry = buildEntry(grams: 150);

      // Act
      final calories = entry.calories;
      final protein = entry.protein;

      // Assert
      expect(calories, closeTo(247.5, 0.001));
      expect(protein, closeTo(46.5, 0.001));
      expect(entry.carbohydrates, equals(0));
      expect(entry.fat, closeTo(5.4, 0.001));
    });

    test('100 g returns the per-100 g values unchanged', () {
      // Arrange
      final entry = buildEntry(grams: 100);

      // Act
      final calories = entry.calories;

      // Assert
      expect(calories, equals(165));
    });

    test('optional nutrients scale too (sodium in mg)', () {
      // Arrange
      final entry = buildEntry(grams: 200);

      // Act
      final sodium = entry.sodium;

      // Assert
      expect(sodium, equals(150));
      expect(entry.fiber, equals(0)); // not provided, defaults to 0
    });

    test('0 g gives 0 for every nutrient', () {
      // Arrange
      final entry = buildEntry(grams: 0);

      // Act + Assert
      expect(entry.calories, equals(0));
      expect(entry.protein, equals(0));
      expect(entry.fat, equals(0));
    });
  });

  group('editing an entry (copyWith)', () {
    test('changing grams recalculates nutrition', () {
      // Arrange
      final entry = buildEntry(grams: 100);

      // Act
      final edited = entry.copyWith(consumedGrams: 250);

      // Assert
      expect(edited.calories, closeTo(412.5, 0.001));
      expect(entry.calories, equals(165)); // the original is unchanged
    });

    test('changing the meal keeps the portion', () {
      // Arrange
      final entry = buildEntry();

      // Act
      final edited = entry.copyWith(mealType: MealType.dinner);

      // Assert
      expect(edited.mealType, equals(MealType.dinner));
      expect(edited.consumedGrams, equals(150));
      expect(edited.id, equals(entry.id));
    });
  });

  group('saving and loading', () {
    test('toJson then fromJson keeps all values', () {
      // Arrange
      final entry = buildEntry();

      // Act
      final restored = FoodLogEntry.fromJson(entry.toJson());

      // Assert
      expect(restored.foodName, equals('Dada ayam panggang'));
      expect(restored.calories, closeTo(entry.calories, 0.001));
      expect(restored.sodium, equals(entry.sodium));
      expect(restored.mealType, equals(MealType.lunch));
      expect(restored.loggedAt, equals(entry.loggedAt));
    });

    test('old saved data without fiber, sugar and sodium still loads', () {
      // Arrange
      final oldJson = {
        'id': 'old',
        'foodName': 'Nasi',
        'caloriesPer100g': 130,
        'proteinPer100g': 2.7,
        'carbohydratesPer100g': 28,
        'fatPer100g': 0.3,
        'consumedGrams': 200,
        'mealType': 'dinner',
        'loggedAt': '2026-01-01T19:00:00.000',
      };

      // Act
      final entry = FoodLogEntry.fromJson(oldJson);

      // Assert
      expect(entry.calories, equals(260));
      expect(entry.fiber, equals(0));
      expect(entry.sugar, equals(0));
      expect(entry.sodium, equals(0));
    });
  });
}
