import 'package:flutter/material.dart';

import '../models/meal_category.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/error_message.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealApiService _api = MealApiService();
  late Future<List<MealCategory>> _categories;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categories = _api.getCategories();
  }

  void _retry() {
    setState(() {
      _categories = _api.getCategories();
    });
  }

  void _openRandomMeal() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MealDetailScreen()),
    );
  }

  void _openCategory(MealCategory category) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MealsScreen(category: category.name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Рандом рецепт',
            onPressed: _openRandomMeal,
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај категорија',
            onChanged: (value) {
              setState(() {
                _query = value.trim().toLowerCase();
              });
            },
          ),
          Expanded(
            child: FutureBuilder<List<MealCategory>>(
              future: _categories,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorMessage(onRetry: _retry);
                }

                final categories = snapshot.data!
                    .where((c) => c.name.toLowerCase().contains(_query))
                    .toList();

                if (categories.isEmpty) {
                  return const Center(child: Text('Нема такви категории.'));
                }

                return ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (_, index) => CategoryCard(
                    category: categories[index],
                    onTap: () => _openCategory(categories[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}