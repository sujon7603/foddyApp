
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/meal.dart';
import '../models/category.dart';

class MealApi {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // Common API request method
  Future<Map<String, dynamic>> _getData(String endpoint) async {
    final url = Uri.parse('$baseUrl/$endpoint');

    try {
      final response = await http
          .get(url)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception(
          'Server error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response from server');
      }

      return data;
    } on http.ClientException {
      throw Exception('Network error. Please check your internet connection.');
    } on FormatException {
      throw Exception('Invalid data received from server.');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Request timed out. Please try again.');
      }

      rethrow;
    }
  }

  // 1. Get all food categories
  Future<List<Category>> fetchCategories() async {
    final data = await _getData('categories.php');

    final List categoriesJson = data['categories'] ?? [];

    return categoriesJson
        .map((json) => Category.fromJson(json))
        .toList();
  }

  // 2. Get meals by category
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final encodedCategory = Uri.encodeQueryComponent(category);

    final data = await _getData('filter.php?c=$encodedCategory');

    final List mealsJson = data['meals'] ?? [];

    return mealsJson
        .map((json) => Meal.fromJson(json))
        .toList();
  }

  // 3. Get meal details by ID
  Future<Meal?> fetchMealDetails(String id) async {
    final data = await _getData('lookup.php?i=$id');

    if (data['meals'] == null || data['meals'].isEmpty) {
      return null;
    }

    return Meal.fromJson(data['meals'][0]);
  }

  // 4. Search meals by name
  Future<List<Meal>> searchMeals(String query) async {
    final encodedQuery = Uri.encodeQueryComponent(query);

    final data = await _getData('search.php?s=$encodedQuery');

    if (data['meals'] == null) {
      return [];
    }

    final List mealsJson = data['meals'];

    return mealsJson
        .map((json) => Meal.fromJson(json))
        .toList();
  }
}
