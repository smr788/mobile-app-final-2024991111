import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // Send HTTP request and decode JSON
  static Future<Map<String, dynamic>> _get(
    String endpoint, {
    Map<String, String>? params,
  }) async {
    final uri = Uri.parse('$baseUrl/$endpoint')
        .replace(queryParameters: params);

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body)
          as Map<String, dynamic>;
    }

    throw Exception(
      'Failed to load data: ${response.statusCode}',
    );
  }

  // Get all food categories
  static Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');

    final List categories = data['categories'] ?? [];

    return categories
        .map((json) => Category.fromJson(json))
        .toList();
  }

  // Get meals by category
  static Future<List<Meal>> getMealsByCategory(
    String category,
  ) async {
    final data = await _get(
      'filter.php',
      params: {'c': category},
    );

    final List meals = data['meals'] ?? [];

    return meals
        .map((json) => Meal.fromJson(json))
        .toList();
  }

  // Search meals by name
  static Future<List<Meal>> searchMeals(
    String query,
  ) async {
    final data = await _get(
      'search.php',
      params: {'s': query},
    );

    final List meals = data['meals'] ?? [];

    return meals
        .map((json) => Meal.fromJson(json))
        .toList();
  }

  // Get complete recipe details
  static Future<Meal> getMealDetails(String id) async {
    final data = await _get(
      'lookup.php',
      params: {'i': id},
    );

    final List meals = data['meals'] ?? [];

    if (meals.isEmpty) {
      throw Exception('Meal not found');
    }

    return Meal.fromJson(meals.first);
  }

  // Get a random recipe
  static Future<Meal> getRandomMeal() async {
    final data = await _get('random.php');

    final List meals = data['meals'] ?? [];

    if (meals.isEmpty) {
      throw Exception('No meal found');
    }

    return Meal.fromJson(meals.first);
  }
}