// Unit tests for workout statistics: volume (kg x reps) and top weight,
// which feed the Progress page charts.
import 'package:flutter_test/flutter_test.dart';
import 'package:nourishrep_app/models/workout.dart';

void main() {
  group('WorkoutSet', () {
    test('volume is weight x reps', () {
      // Arrange
      const set = WorkoutSet(weightKg: 40, reps: 12);

      // Act
      final volume = set.volume;

      // Assert
      expect(volume, equals(480));
    });

    test('bodyweight set (0 kg) has 0 volume', () {
      // Arrange
      const set = WorkoutSet(weightKg: 0, reps: 15);

      // Act + Assert
      expect(set.volume, equals(0));
    });
  });

  group('ExerciseLog', () {
    const log = ExerciseLog(
      exerciseName: 'Hip Thrust',
      sets: [
        WorkoutSet(weightKg: 40, reps: 12, rpe: 7),
        WorkoutSet(weightKg: 50, reps: 10, rpe: 8),
        WorkoutSet(weightKg: 45, reps: 8),
      ],
    );

    test('volume adds up all sets', () {
      // Arrange: 40x12 + 50x10 + 45x8 = 480 + 500 + 360

      // Act
      final volume = log.volume;

      // Assert
      expect(volume, equals(1340));
    });

    test('top weight is the heaviest set, not the last one', () {
      // Act
      final top = log.topWeight;

      // Assert
      expect(top, equals(50));
    });

    test('an exercise without sets has 0 volume and 0 top weight', () {
      // Arrange
      const empty = ExerciseLog(exerciseName: 'Squat', sets: []);

      // Act + Assert
      expect(empty.volume, equals(0));
      expect(empty.topWeight, equals(0));
    });
  });

  group('WorkoutSession', () {
    test('totals count every set and every kg moved', () {
      // Arrange
      final session = WorkoutSession(
        id: '1',
        name: 'Leg Day',
        date: DateTime(2026, 12, 15),
        exercises: const [
          ExerciseLog(
            exerciseName: 'Squat',
            sets: [
              WorkoutSet(weightKg: 60, reps: 5),
              WorkoutSet(weightKg: 60, reps: 5),
            ],
          ),
          ExerciseLog(
            exerciseName: 'Leg Press',
            sets: [WorkoutSet(weightKg: 100, reps: 10)],
          ),
        ],
      );

      // Act
      final sets = session.totalSets;
      final volume = session.totalVolume;

      // Assert
      expect(sets, equals(3));
      expect(volume, equals(1600)); // 300 + 300 + 1000
    });

    test('survives toJson and fromJson (rpe stays optional)', () {
      // Arrange
      final original = WorkoutSession(
        id: '2',
        name: 'Push',
        date: DateTime(2026, 12, 16, 7, 30),
        exercises: const [
          ExerciseLog(
            exerciseName: 'Bench Press',
            sets: [WorkoutSet(weightKg: 50, reps: 8, rpe: 8.5)],
          ),
        ],
      );

      // Act
      final restored = WorkoutSession.fromJson(original.toJson());

      // Assert
      expect(restored.date, equals(original.date));
      expect(restored.exercises.first.sets.first.rpe, equals(8.5));
      expect(restored.totalVolume, equals(400));
    });
  });
}
