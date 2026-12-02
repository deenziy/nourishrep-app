
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/food_item.dart';
import '../../viewmodels/food_viewmodel.dart';
import 'add_food_page.dart';
import 'food_detail_page.dart';

class SavedFoodsPage extends StatelessWidget {
  const SavedFoodsPage({super.key});

  Future<void> editFood(
    BuildContext context,
    FoodItem food,
  ) async {
    final result = await Navigator.push<FoodItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddFoodPage(initialFood: food),
      ),
    );

    if (result == null || !context.mounted) return;

    final viewModel = context.read<FoodViewModel>();

    final index = viewModel.foods.indexWhere(
      (item) => identical(item, food),
    );

    if (index == -1) return;

    try {
      await viewModel.updateFood(index, result);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${result.name} updated successfully!'),
          backgroundColor: const Color(0xFF527A62),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update food.'),
        ),
      );
    }
  }

  Future<void> deleteFood(
    BuildContext context,
    FoodItem food,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Food?'),
          content: Text(
            'Are you sure you want to remove ${food.name} '
            'from your Saved Foods?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final viewModel = context.read<FoodViewModel>();

    final index = viewModel.foods.indexWhere(
      (item) => identical(item, food),
    );

    if (index == -1) return;

    try {
      await viewModel.deleteFood(index);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food.name} removed from Saved Foods.'),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to delete food.'),
        ),
      );
    }
  }

  void openFoodDetails(BuildContext context, FoodItem food) {
    context.read<FoodViewModel>().selectFood(food);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FoodDetailPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        title: const Text(
          'Saved Foods',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF263D30),
          ),
        ),
      ),
      body: Consumer<FoodViewModel>(
        builder: (context, viewModel, child) {
          final foods = viewModel.foods;

          if (viewModel.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF527A62),
              ),
            );
          }

          if (foods.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.bookmark_border,
                      size: 65,
                      color: Color(0xFF9AA89E),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No Saved Foods Yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263D30),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Save your favorite foods from Food Details '
                      'or add your own custom food.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.search),
                      label: const Text('Explore Food'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF527A62),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                '${foods.length} saved food${foods.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),

              ...foods.map((food) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE5EDE6),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE8F0E9),
                      child: Icon(
                        Icons.restaurant,
                        color: Color(0xFF527A62),
                      ),
                    ),
                    title: Text(
                      food.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263D30),
                      ),
                    ),
                    subtitle: Text(
                      '${food.calories.toStringAsFixed(0)} kcal · '
                      '${food.protein.toStringAsFixed(1)} g protein / 100 g',
                    ),
                    onTap: () {
                      openFoodDetails(context, food);
                    },
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          editFood(context, food);
                        } else if (value == 'delete') {
                          deleteFood(context, food);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined),
                              SizedBox(width: 10),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              SizedBox(width: 10),
                              Text('Delete'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
