import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/screens/meal_detail_screen.dart';

void main() {
  // Sample recipe data
  final sampleMeal = Meal.fromJson({
    'idMeal': '52771',
    'strMeal': 'Beef Steak',
    'strMealThumb': 'https://example.com/beef.png',
    'strCategory': 'Beef',
    'strArea': 'American',
    'strInstructions': 'Season the beef and cook in a pan.',
    'strYoutube': 'https://www.youtube.com/watch?v=example',
    'strIngredient1': 'Beef',
    'strMeasure1': '500g',
    'strIngredient2': 'Salt',
    'strMeasure2': '1 tsp',
  });

  // Test 1: Display recipe details
  testWidgets('Displays recipe details successfully', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52771',
          mealLoader: (id) async => sampleMeal,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Recipe Details'), findsOneWidget);
    expect(find.text('Beef Steak'), findsOneWidget);
    expect(find.text('American'), findsOneWidget);
  });

  // Test 2: Display ingredients and measurements
  testWidgets('Displays ingredients and measurements', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52771',
          mealLoader: (id) async => sampleMeal,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('500g'), findsOneWidget);
    expect(find.text('Salt'), findsOneWidget);
    expect(find.text('1 tsp'), findsOneWidget);
  });

  // Test 3: Display cooking instructions
  testWidgets('Displays cooking instructions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52771',
          mealLoader: (id) async => sampleMeal,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Cooking Instructions'));

    await tester.pumpAndSettle();

    expect(find.text('Cooking Instructions'), findsOneWidget);

    expect(find.text('Season the beef and cook in a pan.'), findsOneWidget);
  });

  // Test 4: Display YouTube tutorial button
  testWidgets('Displays YouTube tutorial button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52771',
          mealLoader: (id) async => sampleMeal,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Watch Cooking Tutorial'));

    await tester.pumpAndSettle();

    expect(find.text('Watch Cooking Tutorial'), findsOneWidget);
  });

  // Test 5: Handle API errors
  testWidgets('Displays error and retry button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52771',
          mealLoader: (id) async {
            throw Exception('Network error');
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Failed to load recipe details'), findsOneWidget);

    expect(find.text('Retry'), findsOneWidget);
  });

  // Test 6: Verify correct meal ID
  testWidgets('Loads the correct meal ID', (tester) async {
    String? requestedId;

    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: '52771',
          mealLoader: (id) async {
            requestedId = id;
            return sampleMeal;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(requestedId, '52771');
  });
}
