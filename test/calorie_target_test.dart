// Unit tests for the daily calorie and macro estimate (UserProfile.estimateTarget).
//
// Why this feature: it is pure logic (no UI, no storage, no network), it has
// clear formulas, and it has edge cases (minimum calories, goals, gender).
// Formula: Mifflin-St Jeor BMR x activity factor, then a goal adjustment.
import 'package:flutter_test/flutter_test.dart';
import 'package:nourishrep_app/models/user_profile.dart';

// Helper so every test only states the values it cares about.
UserProfile buildProfile({
  int age = 25,
  Gender gender = Gender.female,
  double heightCm = 160,
  double weightKg = 55,
  ActivityLevel activity = ActivityLevel.moderate,
  FitnessGoal goal = FitnessGoal.maintain,
}) {
  return UserProfile(
    name: 'Test',
    age: age,
    gender: gender,
    heightCm: heightCm,
    weightKg: weightKg,
    activityLevel: activity,
    goal: goal,
  );
}

void main() {
  group('estimateTarget calories', () {
    test('female, moderately active, maintain', () {
      // Arrange
      // BMR = 10*55 + 6.25*160 - 5*25 - 161 = 1264, x 1.55 = 1959.2
      final profile = buildProfile();

      // Act
      final target = profile.estimateTarget();

      // Assert
      expect(target.calories, equals(1959));
    });

    test('male uses a different gender offset', () {
      // Arrange
      // BMR = 10*70 + 6.25*175 - 5*30 + 5 = 1648.75, x 1.375 = 2267.03
      final profile = buildProfile(
        age: 30,
        gender: Gender.male,
        heightCm: 175,
        weightKg: 70,
        activity: ActivityLevel.light,
      );

      // Act
      final target = profile.estimateTarget();

      // Assert
      expect(target.calories, equals(2267));
    });

    test('unspecified gender sits between male and female', () {
      // Arrange
      final female = buildProfile(gender: Gender.female);
      final male = buildProfile(gender: Gender.male);
      final unspecified = buildProfile(gender: Gender.unspecified);

      // Act
      final femaleKcal = female.estimateTarget().calories;
      final maleKcal = male.estimateTarget().calories;
      final unspecifiedKcal = unspecified.estimateTarget().calories;

      // Assert
      expect(unspecifiedKcal, greaterThan(femaleKcal));
      expect(unspecifiedKcal, lessThan(maleKcal));
    });

    test('weight loss subtracts 400 kcal', () {
      // Arrange
      final maintain = buildProfile(goal: FitnessGoal.maintain);
      final loss = buildProfile(goal: FitnessGoal.weightLoss);

      // Act
      final difference =
          maintain.estimateTarget().calories - loss.estimateTarget().calories;

      // Assert
      expect(difference, equals(400));
    });

    test('muscle gain adds 250 kcal', () {
      // Arrange
      final maintain = buildProfile(goal: FitnessGoal.maintain);
      final gain = buildProfile(goal: FitnessGoal.muscleGain);

      // Act
      final difference =
          gain.estimateTarget().calories - maintain.estimateTarget().calories;

      // Assert
      expect(difference, equals(250));
    });

    test('never goes below 1200 kcal', () {
      // Arrange
      // BMR 1264 x 1.2 = 1516.8, minus 400 = 1116.8 (below the minimum).
      final profile = buildProfile(
        activity: ActivityLevel.sedentary,
        goal: FitnessGoal.weightLoss,
      );

      // Act
      final target = profile.estimateTarget();

      // Assert
      expect(target.calories, equals(1200));
    });
  });

  group('estimateTarget macros', () {
    test('protein is 1.2 g/kg for maintain and 1.6 g/kg otherwise', () {
      // Arrange
      final maintain = buildProfile(goal: FitnessGoal.maintain);
      final recomposition = buildProfile(goal: FitnessGoal.recomposition);

      // Act
      final maintainProtein = maintain.estimateTarget().protein;
      final recompositionProtein = recomposition.estimateTarget().protein;

      // Assert
      expect(maintainProtein, equals(66)); // 55 kg x 1.2
      expect(recompositionProtein, equals(88)); // 55 kg x 1.6
    });

    test('fat is about 25% of calories', () {
      // Arrange
      final profile = buildProfile();

      // Act
      final target = profile.estimateTarget();

      // Assert
      expect(target.fat, equals(54)); // 1959 x 0.25 / 9 = 54.4
    });

    test('macros add up to the calorie target (within rounding)', () {
      // Arrange
      final profile = buildProfile(goal: FitnessGoal.muscleGain);

      // Act
      final target = profile.estimateTarget();
      final macroCalories =
          target.protein * 4 + target.carbohydrates * 4 + target.fat * 9;

      // Assert
      expect((macroCalories - target.calories).abs(), lessThanOrEqualTo(10));
    });

    test('carbohydrates never become negative', () {
      // Arrange
      // Heavy person with the minimum calories: protein alone is very high.
      final profile = buildProfile(
        weightKg: 150,
        heightCm: 150,
        age: 60,
        activity: ActivityLevel.sedentary,
        goal: FitnessGoal.weightLoss,
      );

      // Act
      final target = profile.estimateTarget();

      // Assert
      expect(target.carbohydrates, greaterThanOrEqualTo(0));
    });
  });

  group('serialization', () {
    test('UserProfile survives toJson and fromJson', () {
      // Arrange
      final original = buildProfile(
        gender: Gender.male,
        activity: ActivityLevel.active,
        goal: FitnessGoal.muscleGain,
      );

      // Act
      final restored = UserProfile.fromJson(original.toJson());

      // Assert
      expect(restored.gender, equals(Gender.male));
      expect(restored.activityLevel, equals(ActivityLevel.active));
      expect(restored.goal, equals(FitnessGoal.muscleGain));
      expect(
        restored.estimateTarget().calories,
        equals(original.estimateTarget().calories),
      );
    });

    test('NutritionTarget fills missing fields with 0', () {
      // Arrange
      final json = {'calories': 2000, 'protein': 100};

      // Act
      final target = NutritionTarget.fromJson(json);

      // Assert
      expect(target.calories, equals(2000));
      expect(target.fiber, equals(0));
      expect(target.sodium, equals(0));
    });
  });
}
