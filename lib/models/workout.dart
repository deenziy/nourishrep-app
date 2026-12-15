class Exercise {
  final String name;
  final String muscleGroup;

  const Exercise(this.name, this.muscleGroup);

  Map<String, dynamic> toJson() => {'name': name, 'muscleGroup': muscleGroup};

  factory Exercise.fromJson(Map<String, dynamic> json) =>
      Exercise(json['name'] as String, json['muscleGroup'] as String);
}

class WorkoutRoutine {
  final String id;
  final String name;

  // DateTime.monday (1) to DateTime.sunday (7).
  final List<int> weekdays;
  final List<String> exerciseNames;

  const WorkoutRoutine({
    required this.id,
    required this.name,
    required this.weekdays,
    required this.exerciseNames,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'weekdays': weekdays,
    'exerciseNames': exerciseNames,
  };

  factory WorkoutRoutine.fromJson(Map<String, dynamic> json) => WorkoutRoutine(
    id: json['id'] as String,
    name: json['name'] as String,
    weekdays: List<int>.from(json['weekdays'] as List),
    exerciseNames: List<String>.from(json['exerciseNames'] as List),
  );
}

class WorkoutSet {
  final double weightKg;
  final int reps;
  final double? rpe; // 1 - 10

  const WorkoutSet({required this.weightKg, required this.reps, this.rpe});

  double get volume => weightKg * reps;

  Map<String, dynamic> toJson() => {
    'weightKg': weightKg,
    'reps': reps,
    'rpe': rpe,
  };

  factory WorkoutSet.fromJson(Map<String, dynamic> json) => WorkoutSet(
    weightKg: (json['weightKg'] as num).toDouble(),
    reps: (json['reps'] as num).toInt(),
    rpe: (json['rpe'] as num?)?.toDouble(),
  );
}

class ExerciseLog {
  final String exerciseName;
  final List<WorkoutSet> sets;

  const ExerciseLog({required this.exerciseName, required this.sets});

  double get volume => sets.fold(0, (sum, set) => sum + set.volume);

  double get topWeight =>
      sets.fold(0, (top, set) => set.weightKg > top ? set.weightKg : top);

  Map<String, dynamic> toJson() => {
    'exerciseName': exerciseName,
    'sets': sets.map((set) => set.toJson()).toList(),
  };

  factory ExerciseLog.fromJson(Map<String, dynamic> json) => ExerciseLog(
    exerciseName: json['exerciseName'] as String,
    sets: (json['sets'] as List)
        .map(
          (item) => WorkoutSet.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(),
  );
}

class WorkoutSession {
  final String id;
  final String name;
  final DateTime date;
  final List<ExerciseLog> exercises;

  const WorkoutSession({
    required this.id,
    required this.name,
    required this.date,
    required this.exercises,
  });

  int get totalSets => exercises.fold(0, (sum, log) => sum + log.sets.length);

  double get totalVolume => exercises.fold(0, (sum, log) => sum + log.volume);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'date': date.toIso8601String(),
    'exercises': exercises.map((log) => log.toJson()).toList(),
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: json['id'] as String,
    name: json['name'] as String,
    date: DateTime.parse(json['date'] as String),
    exercises: (json['exercises'] as List)
        .map(
          (item) =>
              ExerciseLog.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(),
  );
}
