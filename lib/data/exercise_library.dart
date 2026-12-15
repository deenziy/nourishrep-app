import '../models/workout.dart';

const List<String> muscleGroups = [
  'Glutes',
  'Legs',
  'Back',
  'Chest',
  'Shoulders',
  'Arms',
  'Core',
  'Other',
];

const List<Exercise> exerciseLibrary = [
  Exercise('Hip Thrust', 'Glutes'),
  Exercise('Glute Bridge', 'Glutes'),
  Exercise('Squat', 'Legs'),
  Exercise('Romanian Deadlift', 'Legs'),
  Exercise('Leg Press', 'Legs'),
  Exercise('Leg Curl', 'Legs'),
  Exercise('Leg Extension', 'Legs'),
  Exercise('Bulgarian Split Squat', 'Legs'),
  Exercise('Lat Pulldown', 'Back'),
  Exercise('Seated Cable Row', 'Back'),
  Exercise('Deadlift', 'Back'),
  Exercise('Chest Press', 'Chest'),
  Exercise('Bench Press', 'Chest'),
  Exercise('Push Up', 'Chest'),
  Exercise('Shoulder Press', 'Shoulders'),
  Exercise('Lateral Raise', 'Shoulders'),
  Exercise('Bicep Curl', 'Arms'),
  Exercise('Tricep Pushdown', 'Arms'),
  Exercise('Plank (reps = seconds)', 'Core'),
  Exercise('Cable Crunch', 'Core'),
];
