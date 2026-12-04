
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';

void main() {
  // Test category JSON conversion
  test('Category model parses JSON correctly', () {
    final category = Category.fromJson({
      'idCategory': '1',
      'strCategory': 'Seafood',
      'strCategoryThumb': 'image.jpg',
      'strCategoryDescription': 'Seafood recipes',
    });

    expect(category.id, '1');
    expect(category.name, 'Seafood');
    expect(category.thumbnail, 'image.jpg');
  });

  // Test meal JSON conversion
  test('Meal model parses JSON correctly', () {
    final meal = Meal.fromJson({
      'idMeal': '101',
      'strMeal': 'Chicken Curry',
      'strCategory': 'Chicken',
      'strIngredient1': 'Chicken',
      'strMeasure1': '500g',
      'strIngredient2': 'Onion',
      'strMeasure2': '2 pieces',
      'strIngredient3': '',
    });

    expect(meal.id, '101');
    expect(meal.name, 'Chicken Curry');
    expect(meal.ingredients.length, 2);
    expect(meal.ingredients[0], 'Chicken');
    expect(meal.measures[0], '500g');
  });
}
