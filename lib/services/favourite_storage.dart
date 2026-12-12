import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {
  static const String favoritesKey = 'favorite_meals';

  // Get all favorite meal IDs
  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList(favoritesKey) ?? [];
  }

  // Check whether a meal is already a favorite
  static Future<bool> isFavorite(String mealId) async {
    final favorites = await getFavorites();

    return favorites.contains(mealId);
  }

  // Add or remove a favorite meal
  static Future<void> toggleFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = prefs.getStringList(favoritesKey) ?? [];

    if (favorites.contains(mealId)) {
      favorites.remove(mealId);
    } else {
      favorites.add(mealId);
    }
    final uniqueFavorites = favorites.toSet().toList();


    await prefs.setStringList(favoritesKey, uniqueFavorites);
  }

  // Remove a favorite meal
  static Future<void> removeFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = prefs.getStringList(favoritesKey) ?? [];

    favorites.remove(mealId);

    await prefs.setStringList(favoritesKey, favorites);
  }
}