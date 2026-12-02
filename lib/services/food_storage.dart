
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/food_item.dart';

class FoodStorage {
  static const String _storageKey = 'saved_foods';

  static Future<void> saveFoods(List<FoodItem> foods) async {
    final prefs = await SharedPreferences.getInstance();

    final foodData = foods.map((food) => food.toJson()).toList();

    await prefs.setString(
      _storageKey,
      jsonEncode(foodData),
    );
  }

  static Future<List<FoodItem>> loadFoods() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_storageKey);

    if (savedData == null) {
      return [];
    }

    final List<dynamic> decodedData = jsonDecode(savedData);

    return decodedData.map((item) {
      return FoodItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  static Future<void> clearFoods() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
