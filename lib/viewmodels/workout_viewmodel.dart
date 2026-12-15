import 'package:flutter/foundation.dart';

import '../data/exercise_library.dart';
import '../models/workout.dart';
import '../services/json_storage.dart';

class WorkoutViewModel extends ChangeNotifier {
  static const _routineKey = 'workout_routines';
  static const _sessionKey = 'workout_sessions';
  static const _exerciseKey = 'custom_exercises';

  List<WorkoutRoutine> _routines = [];
  List<WorkoutSession> _sessions = [];
  List<Exercise> _customExercises = [];

  List<WorkoutRoutine> get routines => List.unmodifiable(_routines);

  List<Exercise> get exercises => [...exerciseLibrary, ..._customExercises];

  // Newest first.
  List<WorkoutSession> get sessions =>
      [..._sessions]..sort((a, b) => b.date.compareTo(a.date));

  Future<void> load() async {
    _routines = await JsonStorage.loadList(
      _routineKey,
      WorkoutRoutine.fromJson,
    );
    _sessions = await JsonStorage.loadList(
      _sessionKey,
      WorkoutSession.fromJson,
    );
    _customExercises = await JsonStorage.loadList(
      _exerciseKey,
      Exercise.fromJson,
    );
    notifyListeners();
  }

  List<WorkoutSession> sessionsOn(DateTime day) => _sessions
      .where(
        (s) =>
            s.date.year == day.year &&
            s.date.month == day.month &&
            s.date.day == day.day,
      )
      .toList();

  Future<void> addCustomExercise(Exercise exercise) async {
    final exists = exercises.any(
      (e) => e.name.toLowerCase() == exercise.name.toLowerCase(),
    );
    if (exists) return;

    final updated = [..._customExercises, exercise];
    await JsonStorage.save(
      _exerciseKey,
      updated.map((e) => e.toJson()).toList(),
    );
    _customExercises = updated;
    notifyListeners();
  }

  // Adds the routine, or replaces the one with the same id.
  Future<void> saveRoutine(WorkoutRoutine routine) async {
    final updated = [..._routines];
    final index = updated.indexWhere((r) => r.id == routine.id);
    index == -1 ? updated.add(routine) : updated[index] = routine;
    await _persistRoutines(updated);
  }

  Future<void> deleteRoutine(String id) =>
      _persistRoutines(_routines.where((r) => r.id != id).toList());

  Future<void> saveSession(WorkoutSession session) async {
    final updated = [..._sessions];
    final index = updated.indexWhere((s) => s.id == session.id);
    index == -1 ? updated.add(session) : updated[index] = session;
    await _persistSessions(updated);
  }

  Future<void> deleteSession(String id) =>
      _persistSessions(_sessions.where((s) => s.id != id).toList());

  // Most recent sets of an exercise, used to pre-fill a new session.
  List<WorkoutSet> lastSets(String exerciseName) {
    for (final session in sessions) {
      for (final log in session.exercises) {
        if (log.exerciseName == exerciseName) return log.sets;
      }
    }
    return [];
  }

  Future<void> _persistRoutines(List<WorkoutRoutine> updated) async {
    await JsonStorage.save(
      _routineKey,
      updated.map((r) => r.toJson()).toList(),
    );
    _routines = updated;
    notifyListeners();
  }

  Future<void> _persistSessions(List<WorkoutSession> updated) async {
    await JsonStorage.save(
      _sessionKey,
      updated.map((s) => s.toJson()).toList(),
    );
    _sessions = updated;
    notifyListeners();
  }
}
