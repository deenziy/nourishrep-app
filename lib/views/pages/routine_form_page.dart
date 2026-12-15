import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/workout.dart';
import '../../viewmodels/workout_viewmodel.dart';
import '../widgets/date_label.dart';
import '../widgets/exercise_picker.dart';

class RoutineFormPage extends StatefulWidget {
  final WorkoutRoutine? routine;

  const RoutineFormPage({super.key, this.routine});

  @override
  State<RoutineFormPage> createState() => _RoutineFormPageState();
}

class _RoutineFormPageState extends State<RoutineFormPage> {
  late final _name = TextEditingController(text: widget.routine?.name);
  late final Set<int> _days = {...?widget.routine?.weekdays};
  late final List<String> _exercises = [...?widget.routine?.exerciseNames];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final name = await pickExercise(context);
    if (name != null && !_exercises.contains(name)) {
      setState(() => _exercises.add(name));
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a name and at least one exercise.')),
      );
      return;
    }

    await context.read<WorkoutViewModel>().saveRoutine(
      WorkoutRoutine(
        id:
            widget.routine?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        weekdays: _days.toList()..sort(),
        exerciseNames: _exercises,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine == null ? 'New Routine' : 'Edit Routine'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Routine name (e.g. Leg Day)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Schedule'),
          Wrap(
            spacing: 8,
            children: [
              for (var day = 1; day <= 7; day++)
                FilterChip(
                  label: Text(weekdayNames[day - 1]),
                  selected: _days.contains(day),
                  onSelected: (on) =>
                      setState(() => on ? _days.add(day) : _days.remove(day)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          for (final name in _exercises)
            ListTile(
              title: Text(name),
              trailing: IconButton(
                tooltip: 'Remove exercise',
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _exercises.remove(name)),
              ),
            ),
          OutlinedButton.icon(
            onPressed: _addExercise,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: const Text('Save routine')),
        ],
      ),
    );
  }
}
