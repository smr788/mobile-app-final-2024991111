import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/services/meal_api.dart';

void main() {
  // Test food categories
  test('Fetch food categories', () async {
    final categories = await MealApi.getCategories();

    expect(categories, isNotEmpty);
    expect(categories.first.name, isNotEmpty);
  });

  // Test meals by category
  test('Fetch chicken meals', () async {
    final meals =
        await MealApi.getMealsByCategory('Chicken');

    expect(meals, isNotEmpty);
  });

  // Test recipe search
  test('Search meals by name', () async {
    final meals = await MealApi.searchMeals('Chicken');

    expect(meals, isNotEmpty);
  });

  // Test recipe details
  test('Fetch meal details', () async {
    final meal = await MealApi.getMealDetails('52772');

    expect(meal.id, '52772');
    expect(meal.name, isNotEmpty);
    expect(meal.instructions, isNotEmpty);
  });

  // Test random recipe
  test('Fetch random meal', () async {
    final meal = await MealApi.getRandomMeal();

    expect(meal.id, isNotEmpty);
    expect(meal.name, isNotEmpty);
  });
}