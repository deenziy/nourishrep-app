import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// Where the app keeps its data. Local by default (used by tests), replaced by
// Firestore after login.
abstract class StorageBackend {
  Future<Object?> read(String key);

  // A null value removes the key.
  Future<void> write(String key, Object? value);
}

class LocalBackend implements StorageBackend {
  @override
  Future<Object?> read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(key);

    return stored == null ? null : jsonDecode(stored);
  }

  @override
  Future<void> write(String key, Object? value) async {
    final prefs = await SharedPreferences.getInstance();

    if (value == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, jsonEncode(value));
    }
  }
}

class JsonStorage {
  static StorageBackend backend = LocalBackend();

  static Future<List<T>> loadList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final data = await load(key);

    if (data == null) return [];

    return (data as List)
        .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  static Future<Object?> load(String key) => backend.read(key);

  static Future<void> save(String key, Object value) =>
      backend.write(key, value);

  static Future<void> remove(String key) => backend.write(key, null);
}
