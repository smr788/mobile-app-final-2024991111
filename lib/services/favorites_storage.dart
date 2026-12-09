import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage {
  static const String storageKey = 'favorite_recipes';

  // Retrieve all saved recipes
  static Future<List<Meal>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final savedRecipes = prefs.getStringList(storageKey) ?? [];

    return savedRecipes.map((item) {
      return Meal.fromJson(jsonDecode(item) as Map<String, dynamic>);
    }).toList();
  }

  // Check whether a recipe is saved
  static Future<bool> isFavorite(String mealId) async {
    final favorites = await getFavorites();

    return favorites.any((meal) => meal.id == mealId);
  }

  // Convert a Meal object into JSON
  static Map<String, dynamic> mealToJson(Meal meal) {
    final data = <String, dynamic>{
      'idMeal': meal.id,
      'strMeal': meal.name,
      'strMealThumb': meal.thumbnail,
      'strCategory': meal.category,
      'strArea': meal.area,
      'strInstructions': meal.instructions,
      'strYoutube': meal.youtube,
    };

    for (int i = 0; i < meal.ingredients.length; i++) {
      data['strIngredient${i + 1}'] = meal.ingredients[i];

      data['strMeasure${i + 1}'] = i < meal.measures.length
          ? meal.measures[i]
          : '';
    }

    return data;
  }

  // Save the updated favorites list
  static Future<void> saveFavorites(List<Meal> favorites) async {
    final prefs = await SharedPreferences.getInstance();

    final savedRecipes = favorites.map((meal) {
      return jsonEncode(mealToJson(meal));
    }).toList();

    final success = await prefs.setStringList(storageKey, savedRecipes);

    if (!success) {
      throw Exception('Unable to save favorites');
    }
  }

  // Add a recipe without creating duplicates
  static Future<void> addFavorite(Meal meal) async {
    final favorites = await getFavorites();

    if (!favorites.any((item) => item.id == meal.id)) {
      favorites.add(meal);

      await saveFavorites(favorites);
    }
  }

  // Remove a saved recipe
  static Future<void> removeFavorite(String mealId) async {
    final favorites = await getFavorites();

    favorites.removeWhere((meal) => meal.id == mealId);

    await saveFavorites(favorites);
  }

  // Add or remove a favorite
  static Future<bool> toggleFavorite(Meal meal) async {
    final favorites = await getFavorites();

    final exists = favorites.any((item) => item.id == meal.id);

    if (exists) {
      favorites.removeWhere((item) => item.id == meal.id);
    } else {
      favorites.add(meal);
    }

    await saveFavorites(favorites);

    return !exists;
  }
}
