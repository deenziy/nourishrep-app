
import '../models/food_item.dart';
import '../services/food_storage.dart';

class FoodRepository {
  Future<List<FoodItem>> getFoods() async {
    return await FoodStorage.loadFoods();
  }

  Future<void> saveFoods(List<FoodItem> foods) async {
    await FoodStorage.saveFoods(foods);
  }

  Future<void> clearFoods() async {
    await FoodStorage.clearFoods();
  }
}
