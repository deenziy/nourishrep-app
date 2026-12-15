import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/workout.dart';
import '../../viewmodels/workout_viewmodel.dart';
import '../widgets/confirm_delete.dart';
import '../widgets/date_label.dart';
import 'routine_form_page.dart';
import 'workout_log_page.dart';

class WorkoutPage extends StatelessWidget {
  const WorkoutPage({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<WorkoutViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Workout Tracker')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            onPressed: () => _open(context, const WorkoutLogPage()),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Log empty workout'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _open(context, const RoutineFormPage()),
            icon: const Icon(Icons.add),
            label: const Text('New routine'),
          ),
          const SizedBox(height: 20),
          const Text('My Routines', style: TextStyle(fontSize: 18)),
          if (viewModel.routines.isEmpty)
            const ListTile(title: Text('No routines yet.')),
          for (final routine in viewModel.routines)
            Card(
              child: ListTile(
                title: Text(routine.name),
                subtitle: Text(_describe(routine)),
                onTap: () => _open(context, WorkoutLogPage(routine: routine)),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      _open(context, RoutineFormPage(routine: routine));
                    } else if (await confirmDelete(context, routine.name)) {
                      await viewModel.deleteRoutine(routine.id);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          const Text('History', style: TextStyle(fontSize: 18)),
          if (viewModel.sessions.isEmpty)
            const ListTile(title: Text('No workouts logged yet.')),
          for (final session in viewModel.sessions)
            Card(
              child: ListTile(
                title: Text('${session.name} · ${dateLabel(session.date)}'),
                subtitle: Text(
                  session.exercises
                      .map((e) => '${e.exerciseName} (${e.sets.length} sets)')
                      .join(', '),
                ),
                onTap: () => _open(context, WorkoutLogPage(session: session)),
                trailing: IconButton(
                  tooltip: 'Delete workout',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (await confirmDelete(context, session.name)) {
                      await viewModel.deleteSession(session.id);
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _describe(WorkoutRoutine routine) {
    final days = routine.weekdays.map((d) => weekdayNames[d - 1]).join(', ');
    final count = '${routine.exerciseNames.length} exercises';

    return days.isEmpty ? count : '$days · $count';
  }
}
