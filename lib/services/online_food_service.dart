import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/food_item.dart';

class OnlineSearchResult {
  final List<FoodItem> foods;

  // Messages about sources that failed or were skipped.
  final List<String> notes;

  const OnlineSearchResult(this.foods, this.notes);
}

// Searches Open Food Facts (packaged products) and USDA FoodData Central.
// All returned values are per 100 g, sodium in mg.
class OnlineFoodService {
  // Pass with: flutter run --dart-define=USDA_API_KEY=your_key
  static const _usdaKey = String.fromEnvironment('USDA_API_KEY');

  final http.Client _client;
  final String usdaKey;

  OnlineFoodService({http.Client? client, this.usdaKey = _usdaKey})
    : _client = client ?? http.Client();

  // Order: Indonesian products, then USDA, then the rest of the world.
  Future<OnlineSearchResult> search(String query) async {
    final notes = <String>[];
    final failed = <String>{};

    Future<List<FoodItem>> run(
      String name,
      Future<List<FoodItem>> request,
    ) async {
      try {
        return await request;
      } catch (_) {
        failed.add(name);
        return [];
      }
    }

    final results = await Future.wait([
      run('Open Food Facts', _openFoodFacts(query, country: 'indonesia')),
      usdaKey.isEmpty ? Future.value(<FoodItem>[]) : run('USDA', _usda(query)),
      run('Open Food Facts', _openFoodFacts(query)),
    ]);

    // The same product can appear in both Open Food Facts searches.
    final seen = <String>{};
    final foods = [
      for (final food in results.expand((list) => list))
        if (seen.add(food.barcode ?? food.name)) food,
    ];

    for (final name in failed) {
      notes.add('$name is unavailable. Check your connection and retry.');
    }
    if (usdaKey.isEmpty) notes.add('USDA skipped: no API key set.');

    return OnlineSearchResult(foods, notes);
  }

  Future<Map<String, dynamic>> _getJson(Uri url) async {
    final response = await _client
        .get(
          url,
          // Browsers do not allow setting User-Agent.
          headers: kIsWeb
              ? null
              : {'User-Agent': 'NourishRep/1.0 (student app)'},
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  static double? _number(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('${value ?? ''}');

  Future<List<FoodItem>> _openFoodFacts(String query, {String? country}) async {
    final json = await _getJson(
      Uri.https('world.openfoodfacts.org', '/cgi/search.pl', {
        'search_terms': query,
        'search_simple': '1',
        'action': 'process',
        'json': '1',
        'page_size': '20',
        'fields': 'code,product_name,brands,nutriments',
        if (country != null) ...{
          'tagtype_0': 'countries',
          'tag_contains_0': 'contains',
          'tag_0': country,
        },
      }),
    );
    final foods = <FoodItem>[];

    for (final product in json['products'] as List? ?? const []) {
      final name = (product['product_name'] as String?)?.trim() ?? '';
      final nutrients = product['nutriments'] as Map? ?? const {};
      double? read(String key) => _number(nutrients['${key}_100g']);

      final kilojoules = read('energy');
      final calories =
          read('energy-kcal') ??
          (kilojoules == null ? null : kilojoules / 4.184);
      final protein = read('proteins');
      final carbs = read('carbohydrates');
      final fat = read('fat');

      // Skip incomplete products instead of showing misleading zeros.
      if (name.isEmpty ||
          calories == null ||
          protein == null ||
          carbs == null ||
          fat == null) {
        continue;
      }

      final brand = (product['brands'] as String?)?.trim();

      foods.add(
        FoodItem(
          name: brand == null || brand.isEmpty ? name : '$name ($brand)',
          calories: calories,
          protein: protein,
          carbohydrates: carbs,
          fat: fat,
          fiber: read('fiber') ?? 0,
          sugar: read('sugars') ?? 0,
          sodium: (read('sodium') ?? 0) * 1000, // API gives grams
          brand: brand,
          barcode: product['code'] as String?,
          source: country == null ? 'Open Food Facts' : 'Open Food Facts (ID)',
        ),
      );
    }
    return foods;
  }

  Future<List<FoodItem>> _usda(String query) async {
    final json = await _getJson(
      Uri.https('api.nal.usda.gov', '/fdc/v1/foods/search', {
        'api_key': usdaKey,
        'query': query,
        'pageSize': '20',
        'dataType': 'Foundation,SR Legacy',
      }),
    );
    final foods = <FoodItem>[];

    for (final item in json['foods'] as List? ?? const []) {
      final values = <int, double>{};
      for (final nutrient in item['foodNutrients'] as List? ?? const []) {
        final id = _number(nutrient['nutrientId'])?.toInt();
        final value = _number(nutrient['value']);
        if (id != null && value != null) values[id] = value;
      }

      final name = (item['description'] as String?)?.trim() ?? '';
      // 1008 kcal; 2047/2048 are used by some Foundation foods.
      final calories = values[1008] ?? values[2048] ?? values[2047];
      final protein = values[1003];
      final carbs = values[1005];
      final fat = values[1004];

      if (name.isEmpty ||
          calories == null ||
          protein == null ||
          carbs == null ||
          fat == null) {
        continue;
      }

      foods.add(
        FoodItem(
          name: name,
          calories: calories,
          protein: protein,
          carbohydrates: carbs,
          fat: fat,
          fiber: values[1079] ?? 0,
          sugar: values[2000] ?? values[1063] ?? 0,
          sodium: values[1093] ?? 0,
          source: 'USDA FoodData Central',
        ),
      );
    }
    return foods;
  }
}
