import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/screens/search_screen.dart';

void main() {
  // Sample recipe data
  final sampleMeal = Meal.fromJson({
    'idMeal': '52771',
    'strMeal': 'Chicken Curry',
    'strMealThumb': 'https://example.com/chicken.png',
    'strCategory': 'Chicken',
    'strArea': 'Indian',
  });

  // Test 1: Initial search screen
  testWidgets('Displays initial search screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: SearchScreen(searchLoader: (query) async => [])),
    );

    expect(find.text('Search Recipes'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    expect(find.text('Search for your favorite recipes'), findsOneWidget);
  });

  // Test 2: Successful search
  testWidgets('Displays matching recipes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(searchLoader: (query) async => [sampleMeal]),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Chicken');

    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpAndSettle();

    expect(find.text('Chicken Curry'), findsOneWidget);
    expect(find.text('1 recipes found'), findsOneWidget);
  });

  // Test 3: Empty search results
  testWidgets('Displays empty search results', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: SearchScreen(searchLoader: (query) async => [])),
    );

    await tester.enterText(find.byType(TextField), 'xyz123');

    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpAndSettle();

    expect(find.text('No recipes found'), findsOneWidget);
  });

  // Test 4: API error handling
  testWidgets('Displays search error and retry button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          searchLoader: (query) async {
            throw Exception('Network error');
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Chicken');

    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpAndSettle();

    expect(find.text('Failed to search recipes'), findsOneWidget);

    expect(find.text('Retry'), findsOneWidget);
  });

  // Test 5: Clear search field
  testWidgets('Clears search and results', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(searchLoader: (query) async => [sampleMeal]),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Chicken');

    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear search'));

    await tester.pumpAndSettle();

    expect(find.text('Chicken Curry'), findsNothing);

    expect(find.text('Search for your favorite recipes'), findsOneWidget);
  });

  // Test 6: Verify search debounce
  testWidgets('Debounces search requests', (tester) async {
    final queries = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          searchLoader: (query) async {
            queries.add(query);
            return [sampleMeal];
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Chi');

    await tester.pump(const Duration(milliseconds: 200));

    await tester.enterText(find.byType(TextField), 'Chicken');

    await tester.pump(const Duration(milliseconds: 499));

    expect(queries, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));

    await tester.pumpAndSettle();

    expect(queries, ['Chicken']);
  });

  // Test 7: Ignore outdated API responses
  testWidgets('Ignores outdated search results', (tester) async {
    final firstRequest = Completer<List<Meal>>();
    final secondRequest = Completer<List<Meal>>();

    await tester.pumpWidget(
      MaterialApp(
        home: SearchScreen(
          searchLoader: (query) {
            return query == 'Chicken'
                ? firstRequest.future
                : secondRequest.future;
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Chicken');

    await tester.pump(const Duration(milliseconds: 500));

    await tester.enterText(find.byType(TextField), 'Beef');

    await tester.pump(const Duration(milliseconds: 500));

    secondRequest.complete([]);

    await tester.pumpAndSettle();

    firstRequest.complete([sampleMeal]);

    await tester.pumpAndSettle();

    expect(find.text('Chicken Curry'), findsNothing);
    expect(find.text('No recipes found'), findsOneWidget);
  });
}
