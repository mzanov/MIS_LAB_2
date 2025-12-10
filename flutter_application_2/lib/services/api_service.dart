import 'dart:convert';

import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String _base = 'https://www.themealdb.com/api/json/v1/1';

  static Future<List<Category>> fetchCategories() async {
    final uri = Uri.parse('$_base/categories.php');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(res.body);
      final List data = body['categories'] ?? [];
      return data.map((e) => Category.fromJson(e)).toList();
    }
    throw Exception('Failed to load categories');
  }

  static Future<List<Meal>> fetchMealsByCategory(String category) async {
    final uri = Uri.parse(
      '$_base/filter.php?c=${Uri.encodeComponent(category)}',
    );
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(res.body);
      final List data = body['meals'] ?? [];
      return data.map((e) => Meal.fromJson(e)).toList();
    }
    throw Exception('Failed to load meals for category');
  }

  static Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$_base/search.php?s=${Uri.encodeComponent(query)}');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(res.body);
      final List? data = body['meals'];
      if (data == null) return [];
      return data.map((e) => Meal.fromJson(e)).toList();
    }
    throw Exception('Failed to search meals');
  }

  static Future<MealDetail?> lookupMeal(String id) async {
    final uri = Uri.parse('$_base/lookup.php?i=${Uri.encodeComponent(id)}');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(res.body);
      final List? data = body['meals'];
      if (data == null || data.isEmpty) return null;
      return MealDetail.fromJson(data.first);
    }
    throw Exception('Failed to lookup meal');
  }

  static Future<MealDetail?> fetchMealById(String id) async {
    return lookupMeal(id);
  }

  static Future<MealDetail?> fetchRandomMeal() async {
    final uri = Uri.parse('$_base/random.php');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(res.body);
      final List? data = body['meals'];
      if (data == null || data.isEmpty) return null;
      return MealDetail.fromJson(data.first);
    }
    throw Exception('Failed to fetch random meal');
  }
}
