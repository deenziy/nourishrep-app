import 'package:material_ui/material_ui.dart';

import '../../models/food_log_entry.dart';
import '../../viewmodels/food_diary_viewmodel.dart';

// Edit the portion or meal category of a diary entry.
Future<void> editEntry(
  BuildContext context,
  FoodDiaryViewModel diary,
  FoodLogEntry entry,
) async {
  var grams = entry.consumedGrams.toString();
  var meal = entry.mealType;

  final updated = await showDialog<FoodLogEntry>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(entry.foodName),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: grams,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Grams'),
            onChanged: (value) => grams = value,
          ),
          DropdownButtonFormField<MealType>(
            initialValue: meal,
            decoration: const InputDecoration(labelText: 'Meal'),
            items: [
              for (final type in MealType.values)
                DropdownMenuItem(value: type, child: Text(type.name)),
            ],
            onChanged: (value) => meal = value ?? meal,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final parsed = double.tryParse(grams.trim());
            if (parsed == null || !parsed.isFinite || parsed <= 0) return;

            Navigator.pop(
              dialogContext,
              entry.copyWith(consumedGrams: parsed, mealType: meal),
            );
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );

  if (updated != null) await diary.updateFoodLog(updated);
}
