import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';

/// Talks to TheMealDB (free API, no key needed).
class MealService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const Duration _timeout = Duration(seconds: 10);

  Future<List<Meal>> _getMeals(String path) async {
    final response =
        await http.get(Uri.parse('$_baseUrl/$path')).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final meals = data['meals'];
    if (meals == null) return [];

    return (meals as List)
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> searchMeals(String query) =>
      _getMeals('search.php?s=${Uri.encodeQueryComponent(query)}');

  Future<List<Meal>> getMealsByCategory(String category) =>
      _getMeals('filter.php?c=${Uri.encodeQueryComponent(category)}');

  Future<Meal> getMealById(String id) async {
    final meals = await _getMeals('lookup.php?i=$id');
    if (meals.isEmpty) throw Exception('Meal not found');
    return meals.first;
  }
}
