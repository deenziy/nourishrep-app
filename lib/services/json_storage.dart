import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// Small helper to persist JSON lists/objects locally.
class JsonStorage {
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

  static Future<dynamic> load(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(key);

    return stored == null ? null : jsonDecode(stored);
  }

  static Future<void> save(String key, Object value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(value));
  }
}
