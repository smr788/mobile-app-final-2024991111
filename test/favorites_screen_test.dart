import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/screens/favorites_screen.dart';
import 'package:recipe_explorer/screens/meal_detail_screen.dart';
import 'package:recipe_explorer/screens/home_screen.dart';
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
    'strIngredient1': 'Chicken',
    'strMeasure1': '500 g',
  });

  // Reset storage before each test
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // Test 1: Empty favorites screen
  testWidgets('Displays empty favorites screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FavoritesScreen()));

    await tester.pumpAndSettle();

    expect(find.text('My Favorites'), findsOneWidget);

    expect(find.text('No favorite recipes yet'), findsOneWidget);
  });

  // Test 2: Display saved recipes
  testWidgets('Displays saved favorite recipes', (tester) async {
    await FavoritesStorage.addFavorite(sampleMeal);

    await tester.pumpWidget(const MaterialApp(home: FavoritesScreen()));

    await tester.pumpAndSettle();

    expect(find.text('Chicken Curry'), findsOneWidget);

    expect(find.text('1 saved recipes'), findsOneWidget);
  });

  // Test 3: Add favorite using heart button
  testWidgets('Heart button adds recipe to favorites', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: sampleMeal.id,
          mealLoader: (_) async => sampleMeal,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byTooltip('Add to favorites'), findsOneWidget);

    await tester.tap(find.byTooltip('Add to favorites'));

    await tester.pumpAndSettle();

    expect(find.byTooltip('Remove from favorites'), findsOneWidget);

    expect(await FavoritesStorage.isFavorite(sampleMeal.id), isTrue);
  });

  // Test 4: Remove favorite using heart button
  testWidgets('Heart button removes saved recipe', (tester) async {
    await FavoritesStorage.addFavorite(sampleMeal);

    await tester.pumpWidget(
      MaterialApp(
        home: MealDetailScreen(
          mealId: sampleMeal.id,
          mealLoader: (_) async => sampleMeal,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove from favorites'));

    await tester.pumpAndSettle();

    expect(find.byTooltip('Add to favorites'), findsOneWidget);

    expect(await FavoritesStorage.isFavorite(sampleMeal.id), isFalse);
  });

  // Test 5: Home screen navigation
  testWidgets('Home screen opens favorites screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(categoryLoader: () async => [])),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('My Favorites'));

    await tester.pumpAndSettle();

    expect(find.byType(FavoritesScreen), findsOneWidget);

    expect(find.text('No favorite recipes yet'), findsOneWidget);
  });

  // Test 6: Refresh favorites after removal
  testWidgets('Favorites screen refreshes after removing recipe', (
    tester,
  ) async {
    await FavoritesStorage.addFavorite(sampleMeal);

    await tester.pumpWidget(const MaterialApp(home: FavoritesScreen()));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Chicken Curry'));

    await tester.pumpAndSettle();

    expect(find.text('Recipe Details'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from favorites'));

    await tester.pumpAndSettle();

    await tester.pageBack();

    await tester.pumpAndSettle();

    expect(find.text('No favorite recipes yet'), findsOneWidget);
  });
}
