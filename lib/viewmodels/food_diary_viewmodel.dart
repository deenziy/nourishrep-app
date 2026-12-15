import 'package:flutter/foundation.dart';

import '../models/food_item.dart';
import '../models/food_log_entry.dart';
import '../repositories/food_diary_repository.dart';

class FoodDiaryViewModel extends ChangeNotifier {
  final FoodDiaryRepository _repository;

  FoodDiaryViewModel({FoodDiaryRepository? repository})
    : _repository = repository ?? FoodDiaryRepository();

  List<FoodLogEntry> _entries = [];

  bool _isLoading = true;

  List<FoodLogEntry> get entries => List.unmodifiable(_entries);

  bool get isLoading => _isLoading;

  Future<void> loadEntries() async {
    _isLoading = true;
    notifyListeners();

    try {
      _entries = await _repository.getEntries();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a selected food to the diary.
  Future<void> addFoodToDiary({
    required FoodItem food,
    required double consumedGrams,
    required MealType mealType,
    DateTime? loggedAt,
  }) async {
    if (consumedGrams <= 0) {
      throw ArgumentError('Consumed grams must be greater than zero.');
    }

    final now = loggedAt ?? DateTime.now();

    final entry = FoodLogEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      foodName: food.name,
      caloriesPer100g: food.calories,
      proteinPer100g: food.protein,
      carbohydratesPer100g: food.carbohydrates,
      fatPer100g: food.fat,
      fiberPer100g: food.fiber,
      sugarPer100g: food.sugar,
      sodiumPer100g: food.sodium,
      consumedGrams: consumedGrams,
      mealType: mealType,
      loggedAt: now,
    );

    final updatedEntries = [..._entries, entry];

    await _repository.saveEntries(updatedEntries);

    _entries = updatedEntries;
    notifyListeners();
  }

  // Update an existing diary entry.
  Future<void> updateFoodLog(FoodLogEntry updatedEntry) async {
    final index = _entries.indexWhere((entry) => entry.id == updatedEntry.id);

    if (index == -1) return;

    final updatedEntries = [..._entries];
    updatedEntries[index] = updatedEntry;

    await _repository.saveEntries(updatedEntries);

    _entries = updatedEntries;
    notifyListeners();
  }

  // Delete an existing diary entry.
  Future<void> deleteFoodLog(String entryId) async {
    final updatedEntries = _entries
        .where((entry) => entry.id != entryId)
        .toList();

    await _repository.saveEntries(updatedEntries);

    _entries = updatedEntries;
    notifyListeners();
  }

  // Get diary entries for a selected date.
  List<FoodLogEntry> getEntriesForDate(DateTime date) {
    return _entries.where((entry) {
      return entry.loggedAt.year == date.year &&
          entry.loggedAt.month == date.month &&
          entry.loggedAt.day == date.day;
    }).toList();
  }

  // Get entries for a particular meal.
  List<FoodLogEntry> getEntriesForMeal(DateTime date, MealType mealType) {
    return getEntriesForDate(date)
        .where((entry) => entry.mealType == mealType)
        .toList();
  }

  double getTotalCalories(DateTime date) {
    return getEntriesForDate(date)
        .fold(0, (total, entry) => total + entry.calories);
  }

  double getTotalProtein(DateTime date) {
    return getEntriesForDate(date)
        .fold(0, (total, entry) => total + entry.protein);
  }

  double getTotalCarbohydrates(DateTime date) {
    return getEntriesForDate(date)
        .fold(0, (total, entry) => total + entry.carbohydrates);
  }

  double getTotalFat(DateTime date) {
    return getEntriesForDate(date).fold(0, (total, entry) => total + entry.fat);
  }

  double getTotalFiber(DateTime date) {
    return getEntriesForDate(date)
        .fold(0, (total, entry) => total + entry.fiber);
  }

  double getTotalSugar(DateTime date) {
    return getEntriesForDate(date)
        .fold(0, (total, entry) => total + entry.sugar);
  }

  double getTotalSodium(DateTime date) {
    return getEntriesForDate(date)
        .fold(0, (total, entry) => total + entry.sodium);
  }

  Future<void> clearDiary() async {
    await _repository.clearEntries();

    _entries = [];
    notifyListeners();
  }
}
