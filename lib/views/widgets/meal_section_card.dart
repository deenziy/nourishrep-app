import 'package:material_ui/material_ui.dart';

import '../../models/food_log_entry.dart';
import '../../viewmodels/food_diary_viewmodel.dart';
import 'edit_entry_dialog.dart';

class MealSectionCard extends StatelessWidget {
  final FoodDiaryViewModel diaryViewModel;
  final MealType mealType;
  final String title;
  final IconData icon;
  final DateTime date;

  const MealSectionCard({
    super.key,
    required this.diaryViewModel,
    required this.mealType,
    required this.title,
    required this.icon,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final todayEntries = diaryViewModel.getEntriesForMeal(date, mealType);

    final mealCalories = todayEntries.fold<double>(
      0,
      (total, entry) => total + entry.calories,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF527A62)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263D30),
                  ),
                ),
              ),
              Text(
                '${mealCalories.toStringAsFixed(0)} kcal',
                style: const TextStyle(
                  color: Color(0xFF527A62),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (todayEntries.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'No meals yet',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            )
          else
            ...todayEntries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.restaurant,
                      size: 18,
                      color: Color(0xFF527A62),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => editEntry(context, diaryViewModel, entry),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.foodName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF263D30),
                              ),
                            ),
                            Text(
                              '${entry.consumedGrams.toStringAsFixed(0)} g'
                              ' · tap to edit',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(
                      '${entry.calories.toStringAsFixed(0)} kcal',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete entry',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                      onPressed: () async {
                        await diaryViewModel.deleteFoodLog(entry.id);
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
