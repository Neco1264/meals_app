import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/error_message.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';
import 'meal_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final MealApiService _api = MealApiService();

  List<Meal> _meals = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _query = '';
  Timer? _debounce;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _fetch() async {
    // Со _requestId се игнорира стар одговор што стигнал по понов
    final id = ++_requestId;
    try {
      final meals = _query.isEmpty
          ? await _api.getMealsByCategory(widget.category)
          : await _api.searchMeals(_query, widget.category);
      if (!mounted || id != _requestId) return;
      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _reload() {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    _fetch();
  }

  // Се чека 400ms по последната буква за да не се праќа барање за секоја буква
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _query = value.trim();
      _reload();
    });
  }

  void _openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id)),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return ErrorMessage(onRetry: _reload);
    }
    if (_meals.isEmpty) {
      return const Center(child: Text('Нема пронајдени јадења.'));
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: _meals.length,
      itemBuilder: (_, index) => MealCard(
        meal: _meals[index],
        onTap: () => _openMeal(_meals[index]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: Column(
        children: [
          SearchField(hint: 'Пребарај јадење', onChanged: _onSearchChanged),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }
}