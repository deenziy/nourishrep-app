
import 'package:flutter/foundation.dart';

import '../models/food_item.dart';
import '../repositories/food_repository.dart';

class FoodViewModel extends ChangeNotifier {
  final FoodRepository _repository;

  FoodViewModel({FoodRepository? repository})
      : _repository = repository ?? FoodRepository();

  final FoodItem defaultFood = const FoodItem(
    name: 'Grilled Chicken Breast',
    calories: 165,
    protein: 31,
    carbohydrates: 0,
    fat: 3.6,
  );

  List<FoodItem> _foods = [];
  FoodItem? _selectedFood;
  bool _isLoading = true;

  List<FoodItem> get foods => List.unmodifiable(_foods);

  FoodItem get currentFood => _selectedFood ?? defaultFood;

  bool get isLoading => _isLoading;

  // Load saved foods
  Future<void> loadFoods() async {
    _isLoading = true;
    notifyListeners();

    try {
      _foods = await _repository.getFoods();

      _selectedFood = _foods.isNotEmpty ? _foods.first : defaultFood;
    } catch (e) {
      _foods = [];
      _selectedFood = defaultFood;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Select a food
  void selectFood(FoodItem food) {
    _selectedFood = food;
    notifyListeners();
  }

  // Add food
  Future<void> addFood(FoodItem food) async {
    final updatedFoods = [..._foods, food];

    await _repository.saveFoods(updatedFoods);

    _foods = updatedFoods;
    _selectedFood = food;

    notifyListeners();
  }

  // Update food
  Future<void> updateFood(int index, FoodItem updatedFood) async {
    if (index < 0 || index >= _foods.length) return;

    final updatedFoods = [..._foods];
    final originalFood = updatedFoods[index];

    updatedFoods[index] = updatedFood;

    await _repository.saveFoods(updatedFoods);

    _foods = updatedFoods;

    if (identical(_selectedFood, originalFood)) {
      _selectedFood = updatedFood;
    }

    notifyListeners();
  }

  // Delete food
  Future<void> deleteFood(int index) async {
    if (index < 0 || index >= _foods.length) return;

    final updatedFoods = [..._foods];
    final deletedFood = updatedFoods.removeAt(index);

    await _repository.saveFoods(updatedFoods);

    _foods = updatedFoods;

    if (identical(_selectedFood, deletedFood)) {
      _selectedFood = _foods.isNotEmpty ? _foods.first : defaultFood;
    }

    notifyListeners();
  }

  // Clear all foods
  Future<void> clearFoods() async {
    await _repository.clearFoods();

    _foods = [];
    _selectedFood = defaultFood;

    notifyListeners();
  }
}
