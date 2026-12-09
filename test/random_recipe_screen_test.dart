import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/screens/home_screen.dart';
import 'package:recipe_explorer/screens/random_recipe_screen.dart';
import 'package:recipe_explorer/screens/meal_detail_screen.dart';
import 'package:recipe_explorer/services/favorites_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // First sample recipe
  final firstMeal = Meal.fromJson({
    'idMeal': '52771',
    'strMeal': 'Chicken Curry',
    'strMealThumb': 'https://example.com/chicken.jpg',
    'strCategory': 'Chicken',
    'strArea': 'Indian',
    'strInstructions': 'Cook chicken with spices.',
    'strIngredient1': 'Chicken',
    'strMeasure1': '500 g',
  });

  // Second sample recipe
  final secondMeal = Meal.fromJson({
    'idMeal': '52772',
    'strMeal': 'Beef Steak',
    'strMealThumb': 'https://example.com/beef.jpg',
    'strCategory': 'Beef',
    'strArea': 'American',
    'strInstructions': 'Grill the beef.',
    'strIngredient1': 'Beef',
    'strMeasure1': '300 g',
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // Test 1: Loading indicator
  testWidgets('Displays loading indicator', (tester) async {
    final completer = Completer<Meal>();

    await tester.pumpWidget(
      MaterialApp(
        home: RandomRecipeScreen(randomLoader: () => completer.future),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(firstMeal);

    await tester.pumpAndSettle();

    expect(find.text('Chicken Curry'), findsOneWidget);
  });

  // Test 2: Display random recipe
  testWidgets('Displays random recipe successfully', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RandomRecipeScreen(randomLoader: () async => firstMeal),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Surprise Me'), findsOneWidget);
    expect(find.text('Chicken Curry'), findsOneWidget);
    expect(find.text('Chicken'), findsOneWidget);
    expect(find.text('Indian'), findsOneWidget);
    expect(find.text('View Full Recipe'), findsOneWidget);
  });

  // Test 3: Generate another recipe
  testWidgets('Generates another random recipe', (tester) async {
    int requestCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: RandomRecipeScreen(
          randomLoader: () async {
            requestCount++;

            return requestCount == 1 ? firstMeal : secondMeal;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Chicken Curry'), findsOneWidget);

    await tester.ensureVisible(find.text('Surprise Me Again'));

    await tester.tap(find.text('Surprise Me Again'));

    await tester.pumpAndSettle();

    expect(find.text('Beef Steak'), findsOneWidget);
    expect(find.text('Chicken Curry'), findsNothing);
    expect(requestCount, 2);
  });

  // Test 4: API error handling
  testWidgets('Displays error message and retry button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RandomRecipeScreen(
          randomLoader: () async {
            throw Exception('Network error');
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Failed to load random recipe'), findsOneWidget);

    expect(find.text('Retry'), findsOneWidget);
  });

  // Test 5: Retry after failure
  testWidgets('Retry successfully loads a recipe', (tester) async {
    int requestCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: RandomRecipeScreen(
          randomLoader: () async {
            requestCount++;

            if (requestCount == 1) {
              throw Exception('Network error');
            }

            return firstMeal;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Retry'));

    await tester.pumpAndSettle();

    expect(find.text('Chicken Curry'), findsOneWidget);

    expect(find.text('Failed to load random recipe'), findsNothing);

    expect(requestCount, 2);
  });

  // Test 6: Open full recipe details
  testWidgets('Opens full recipe details', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RandomRecipeScreen(randomLoader: () async => firstMeal),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('View Full Recipe'));

    await tester.tap(find.text('View Full Recipe'));

    await tester.pumpAndSettle();

    expect(find.byType(MealDetailScreen), findsOneWidget);

    expect(find.text('Recipe Details'), findsOneWidget);
    expect(find.text('Chicken Curry'), findsOneWidget);
  });

  // Test 7: Save random recipe to favorites
  testWidgets('Random recipe can be saved to favorites', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RandomRecipeScreen(randomLoader: () async => firstMeal),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('View Full Recipe'));

    await tester.tap(find.text('View Full Recipe'));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add to favorites'));

    await tester.pumpAndSettle();

    expect(await FavoritesStorage.isFavorite(firstMeal.id), isTrue);

    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
  });

  // Test 8: Home screen shuffle button
  testWidgets('Home screen displays random recipe button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(categoryLoader: () async => [])),
    );

    await tester.pumpAndSettle();

    expect(find.byTooltip('Surprise Me'), findsOneWidget);

    expect(find.byIcon(Icons.shuffle), findsOneWidget);
  });
}
