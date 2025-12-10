import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Meal> _favoriteMeals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() => _loading = true);

    try {
      final favorites = await FavoritesService.getFavorites();
      final meals = <Meal>[];

      for (final mealId in favorites) {
        final mealDetail = await ApiService.fetchMealById(mealId);
        if (mealDetail != null) {
          meals.add(
            Meal(id: mealId, name: mealDetail.name, thumb: mealDetail.thumb),
          );
        }
      }

      setState(() {
        _favoriteMeals = meals;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Грешка при вчитување на омилени: $e');
      setState(() => _loading = false);
    }
  }

  Future<void> _openMealDetail(Meal meal) async {
    final mealDetail = await ApiService.fetchMealById(meal.id);
    if (mealDetail != null) {
      if (!mounted) return;
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => MealDetailScreen(mealDetail: mealDetail),
        ),
      );

      if (result == true) {
        _loadFavorites();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Омилени јаџа'), elevation: 0),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favoriteMeals.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Немаш омилени јаџа',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Додај јаџа за да ги видиш тука',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _favoriteMeals.length,
              itemBuilder: (context, index) {
                final meal = _favoriteMeals[index];
                return MealCard(meal: meal, onTap: () => _openMealDetail(meal));
              },
            ),
    );
  }
}
