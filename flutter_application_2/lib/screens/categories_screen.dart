import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_card.dart';
import 'meals_screen.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Category> _categories = [];
  List<Category> _filtered = [];
  bool _loading = true;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _load();
    _checkNotificationsStatus();
  }

  Future<void> _checkNotificationsStatus() async {
    final enabled = await NotificationService.areNotificationsEnabled();
    setState(() => _notificationsEnabled = enabled);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final cats = await ApiService.fetchCategories();
    setState(() {
      _categories = cats;
      _filtered = cats;
      _loading = false;
    });
  }

  void _search(String q) {
    final s = q.toLowerCase();
    setState(() {
      _filtered = _categories
          .where(
            (c) =>
                c.name.toLowerCase().contains(s) ||
                c.description.toLowerCase().contains(s),
          )
          .toList();
    });
  }

  Future<void> _openRandom() async {
    final meal = await ApiService.fetchRandomMeal();
    if (meal != null) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => MealDetailScreen(mealDetail: meal)),
      );
    }
  }

  Future<void> _toggleNotifications() async {
    if (_notificationsEnabled) {
      await NotificationService.disableNotifications();
    } else {
      await NotificationService.enableNotifications();
    }
    setState(() => _notificationsEnabled = !_notificationsEnabled);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _notificationsEnabled
              ? 'Нотификациите се вклучени'
              : 'Нотификациите се исклучени',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
            icon: const Icon(Icons.favorite),
            tooltip: 'Омилени јаџа',
          ),
          IconButton(
            onPressed: _toggleNotifications,
            icon: Icon(
              _notificationsEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_off,
            ),
            tooltip: _notificationsEnabled
                ? 'Исклучи нотификации'
                : 'Вклучи нотификации',
          ),
          IconButton(
            onPressed: _openRandom,
            icon: const Icon(Icons.casino),
            tooltip: 'Насумичен рецепт',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Пребарувај категории',
                    ),
                    onChanged: _search,
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (context, index) {
                        final cat = _filtered[index];
                        return CategoryCard(
                          category: cat,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => MealsScreen(category: cat.name),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
