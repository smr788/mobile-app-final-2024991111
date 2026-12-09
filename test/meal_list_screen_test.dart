import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/screens/meal_list_screen.dart';

void main() {
  // Sample recipe for testing
  final sampleMeal = Meal.fromJson({
    'idMeal': '52771',
    'strMeal': 'Beef Steak',
    'strMealThumb': 'https://example.com/beef.png',
    'strCategory': 'Beef',
  });

  // Test 1: Successful recipe loading
  testWidgets('Displays recipes successfully', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealListScreen(
          category: 'Beef',
          mealLoader: (category) async => [sampleMeal],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Beef Recipes'), findsOneWidget);
    expect(find.text('1 recipes found'), findsOneWidget);
    expect(find.text('Beef Steak'), findsOneWidget);
  });

  // Test 2: Empty recipe list
  testWidgets('Displays empty recipe message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealListScreen(
          category: 'Beef',
          mealLoader: (category) async => [],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No recipes found'), findsOneWidget);
  });

  // Test 3: API error handling
  testWidgets('Displays error and retry button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealListScreen(
          category: 'Beef',
          mealLoader: (category) async {
            throw Exception('Network error');
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Failed to load recipes'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  // Test 4: Correct category is passed to the loader
  testWidgets('Loads the selected category', (tester) async {
    String? selectedCategory;

    await tester.pumpWidget(
      MaterialApp(
        home: MealListScreen(
          category: 'Chicken',
          mealLoader: (category) async {
            selectedCategory = category;
            return [];
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(selectedCategory, 'Chicken');
    expect(find.text('Chicken Recipes'), findsOneWidget);
  });
}
