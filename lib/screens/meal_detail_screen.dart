import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import '../services/meal_api_service.dart';
import '../widgets/error_message.dart';

class MealDetailScreen extends StatefulWidget {
  // Ако mealId е null, се прикажува рандом рецепт
  final String? mealId;

  const MealDetailScreen({super.key, this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _api = MealApiService();
  late Future<MealDetail> _meal;

  @override
  void initState() {
    super.initState();
    _meal = _load();
  }

  Future<MealDetail> _load() {
    final id = widget.mealId;
    return id == null ? _api.getRandomMeal() : _api.getMealById(id);
  }

  void _retry() {
    setState(() {
      _meal = _load();
    });
  }

  Future<void> _openYoutube(String url) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Линкот не може да се отвори.')),
      );
    }
  }

  Widget _buildMeal(MealDetail meal) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.network(
            meal.imageUrl,
            height: 280,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox(
              height: 280,
              child: Icon(Icons.broken_image, size: 48),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.name, style: textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text('${meal.category} • ${meal.area}'),
                const SizedBox(height: 24),
                Text('Состојки', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                for (final ingredient in meal.ingredients)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(ingredient.name)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            ingredient.measure,
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                Text('Инструкции', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(meal.instructions, style: textTheme.bodyMedium),
                if (meal.youtubeUrl.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _openYoutube(meal.youtubeUrl),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Гледај на YouTube'),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealId == null ? 'Рандом рецепт' : 'Рецепт'),
      ),
      body: FutureBuilder<MealDetail>(
        future: _meal,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorMessage(onRetry: _retry);
          }
          return _buildMeal(snapshot.data!);
        },
      ),
    );
  }
}