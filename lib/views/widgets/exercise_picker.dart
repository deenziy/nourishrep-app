import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/exercise_library.dart';
import '../../models/workout.dart';
import '../../viewmodels/workout_viewmodel.dart';

// Returns the chosen exercise name, or null when cancelled.
Future<String?> pickExercise(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _ExercisePicker(),
  );
}

class _ExercisePicker extends StatefulWidget {
  const _ExercisePicker();

  @override
  State<_ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends State<_ExercisePicker> {
  String _query = '';
  String _group = muscleGroups.last;

  Future<void> _addCustom() async {
    final name = _query.trim();
    await context.read<WorkoutViewModel>().addCustomExercise(
      Exercise(name, _group),
    );
    if (mounted) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final all = context.watch<WorkoutViewModel>().exercises;
    final results = all
        .where(
          (e) =>
              e.name.toLowerCase().contains(query) ||
              e.muscleGroup.toLowerCase().contains(query),
        )
        .toList();
    final canAdd =
        query.isNotEmpty && !all.any((e) => e.name.toLowerCase() == query);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search exercise or muscle group',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            if (canAdd)
              Row(
                children: [
                  DropdownButton<String>(
                    value: _group,
                    items: muscleGroups
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (g) => setState(() => _group = g!),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: _addCustom,
                      child: Text('Add "${_query.trim()}"'),
                    ),
                  ),
                ],
              ),
            Expanded(
              child: ListView(
                children: [
                  for (final exercise in results)
                    ListTile(
                      title: Text(exercise.name),
                      subtitle: Text(exercise.muscleGroup),
                      onTap: () => Navigator.pop(context, exercise.name),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
