import '../models/food_log_entry.dart';
import '../services/json_storage.dart';

class FoodDiaryRepository {
  static const String _storageKey = 'food_diary_entries';

  Future<List<FoodLogEntry>> getEntries() =>
      JsonStorage.loadList(_storageKey, FoodLogEntry.fromJson);

  Future<void> saveEntries(List<FoodLogEntry> entries) => JsonStorage.save(
    _storageKey,
    entries.map((entry) => entry.toJson()).toList(),
  );

  Future<void> clearEntries() => JsonStorage.remove(_storageKey);
}
