import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/services/favorites_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sampleMeal = Meal.fromJson({
    'idMeal': '52771',
    'strMeal': 'Chicken Curry',
    'strMealThumb': 'https://example.com/chicken.jpg',
    'strCategory': 'Chicken',
    'strArea': 'Indian',
    'strInstructions': 'Cook chicken with spices.',
    'strYoutube': 'https://www.youtube.com/watch?v=test',
    'strIngredient1': 'Chicken',
    'strMeasure1': '500 g',
    'strIngredient2': 'Salt',
    'strMeasure2': '1 tsp',
  });

  // Reset mock storage before each test
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // Test 1: Empty storage
  test('Favorites are initially empty', () async {
    final favorites = await FavoritesStorage.getFavorites();

    expect(favorites, isEmpty);
  });

  // Test 2: Save a recipe
  test('Add a favorite recipe', () async {
    await FavoritesStorage.addFavorite(sampleMeal);

    final favorites = await FavoritesStorage.getFavorites();

    expect(favorites.length, 1);
    expect(favorites.first.id, sampleMeal.id);
    expect(favorites.first.name, 'Chicken Curry');
  });

  // Test 3: Prevent duplicates
  test('Duplicate favorites are prevented', () async {
    await FavoritesStorage.addFavorite(sampleMeal);
    await FavoritesStorage.addFavorite(sampleMeal);

    final favorites = await FavoritesStorage.getFavorites();

    expect(favorites.length, 1);
  });

  // Test 4: Check favorite status
  test('Check whether a recipe is a favorite', () async {
    expect(await FavoritesStorage.isFavorite(sampleMeal.id), isFalse);

    await FavoritesStorage.addFavorite(sampleMeal);

    expect(await FavoritesStorage.isFavorite(sampleMeal.id), isTrue);
  });

  // Test 5: Remove a recipe
  test('Remove a favorite recipe', () async {
    await FavoritesStorage.addFavorite(sampleMeal);

    await FavoritesStorage.removeFavorite(sampleMeal.id);

    final favorites = await FavoritesStorage.getFavorites();

    expect(favorites, isEmpty);
  });

  // Test 6: Toggle favorite
  test('Toggle adds and removes a recipe', () async {
    final added = await FavoritesStorage.toggleFavorite(sampleMeal);

    expect(added, isTrue);

    final removed = await FavoritesStorage.toggleFavorite(sampleMeal);

    expect(removed, isFalse);

    expect(await FavoritesStorage.getFavorites(), isEmpty);
  });

  // Test 7: Preserve complete recipe data
  test('Saved recipe preserves all details', () async {
    await FavoritesStorage.addFavorite(sampleMeal);

    final favorites = await FavoritesStorage.getFavorites();

    final saved = favorites.first;

    expect(saved.id, sampleMeal.id);
    expect(saved.name, sampleMeal.name);
    expect(saved.thumbnail, sampleMeal.thumbnail);
    expect(saved.category, sampleMeal.category);
    expect(saved.area, sampleMeal.area);
    expect(saved.instructions, sampleMeal.instructions);
    expect(saved.youtube, sampleMeal.youtube);
    expect(saved.ingredients, sampleMeal.ingredients);
    expect(saved.measures, sampleMeal.measures);
  });

  // Test 8: Reload stored data
  test('Favorites remain available after storage reload', () async {
    await FavoritesStorage.addFavorite(sampleMeal);

    final prefs = await SharedPreferences.getInstance();

    await prefs.reload();

    final favorites = await FavoritesStorage.getFavorites();

    expect(favorites.length, 1);
    expect(favorites.first.id, sampleMeal.id);
  });
}
