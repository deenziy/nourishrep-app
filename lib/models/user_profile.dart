enum Gender { female, male, unspecified }

enum ActivityLevel { sedentary, light, moderate, active }

enum FitnessGoal { weightLoss, maintain, recomposition, muscleGain }

class NutritionTarget {
  final double calories; // kcal
  final double protein; // g
  final double carbohydrates; // g
  final double fat; // g
  final double sugar; // g
  final double fiber; // g
  final double sodium; // mg

  const NutritionTarget({
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    required this.sugar,
    this.fiber = 0,
    this.sodium = 0,
  });

  Map<String, dynamic> toJson() => {
    'calories': calories,
    'protein': protein,
    'carbohydrates': carbohydrates,
    'fat': fat,
    'sugar': sugar,
    'fiber': fiber,
    'sodium': sodium,
  };

  factory NutritionTarget.fromJson(Map<String, dynamic> json) {
    double read(String key) => (json[key] as num?)?.toDouble() ?? 0;

    return NutritionTarget(
      calories: read('calories'),
      protein: read('protein'),
      carbohydrates: read('carbohydrates'),
      fat: read('fat'),
      sugar: read('sugar'),
      fiber: read('fiber'),
      sodium: read('sodium'),
    );
  }
}

class UserProfile {
  final String name;
  final int age;
  final Gender gender;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activityLevel;
  final FitnessGoal goal;
  final String foodPreferences;

  const UserProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.goal,
    this.foodPreferences = '',
  });

  // Initial estimate (Mifflin-St Jeor). Informative only, meant for adults,
  // and always editable by the user.
  NutritionTarget estimateTarget() {
    final genderOffset = switch (gender) {
      Gender.male => 5,
      Gender.female => -161,
      Gender.unspecified => -78,
    };
    final activity = switch (activityLevel) {
      ActivityLevel.sedentary => 1.2,
      ActivityLevel.light => 1.375,
      ActivityLevel.moderate => 1.55,
      ActivityLevel.active => 1.725,
    };
    final adjustment = switch (goal) {
      FitnessGoal.weightLoss => -400,
      FitnessGoal.muscleGain => 250,
      FitnessGoal.maintain || FitnessGoal.recomposition => 0,
    };

    final bmr = 10 * weightKg + 6.25 * heightCm - 5 * age + genderOffset;
    final total = bmr * activity + adjustment;
    final calories = (total < 1200 ? 1200.0 : total).roundToDouble();

    final proteinPerKg = goal == FitnessGoal.maintain ? 1.2 : 1.6;
    final protein = (weightKg * proteinPerKg).roundToDouble();
    final fat = (calories * 0.25 / 9).roundToDouble();
    final remaining = (calories - protein * 4 - fat * 9) / 4;

    return NutritionTarget(
      calories: calories,
      protein: protein,
      carbohydrates: remaining < 0 ? 0 : remaining.roundToDouble(),
      fat: fat,
      sugar: (calories * 0.10 / 4).roundToDouble(),
      fiber: 25,
      sodium: 2000,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'age': age,
    'gender': gender.name,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'activityLevel': activityLevel.name,
    'goal': goal.name,
    'foodPreferences': foodPreferences,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String,
      age: (json['age'] as num).toInt(),
      gender: Gender.values.byName(json['gender'] as String),
      heightCm: (json['heightCm'] as num).toDouble(),
      weightKg: (json['weightKg'] as num).toDouble(),
      activityLevel: ActivityLevel.values.byName(
        json['activityLevel'] as String,
      ),
      goal: FitnessGoal.values.byName(json['goal'] as String),
      foodPreferences: json['foodPreferences'] as String? ?? '',
    );
  }
}
