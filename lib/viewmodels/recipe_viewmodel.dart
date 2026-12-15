import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../services/json_storage.dart';

class RecipeViewModel extends ChangeNotifier {
  static const _key = 'recipes';

  List<Recipe> _recipes = [];

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Future<void> load() async {
    _recipes = await JsonStorage.loadList(_key, Recipe.fromJson);
    notifyListeners();
  }

  Future<void> add(Recipe recipe) => _persist([..._recipes, recipe]);

  Future<void> delete(String id) =>
      _persist(_recipes.where((r) => r.id != id).toList());

  Future<void> _persist(List<Recipe> updated) async {
    await JsonStorage.save(_key, updated.map((r) => r.toJson()).toList());
    _recipes = updated;
    notifyListeners();
  }
}
