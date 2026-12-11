import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' as foundation;

import '../models/meal.dart';
import '../models/category.dart';



class MealApi{
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // 1. Get all food categories
  Future<List<Category>> fetchCategories() async {
    final url = Uri.parse('$baseUrl/categories.php');

    final response = await http.get(url);

    if(response.statusCode != 200) {
      throw Exception('Failed to load categories');
    }

    final data = jsonDecode(response.body);

    final List categoriesJson = data['categories'];

    return categoriesJson .map((json) => Category.fromJson(json)).toList();
  }

  // 1. Get meals by categories
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final url = Uri.parse('$baseUrl/filter.php?c=$category');

    final response = await http
    .get(url)
    .timeout(const Duration(seconds: 10));

    if(response.statusCode != 200) {
      throw Exception('Failed to load meals');
    }

    final data = jsonDecode(response.body);

    final List mealsJson = data['meals'];

    return mealsJson.map((json) => Meal.fromJson(json)).toList();
  }

  // 3. Get meal details of one meal by id
  
  Future<Meal?> fetchMealDetails(String id) async {
    final url = Uri.parse('$baseUrl/lookup.php?i=$id');

    foundation.debugPrint('========== MEAL DETAILS DEBUG ==========');
    foundation.debugPrint('Meal ID: $id');
    foundation.debugPrint('Request URL: $url');

    try {
      final response = await http
      .get(url)
      .timeout(const Duration(seconds: 10));

      foundation.debugPrint('Status Code: ${response.statusCode}');
      foundation.debugPrint('Response Body: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'API request failed: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['meals'] == null || data['meals'].isEmpty) {
        return null;
      }

      return Meal.fromJson(data['meals'][0]);
    } catch (e) {
      foundation.debugPrint('MEAL DETAILS ERROR: $e');
      rethrow;
    }
  }


  // 4. Search meals by name
  Future<List<Meal>> searchMeals(String query) async {
    final url = Uri.parse('$baseUrl/search.php?s=${Uri.encodeQueryComponent(query)}',);

    final response = await http
    .get(url)
    .timeout(const Duration(seconds: 10));
    if(response.statusCode != 200) {
      throw Exception('Failed to search meals');
    }

    final data = jsonDecode(response.body);
    if(data['meals'] == null) {
      return [];
    }

    final List mealsJson = data['meals'];
    return mealsJson.map((json) => Meal.fromJson(json)).toList();
  }





}