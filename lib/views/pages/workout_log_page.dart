import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/workout.dart';
import '../../viewmodels/workout_viewmodel.dart';
import '../widgets/date_label.dart';
import '../widgets/exercise_picker.dart';

// Text values of one set row while the user is typing.
class _SetDraft {
  String weight;
  String reps;
  String rpe;

  _SetDraft({this.weight = '', this.reps = '', this.rpe = ''});

  factory _SetDraft.from(WorkoutSet set) => _SetDraft(
    weight: '${set.weightKg}',
    reps: '${set.reps}',
    rpe: set.rpe == null ? '' : '${set.rpe}',
  );

  bool get isEmpty => weight.isEmpty && reps.isEmpty && rpe.isEmpty;

  // Null when the values are invalid. Empty weight means bodyweight.
  WorkoutSet? toSet() {
    double? number(String text) =>
        double.tryParse(text.trim().replaceAll(',', '.'));

    final kg = weight.trim().isEmpty ? 0.0 : number(weight);
    final count = int.tryParse(reps.trim());
    final effort = rpe.trim().isEmpty ? null : number(rpe);

    if (kg == null || !kg.isFinite || kg < 0) return null;
    if (count == null || count <= 0) return null;
    if (rpe.trim().isNotEmpty &&
        (effort == null || effort < 1 || effort > 10)) {
      return null;
    }
    return WorkoutSet(weightKg: kg, reps: count, rpe: effort);
  }
}

class _ExerciseDraft {
  final String name;
  final List<_SetDraft> sets;

  _ExerciseDraft(this.name, this.sets);
}

class WorkoutLogPage extends StatefulWidget {
  final WorkoutRoutine? routine; // start a session from a routine
  final WorkoutSession? session; // edit an existing session

  const WorkoutLogPage({super.key, this.routine, this.session});

  @override
  State<WorkoutLogPage> createState() => _WorkoutLogPageState();
}

class _WorkoutLogPageState extends State<WorkoutLogPage> {
  late final _name = TextEditingController(
    text: widget.session?.name ?? widget.routine?.name ?? 'Workout',
  );
  late DateTime _date = widget.session?.date ?? DateTime.now();
  final List<_ExerciseDraft> _exercises = [];

  @override
  void initState() {
    super.initState();

    final session = widget.session;
    if (session != null) {
      for (final log in session.exercises) {
        _exercises.add(
          _ExerciseDraft(
            log.exerciseName,
            log.sets.map(_SetDraft.from).toList(),
          ),
        );
      }
    } else {
      for (final name in widget.routine?.exerciseNames ?? const <String>[]) {
        _exercises.add(_draftFor(name));
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  // Pre-fill with the previous performance of this exercise.
  _ExerciseDraft _draftFor(String name) {
    final last = context.read<WorkoutViewModel>().lastSets(name);

    return _ExerciseDraft(
      name,
      last.isEmpty ? [_SetDraft()] : last.map(_SetDraft.from).toList(),
    );
  }

  Future<void> _addExercise() async {
    final name = await pickExercise(context);
    if (name != null && mounted) {
      setState(() => _exercises.add(_draftFor(name)));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    final logs = <ExerciseLog>[];

    for (final exercise in _exercises) {
      final sets = <WorkoutSet>[];

      for (final draft in exercise.sets.where((s) => !s.isEmpty)) {
        final set = draft.toSet();
        if (set == null) {
          _message('Check ${exercise.name}: reps are required, RPE is 1-10.');
          return;
        }
        sets.add(set);
      }
      if (sets.isNotEmpty) {
        logs.add(ExerciseLog(exerciseName: exercise.name, sets: sets));
      }
    }

    if (logs.isEmpty) {
      _message('Record at least one set.');
      return;
    }

    try {
      await context.read<WorkoutViewModel>().saveSession(
        WorkoutSession(
          id:
              widget.session?.id ??
              DateTime.now().microsecondsSinceEpoch.toString(),
          name: _name.text.trim().isEmpty ? 'Workout' : _name.text.trim(),
          date: _date,
          exercises: logs,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) _message('Failed to save workout.');
    }
  }

  Widget _input(
    Object key,
    String label,
    String value,
    ValueChanged<String> onChanged,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 6),
        child: TextFormField(
          key: ValueKey((key, label)),
          initialValue: value,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, isDense: true),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log Workout')),
      // Not a lazy list, so rows keep their typed values when scrolled.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Session name'),
            ),
            TextButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(dateLabel(_date)),
            ),
            for (final exercise in _exercises)
              Card(
                key: ObjectKey(exercise),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              exercise.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove exercise',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                setState(() => _exercises.remove(exercise)),
                          ),
                        ],
                      ),
                      for (final (index, set) in exercise.sets.indexed)
                        Row(
                          key: ObjectKey(set),
                          children: [
                            SizedBox(width: 28, child: Text('${index + 1}')),
                            _input(
                              set,
                              'kg',
                              set.weight,
                              (v) => set.weight = v,
                            ),
                            _input(set, 'Reps', set.reps, (v) => set.reps = v),
                            _input(set, 'RPE', set.rpe, (v) => set.rpe = v),
                            IconButton(
                              tooltip: 'Remove set',
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () =>
                                  setState(() => exercise.sets.remove(set)),
                            ),
                          ],
                        ),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => exercise.sets.add(_SetDraft())),
                        icon: const Icon(Icons.add),
                        label: const Text('Add set'),
                      ),
                    ],
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: _addExercise,
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: const Text('Save workout')),
          ],
        ),
      ),
    );
  }
}
