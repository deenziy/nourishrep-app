import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/food_catalog.dart';
import '../../models/food_item.dart';
import '../../models/recipe.dart';
import '../../models/recipe_ingredient.dart';
import '../../viewmodels/food_viewmodel.dart';
import '../../viewmodels/recipe_viewmodel.dart';
import '../widgets/confirm_delete.dart';

class RecipeBuilderPage extends StatefulWidget {
  const RecipeBuilderPage({super.key});

  @override
  State<RecipeBuilderPage> createState() => _RecipeBuilderPageState();
}

class _RecipeBuilderPageState extends State<RecipeBuilderPage> {
  final _name = TextEditingController();
  final _grams = TextEditingController(text: '100');
  final _cooked = TextEditingController();
  final List<RecipeIngredient> _ingredients = [];
  FoodItem? _food;

  @override
  void dispose() {
    _name.dispose();
    _grams.dispose();
    _cooked.dispose();
    super.dispose();
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _addIngredient() {
    final grams = double.tryParse(_grams.text.trim());
    final food = _food;

    if (food == null || grams == null || !grams.isFinite || grams <= 0) {
      _message('Choose a food and a valid weight.');
      return;
    }
    setState(() {
      _ingredients.add(RecipeIngredient(food: food, grams: grams));
    });
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _ingredients.isEmpty) {
      _message('Add a recipe name and at least one ingredient.');
      return;
    }

    final entered = double.tryParse(_cooked.text.trim());
    final recipe = Recipe(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      ingredients: [..._ingredients],
      cookedWeightGrams: entered != null && entered > 0 ? entered : null,
    );
    // Without a cooked weight, use the total ingredient weight.
    final weight = recipe.cookedWeightGrams ?? recipe.totalIngredientWeight;
    double per100(double total) => total * 100 / weight;

    final foods = context.read<FoodViewModel>();
    final recipes = context.read<RecipeViewModel>();

    if (foods.foods.any(
      (f) => f.name.toLowerCase() == recipe.name.toLowerCase(),
    )) {
      _message('A saved food with this name already exists.');
      return;
    }

    await recipes.add(recipe);
    await foods.addFood(
      FoodItem(
        name: recipe.name,
        calories: per100(recipe.totalCalories),
        protein: per100(recipe.totalProtein),
        carbohydrates: per100(recipe.totalCarbohydrates),
        fat: per100(recipe.totalFat),
        fiber: per100(recipe.totalFiber),
        sugar: per100(recipe.totalSugar),
        sodium: per100(recipe.totalSodium),
        source: 'Recipe',
      ),
    );

    if (!mounted) return;
    _message('Recipe saved. You can log it from Search Food.');
    setState(() {
      _name.clear();
      _cooked.clear();
      _ingredients.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<FoodViewModel>().foods;
    final recipes = context.watch<RecipeViewModel>();
    final options = {
      for (final food in [...foodCatalog, ...saved]) food.name: food,
    };
    final total = Recipe(id: '', name: '', ingredients: _ingredients);

    return Scaffold(
      appBar: AppBar(title: const Text('Recipe Builder')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Recipe name'),
          ),
          DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Ingredient'),
            items: [
              for (final name in options.keys)
                DropdownMenuItem(value: name, child: Text(name)),
            ],
            onChanged: (name) => _food = options[name],
          ),
          TextField(
            controller: _grams,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Weight (g)'),
          ),
          TextButton.icon(
            onPressed: _addIngredient,
            icon: const Icon(Icons.add),
            label: const Text('Add ingredient'),
          ),
          for (final item in _ingredients)
            ListTile(
              title: Text(item.food.name),
              subtitle: Text(
                '${item.grams.toStringAsFixed(0)} g · '
                '${item.calories.toStringAsFixed(0)} kcal',
              ),
              trailing: IconButton(
                tooltip: 'Remove ingredient',
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _ingredients.remove(item)),
              ),
            ),
          Text(
            'Total: ${total.totalCalories.toStringAsFixed(0)} kcal · '
            'P ${total.totalProtein.toStringAsFixed(1)} g · '
            'C ${total.totalCarbohydrates.toStringAsFixed(1)} g · '
            'F ${total.totalFat.toStringAsFixed(1)} g',
          ),
          TextField(
            controller: _cooked,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Cooked weight (g, optional)',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: const Text('Save recipe')),
          const Divider(height: 32),
          for (final recipe in recipes.recipes)
            ListTile(
              title: Text(recipe.name),
              subtitle: Text(
                '${recipe.ingredients.length} ingredients · '
                '${recipe.totalCalories.toStringAsFixed(0)} kcal total',
              ),
              trailing: IconButton(
                tooltip: 'Delete recipe',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (await confirmDelete(context, recipe.name)) {
                    await recipes.delete(recipe.id);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
