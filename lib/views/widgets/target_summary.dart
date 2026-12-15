import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/food_diary_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../pages/profile_page.dart';
import 'nutrient_progress.dart';

// Daily intake compared against the user's targets.
class TargetSummary extends StatelessWidget {
  final DateTime date;

  const TargetSummary({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final diary = context.watch<FoodDiaryViewModel>();
    final target = context.watch<ProfileViewModel>().target;

    if (target == null) {
      return TextButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfilePage()),
        ),
        icon: const Icon(Icons.flag_outlined),
        label: const Text('Set your daily targets'),
      );
    }

    final left = target.calories - diary.getTotalCalories(date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          left >= 0
              ? '${left.toStringAsFixed(0)} kcal remaining'
              : '${(-left).toStringAsFixed(0)} kcal over target',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        NutrientProgress(
          label: 'Calories',
          value: diary.getTotalCalories(date),
          target: target.calories,
          unit: 'kcal',
        ),
        NutrientProgress(
          label: 'Protein',
          value: diary.getTotalProtein(date),
          target: target.protein,
        ),
        NutrientProgress(
          label: 'Carbs',
          value: diary.getTotalCarbohydrates(date),
          target: target.carbohydrates,
        ),
        NutrientProgress(
          label: 'Fat',
          value: diary.getTotalFat(date),
          target: target.fat,
        ),
        NutrientProgress(
          label: 'Sugar',
          value: diary.getTotalSugar(date),
          target: target.sugar,
        ),
        NutrientProgress(
          label: 'Fiber',
          value: diary.getTotalFiber(date),
          target: target.fiber,
        ),
        NutrientProgress(
          label: 'Sodium',
          value: diary.getTotalSodium(date),
          target: target.sodium,
          unit: 'mg',
        ),
      ],
    );
  }
}
