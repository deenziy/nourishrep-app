
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/food_log_entry.dart';

class FoodDiaryRepository {
  static const String _storageKey = 'food_diary_entries';

  Future<List<FoodLogEntry>> getEntries() async {
    final prefs = await SharedPreferences.getInstance();

    final String? storedData = prefs.getString(_storageKey);

    if (storedData == null || storedData.isEmpty) {
      return [];
    }

    final List<dynamic> decodedData = jsonDecode(storedData);

    return decodedData
        .map(
          (item) => FoodLogEntry.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> saveEntries(List<FoodLogEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();

    final String encodedData = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encodedData);
  }

  Future<void> clearEntries() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
