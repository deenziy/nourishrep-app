import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/food_item.dart';
import '../../viewmodels/food_viewmodel.dart';
import '../../viewmodels/food_diary_viewmodel.dart';

import '../widgets/macro_card.dart';
import '../widgets/feature_card.dart';
import '../widgets/meal_section_card.dart';

import '../widgets/date_label.dart';
import '../widgets/target_summary.dart';

import 'add_food_page.dart';
import 'recipe_builder_page.dart';
import 'search_food_page.dart';
import 'saved_foods_page.dart';
import '../../models/food_log_entry.dart';

class NutritionTrackerPage extends StatefulWidget {
  const NutritionTrackerPage({super.key});

  @override
  State<NutritionTrackerPage> createState() => _NutritionTrackerPageState();
}

class _NutritionTrackerPageState extends State<NutritionTrackerPage> {
  DateTime _date = DateTime.now();

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  // Open the page for manually adding a custom food.
  Future<void> openCustomFood(BuildContext context) async {
    final result = await Navigator.push<FoodItem>(
      context,
      MaterialPageRoute(builder: (_) => const AddFoodPage()),
    );

    if (result == null || !mounted) return;

    try {
      await context.read<FoodViewModel>().addFood(result);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${result.name} added to Saved Foods!'),
          backgroundColor: const Color(0xFF527A62),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save food. Please try again.')),
      );
    }
  }

  // Open the food search page.
  void openFoodSearch(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchFoodPage()),
    );
  }

  // Open the saved foods management page.
  void openFoodLibrary(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SavedFoodsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        title: const Text(
          'Nutrition Tracker',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF263D30),
          ),
        ),
      ),
      body: Consumer2<FoodViewModel, FoodDiaryViewModel>(
        builder: (context, foodViewModel, diaryViewModel, child) {
          final today = _date;

          final totalCalories = diaryViewModel.getTotalCalories(today);
          final totalProtein = diaryViewModel.getTotalProtein(today);
          final totalCarbs = diaryViewModel.getTotalCarbohydrates(today);
          final totalFat = diaryViewModel.getTotalFat(today);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page Introduction
                const Text(
                  'Track Your Nutrition',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263D30),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Keep track of what you eat and understand '
                  'your daily nutritional intake.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),

                const SizedBox(height: 24),

                // Daily Nutrition Summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F0E9),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.monitor_heart_outlined,
                            color: Color(0xFF527A62),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Nutrition Summary',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: Color(0xFF263D30),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      Text(
                        '${totalCalories.toStringAsFixed(0)} kcal',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263D30),
                        ),
                      ),

                      Text(
                        totalCalories == 0
                            ? 'No meals logged'
                            : 'Total calories consumed',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF626B63),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Reusable Macro Cards
                      Row(
                        children: [
                          MacroCard(label: 'Protein', value: totalProtein),
                          const SizedBox(width: 8),
                          MacroCard(label: 'Carbs', value: totalCarbs),
                          const SizedBox(width: 8),
                          MacroCard(label: 'Fat', value: totalFat),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TargetSummary(date: today),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // Food Management Section
                const Text(
                  'Add Food',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263D30),
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Choose how you want to record or manage your food.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 14),

                // First Row of Feature Cards
                Row(
                  children: [
                    Expanded(
                      child: FeatureCard(
                        icon: Icons.search,
                        title: 'Search Food',
                        description: 'Find food to view its nutrition',
                        onTap: () => openFoodSearch(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FeatureCard(
                        icon: Icons.add_circle_outline,
                        title: 'Custom Food',
                        description: 'Add food nutrition manually',
                        onTap: () => openCustomFood(context),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Second Row of Feature Cards
                Row(
                  children: [
                    Expanded(
                      child: FeatureCard(
                        icon: Icons.bookmark_outline,
                        title: 'Saved Foods',
                        description:
                            '${foodViewModel.foods.length} saved foods · Manage library',
                        onTap: () => openFoodLibrary(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FeatureCard(
                        icon: Icons.restaurant_menu,
                        title: 'Recipe Builder',
                        description: 'Calculate nutrition from ingredients',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RecipeBuilderPage(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                // Food Diary Section
                const Text(
                  'Food Diary',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263D30),
                  ),
                ),
                const SizedBox(height: 5),
                TextButton.icon(
                  onPressed: pickDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(dateLabel(today)),
                ),
                const SizedBox(height: 12),

                if (diaryViewModel.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        color: Color(0xFF527A62),
                      ),
                    ),
                  )
                else ...[
                  MealSectionCard(
                    diaryViewModel: diaryViewModel,
                    mealType: MealType.breakfast,
                    date: today,
                    title: 'Breakfast',
                    icon: Icons.wb_sunny_outlined,
                  ),
                  MealSectionCard(
                    diaryViewModel: diaryViewModel,
                    mealType: MealType.lunch,
                    date: today,
                    title: 'Lunch',
                    icon: Icons.lunch_dining_outlined,
                  ),
                  MealSectionCard(
                    diaryViewModel: diaryViewModel,
                    mealType: MealType.dinner,
                    date: today,
                    title: 'Dinner',
                    icon: Icons.dinner_dining_outlined,
                  ),
                  MealSectionCard(
                    diaryViewModel: diaryViewModel,
                    mealType: MealType.snacks,
                    date: today,
                    title: 'Snacks',
                    icon: Icons.local_cafe_outlined,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
