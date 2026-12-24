import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';
import '../models/meal_category.dart';
import '../models/meal_detail.dart';

class MealApiService {
  static const String _host = 'www.themealdb.com';
  static const String _basePath = '/api/json/v1/1';

  Future<List<Map<String, dynamic>>> _getList(
      String endpoint,
      String key, [
        Map<String, String>? params,
      ]) async {
    final uri = Uri.https(_host, '$_basePath/$endpoint', params);
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Грешка од серверот: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data[key];

    // Кога нема резултати, API-то враќа null наместо празна листа
    if (list is! List) return [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<List<MealCategory>> getCategories() async {
    final list = await _getList('categories.php', 'categories');
    return list.map(MealCategory.fromJson).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final list = await _getList('filter.php', 'meals', {'c': category});
    return list.map(Meal.fromJson).toList();
  }

  // search.php пребарува низ сите категории, па резултатот го филтрираме
  Future<List<Meal>> searchMeals(String query, String category) async {
    final list = await _getList('search.php', 'meals', {'s': query});
    return list
        .where((json) => json['strCategory'] == category)
        .map(Meal.fromJson)
        .toList();
  }

  Future<MealDetail> getMealById(String id) async {
    final list = await _getList('lookup.php', 'meals', {'i': id});
    if (list.isEmpty) throw Exception('Рецептот не е пронајден');
    return MealDetail.fromJson(list.first);
  }

  Future<MealDetail> getRandomMeal() async {
    final list = await _getList('random.php', 'meals');
    if (list.isEmpty) throw Exception('Рецептот не е пронајден');
    return MealDetail.fromJson(list.first);
  }
}