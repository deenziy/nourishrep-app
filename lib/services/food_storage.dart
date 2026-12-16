import '../models/food_item.dart';
import 'json_storage.dart';

class FoodStorage {
  static const String _storageKey = 'saved_foods';

  static Future<void> saveFoods(List<FoodItem> foods) => JsonStorage.save(
    _storageKey,
    foods.map((food) => food.toJson()).toList(),
  );

  static Future<List<FoodItem>> loadFoods() =>
      JsonStorage.loadList(_storageKey, FoodItem.fromJson);

  static Future<void> clearFoods() => JsonStorage.remove(_storageKey);
}
