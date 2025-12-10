import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorites';

  /// Добави јаџа во омилени
  static Future<void> addFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];

    if (!favorites.contains(mealId)) {
      favorites.add(mealId);
      await prefs.setStringList(_favoritesKey, favorites);
    }
  }

  /// Отстрани јаџа од омилени
  static Future<void> removeFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];

    favorites.remove(mealId);
    await prefs.setStringList(_favoritesKey, favorites);
  }

  /// Провери дали јаџа е омилена
  static Future<bool> isFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    return favorites.contains(mealId);
  }

  /// Добија список од сите омилени јаџа
  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  /// Отстрани сите омилени јаџа
  static Future<void> clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favoritesKey);
  }
}
