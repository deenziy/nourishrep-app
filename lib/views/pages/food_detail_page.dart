
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/food_item.dart';
import '../../models/food_log_entry.dart';
import '../../viewmodels/food_viewmodel.dart';
import '../../viewmodels/food_diary_viewmodel.dart';

class FoodDetailPage extends StatefulWidget {
  const FoodDetailPage({super.key});

  @override
  State<FoodDetailPage> createState() => _FoodDetailPageState();
}

class _FoodDetailPageState extends State<FoodDetailPage> {
  final TextEditingController _gramsController =
      TextEditingController(text: '100');

  MealType selectedMealType = MealType.breakfast;

  @override
  void dispose() {
    _gramsController.dispose();
    super.dispose();
  }

  // Save the selected food to Food Library.
  Future<void> saveFoodToLibrary(FoodItem food) async {
    final viewModel = context.read<FoodViewModel>();

    final alreadySaved = viewModel.foods.any(
      (savedFood) =>
          savedFood.name.trim().toLowerCase() ==
          food.name.trim().toLowerCase(),
    );

    if (alreadySaved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This food is already in Saved Foods.'),
        ),
      );
      return;
    }

    try {
      await viewModel.addFood(food);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food.name} saved successfully!'),
          backgroundColor: const Color(0xFF527A62),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save food.'),
        ),
      );
    }
  }

  // Add the selected food to Food Diary.
  Future<void> addToDiary(FoodItem food) async {
    final grams = double.tryParse(_gramsController.text.trim());

    if (grams == null || grams <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid portion in grams.'),
        ),
      );
      return;
    }

    try {
      await context.read<FoodDiaryViewModel>().addFoodToDiary(
            food: food,
            consumedGrams: grams,
            mealType: selectedMealType,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${food.name} (${grams.toStringAsFixed(0)}g) added to '
            '${mealLabel(selectedMealType)}!',
          ),
          backgroundColor: const Color(0xFF527A62),
        ),
      );

      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to add food to diary.'),
        ),
      );
    }
  }

  String mealLabel(MealType meal) {
    switch (meal) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snacks:
        return 'Snacks';
    }
  }

  Widget buildNutritionCard(
    String value,
    String label,
    String unit,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 10,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F0E9),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF527A62),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            Text(
              unit,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FoodViewModel>(
      builder: (context, viewModel, child) {
        final currentFood = viewModel.currentFood;
        final isLoading = viewModel.isLoading;

        final isSaved = viewModel.foods.any(
          (food) =>
              food.name.trim().toLowerCase() ==
              currentFood.name.trim().toLowerCase(),
        );

        final grams =
            double.tryParse(_gramsController.text.trim()) ?? 0;

        final estimatedCalories =
            currentFood.calories * grams / 100;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'NOURISHREP',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 20,
              ),
            ),
          ),

          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF527A62),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    18,
                    10,
                    18,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Food Details',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263D30),
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Discover your food nutrition.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 18),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.network(
                          'https://images.unsplash.com/photo-1532550907401-a500c9a57435?w=1000',
                          height: 190,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 190,
                              color: const Color(0xFFE5EDE6),
                              child: const Center(
                                child: Icon(
                                  Icons.restaurant,
                                  size: 60,
                                  color: Color(0xFF527A62),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Food Name and Save Button
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentFood.name,
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF263D30),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Nutrition information per 100 g',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            tooltip: isSaved
                                ? 'Already saved'
                                : 'Save food',
                            onPressed: isSaved
                                ? null
                                : () => saveFoodToLibrary(currentFood),
                            icon: Icon(
                              isSaved
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: const Color(0xFF527A62),
                              size: 28,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Nutrition Facts',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263D30),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          buildNutritionCard(
                            currentFood.calories.toString(),
                            'Calories',
                            'kcal',
                          ),
                          const SizedBox(width: 10),
                          buildNutritionCard(
                            currentFood.protein.toString(),
                            'Protein',
                            'grams',
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          buildNutritionCard(
                            currentFood.carbohydrates.toString(),
                            'Carbs',
                            'grams',
                          ),
                          const SizedBox(width: 10),
                          buildNutritionCard(
                            currentFood.fat.toString(),
                            'Fat',
                            'grams',
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Your Portion',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263D30),
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Enter how much of this food you consumed.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: _gramsController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Consumed amount',
                          suffixText: 'grams (g)',
                          prefixIcon: const Icon(
                            Icons.scale_outlined,
                            color: Color(0xFF527A62),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Meal Category',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF263D30),
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<MealType>(
                        initialValue: selectedMealType,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        items: MealType.values.map((meal) {
                          return DropdownMenuItem(
                            value: meal,
                            child: Text(mealLabel(meal)),
                          );
                        }).toList(),
                        onChanged: (meal) {
                          if (meal != null) {
                            setState(() {
                              selectedMealType = meal;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 20),

                      // Estimated Calories
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F0E9),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Estimated Calories',
                              style: TextStyle(
                                color: Color(0xFF626B63),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${estimatedCalories.toStringAsFixed(1)} kcal',
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF263D30),
                              ),
                            ),
                            const Text(
                              'Calculated based on your portion.',
                              style: TextStyle(
                                color: Color(0xFF626B63),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Add to Food Diary
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: () => addToDiary(currentFood),
                          icon: const Icon(
                            Icons.add_circle_outline,
                          ),
                          label: const Text(
                            'Add Food to Diary',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
