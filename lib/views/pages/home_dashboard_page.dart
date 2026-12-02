
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/food_viewmodel.dart';
import '../../viewmodels/food_diary_viewmodel.dart';
import 'nutrition_tracker_page.dart';

class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({super.key});

  void showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature is coming soon!'),
        backgroundColor: const Color(0xFF527A62),
      ),
    );
  }

  void openNutritionTracker(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NutritionTrackerPage(),
      ),
    );
  }

  Widget buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263D30),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget buildQuickAccess({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: const Color(0xFF527A62),
                size: 27,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263D30),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF626B63),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildMacroSummary(String label, double value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '${value.toStringAsFixed(1)} g',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF527A62),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF626B63),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        title: const Text(
          'NOURISHREP',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: Color(0xFF263D30),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              showComingSoon(context, 'Profile');
            },
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),

      body: Consumer2<FoodViewModel, FoodDiaryViewModel>(
        builder: (context, foodViewModel, diaryViewModel, child) {
          final today = DateTime.now();

          final totalCalories =
              diaryViewModel.getTotalCalories(today);
          final totalProtein =
              diaryViewModel.getTotalProtein(today);
          final totalCarbs =
              diaryViewModel.getTotalCarbohydrates(today);
          final totalFat =
              diaryViewModel.getTotalFat(today);

          final todayEntries =
              diaryViewModel.getEntriesForDate(today);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR DAILY OVERVIEW',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Color(0xFF527A62),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Eat well. Train better.',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263D30),
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Stay consistent and make progress every day.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 24),

                // Daily Nutrition Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F0E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            color: Color(0xFF527A62),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Daily Nutrition',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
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

                      const SizedBox(height: 5),

                      Text(
                        todayEntries.isEmpty
                            ? 'Start logging your meals to see your daily nutrition summary.'
                            : '${todayEntries.length} food entries logged today.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF626B63),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          buildMacroSummary('Protein', totalProtein),
                          const SizedBox(width: 8),
                          buildMacroSummary('Carbs', totalCarbs),
                          const SizedBox(width: 8),
                          buildMacroSummary('Fat', totalFat),
                        ],
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            openNutritionTracker(context);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF527A62),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Open Nutrition Tracker'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Quick Access
                buildSectionTitle(
                  'Quick Access',
                  'Manage your nutrition and workout activities.',
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    buildQuickAccess(
                      icon: Icons.restaurant,
                      title: 'Nutrition',
                      subtitle: 'Track your food',
                      backgroundColor: const Color(0xFFE8F0E9),
                      onTap: () => openNutritionTracker(context),
                    ),
                    const SizedBox(width: 12),
                    buildQuickAccess(
                      icon: Icons.fitness_center,
                      title: 'Workout',
                      subtitle: 'Log your training',
                      backgroundColor: const Color(0xFFEDF3F8),
                      onTap: () {
                        showComingSoon(context, 'Workout Tracker');
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    buildQuickAccess(
                      icon: Icons.bar_chart,
                      title: 'Progress',
                      subtitle: 'Review your progress',
                      backgroundColor: const Color(0xFFF1EFF9),
                      onTap: () {
                        showComingSoon(context, 'Progress Dashboard');
                      },
                    ),
                    const SizedBox(width: 12),
                    buildQuickAccess(
                      icon: Icons.smart_toy_outlined,
                      title: 'Nourish AI',
                      subtitle: 'Get nutrition ideas',
                      backgroundColor: const Color(0xFFFBF1E8),
                      onTap: () {
                        showComingSoon(context, 'Nourish AI');
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Workout Summary
                buildSectionTitle(
                  "Today's Activity",
                  'Keep track of your daily training.',
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE5EDE6),
                    ),
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFFEDF3F8),
                        child: Icon(
                          Icons.fitness_center,
                          color: Color(0xFF527A62),
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'No workout logged yet',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF263D30),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Your workout summary will appear here.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Food Library Summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE5EDE6),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.bookmark_outline,
                        color: Color(0xFF527A62),
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Food Library',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF263D30),
                              ),
                            ),
                            Text(
                              'Your personally saved food entries.',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${foodViewModel.foods.length} foods',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF527A62),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
