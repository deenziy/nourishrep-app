import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nourishrep_app/services/online_food_service.dart';

void main() {
  test('parses both sources and skips incomplete products', () async {
    final client = MockClient((request) async {
      final body = request.url.host == 'world.openfoodfacts.org'
          ? {
              'products': [
                {
                  'product_name': 'Crackers',
                  'brands': 'Acme',
                  'nutriments': {
                    'energy-kcal_100g': 450,
                    'proteins_100g': '8',
                    'carbohydrates_100g': 60,
                    'fat_100g': 20,
                    'sodium_100g': 0.5,
                  },
                },
                {'product_name': 'Incomplete', 'nutriments': {}},
              ],
            }
          : {
              'foods': [
                {
                  'description': 'Banana, raw',
                  'foodNutrients': [
                    {'nutrientId': 1008, 'value': 89},
                    {'nutrientId': 1003, 'value': 1.1},
                    {'nutrientId': 1005, 'value': 22.8},
                    {'nutrientId': 1004, 'value': 0.3},
                  ],
                },
              ],
            };
      return http.Response(jsonEncode(body), 200);
    });

    final result = await OnlineFoodService(
      client: client,
      usdaKey: 'test',
    ).search('banana');

    expect(result.foods.length, 2);
    final crackers = result.foods.firstWhere(
      (f) => f.name == 'Crackers (Acme)',
    );
    expect(crackers.sodium, 500);
    expect(crackers.protein, 8);
    expect(result.notes, isEmpty);
  });

  test('reports a failing source without crashing', () async {
    final client = MockClient((_) async => http.Response('busy', 503));

    final result = await OnlineFoodService(
      client: client,
      usdaKey: '',
    ).search('banana');

    expect(result.foods, isEmpty);
    expect(result.notes.length, 2);
  });
}
