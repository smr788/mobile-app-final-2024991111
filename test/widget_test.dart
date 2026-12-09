import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/screens/home_screen.dart';

void main() {
  // Test successful category loading
  testWidgets('Home screen displays food categories', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          categoryLoader: () async => [
            Category.fromJson({
              'idCategory': '1',
              'strCategory': 'Beef',
              'strCategoryThumb': 'https://example.com/beef.png',
              'strCategoryDescription': 'Beef recipes',
            }),
          ],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Recipe Explorer'), findsOneWidget);
    expect(find.text('Explore Recipes'), findsOneWidget);
    expect(find.text('Beef'), findsOneWidget);
  });

  // Test empty category response
  testWidgets('Home screen displays empty message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(categoryLoader: () async => [])),
    );

    await tester.pumpAndSettle();

    expect(find.text('No categories found'), findsOneWidget);
  });

  // Test API failure
  testWidgets('Home screen displays error and retry button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          categoryLoader: () async {
            throw Exception('Network error');
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Failed to load categories'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
