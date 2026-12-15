import 'package:flutter_test/flutter_test.dart';
import 'package:nourishrep_app/models/food_log_entry.dart';
import 'package:nourishrep_app/models/user_profile.dart';
import 'package:nourishrep_app/models/workout.dart';

void main() {
  test('portion is calculated from values per 100 g', () {
    final entry = FoodLogEntry(
      id: '1',
      foodName: 'Chicken',
      caloriesPer100g: 165,
      proteinPer100g: 31,
      carbohydratesPer100g: 0,
      fatPer100g: 3.6,
      consumedGrams: 150,
      mealType: MealType.lunch,
      loggedAt: DateTime(2026, 1, 1),
    );

    expect(entry.calories, 247.5);
    expect(FoodLogEntry.fromJson(entry.toJson()).calories, 247.5);
  });

  test('target estimate uses Mifflin-St Jeor', () {
    const profile = UserProfile(
      name: 'Test',
      age: 25,
      gender: Gender.female,
      heightCm: 160,
      weightKg: 55,
      activityLevel: ActivityLevel.moderate,
      goal: FitnessGoal.maintain,
    );

    expect(profile.estimateTarget().calories, 1959);
  });

  test('workout volume and top weight', () {
    const log = ExerciseLog(
      exerciseName: 'Hip Thrust',
      sets: [
        WorkoutSet(weightKg: 40, reps: 12, rpe: 7),
        WorkoutSet(weightKg: 45, reps: 10, rpe: 8),
      ],
    );

    expect(log.volume, 930);
    expect(log.topWeight, 45);
  });
}
