import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/food_diary_viewmodel.dart';
import '../../viewmodels/workout_viewmodel.dart';
import '../widgets/bar_chart.dart';
import '../widgets/date_label.dart';
import '../widgets/target_summary.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  bool _weekly = true;
  String? _exercise;

  @override
  Widget build(BuildContext context) {
    final diary = context.watch<FoodDiaryViewModel>();
    final workouts = context.watch<WorkoutViewModel>();

    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - 6 + i),
    );
    final labels = [for (final d in days) weekdayNames[d.weekday - 1]];

    final loggedDays = days
        .where((d) => diary.getEntriesForDate(d).isNotEmpty)
        .toList();
    final average = loggedDays.isEmpty
        ? 0.0
        : loggedDays.fold<double>(
                0,
                (sum, d) => sum + diary.getTotalCalories(d),
              ) /
              loggedDays.length;
    final workoutDays = days
        .where((d) => workouts.sessionsOn(d).isNotEmpty)
        .length;

    final names = {
      for (final session in workouts.sessions)
        for (final log in session.exercises) log.exerciseName,
    }.toList()..sort();
    final selected = names.contains(_exercise)
        ? _exercise
        : (names.isEmpty ? null : names.first);

    // Oldest to newest, at most the last 7 sessions of the exercise.
    final history = [
      for (final session in workouts.sessions.reversed)
        for (final log in session.exercises)
          if (log.exerciseName == selected) (session.date, log),
    ];
    final recent = history.length > 7
        ? history.sublist(history.length - 7)
        : history;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Daily')),
              ButtonSegment(value: true, label: Text('Weekly')),
            ],
            selected: {_weekly},
            onSelectionChanged: (s) => setState(() => _weekly = s.first),
          ),
          const SizedBox(height: 16),
          if (!_weekly) ...[
            TargetSummary(date: now),
            const SizedBox(height: 12),
            Text('${diary.getEntriesForDate(now).length} foods logged today'),
            Text('${workouts.sessionsOn(now).length} workouts logged today'),
          ] else ...[
            Text(
              'Food logged on ${loggedDays.length}/7 days · '
              'average ${average.toStringAsFixed(0)} kcal · '
              'trained on $workoutDays/7 days',
            ),
            const SizedBox(height: 16),
            const Text('Calories (kcal)'),
            SimpleBarChart(
              labels: labels,
              values: [for (final d in days) diary.getTotalCalories(d)],
            ),
            const Text('Protein (g)'),
            SimpleBarChart(
              labels: labels,
              values: [for (final d in days) diary.getTotalProtein(d)],
            ),
          ],
          const Divider(height: 32),
          const Text('Exercise progress', style: TextStyle(fontSize: 18)),
          if (selected == null)
            const Text('Log a workout to see your progress.')
          else ...[
            DropdownButton<String>(
              value: selected,
              isExpanded: true,
              items: [
                for (final name in names)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (name) => setState(() => _exercise = name),
            ),
            const Text('Top weight per session (kg)'),
            SimpleBarChart(
              labels: [
                for (final (date, _) in recent) '${date.day}/${date.month}',
              ],
              values: [for (final (_, log) in recent) log.topWeight],
            ),
            const Text('Volume per session (kg × reps)'),
            SimpleBarChart(
              labels: [
                for (final (date, _) in recent) '${date.day}/${date.month}',
              ],
              values: [for (final (_, log) in recent) log.volume],
            ),
          ],
        ],
      ),
    );
  }
}
