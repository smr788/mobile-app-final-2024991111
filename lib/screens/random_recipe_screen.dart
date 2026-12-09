import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import 'meal_detail_screen.dart';

class RandomRecipeScreen extends StatefulWidget {
  final Future<Meal> Function()? randomLoader;

  const RandomRecipeScreen({super.key, this.randomLoader});

  @override
  State<RandomRecipeScreen> createState() => _RandomRecipeScreenState();
}

class _RandomRecipeScreenState extends State<RandomRecipeScreen> {
  Meal? meal;
  bool isLoading = true;
  String? errorMessage;

  // Load a random recipe when the screen opens
  @override
  void initState() {
    super.initState();
    loadRandomRecipe();
  }

  // Fetch a random recipe from the API
  Future<void> loadRandomRecipe() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      meal = null;
    });

    try {
      final data = await (widget.randomLoader ?? MealApi.getRandomMeal)();

      if (!mounted) return;

      setState(() {
        meal = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load random recipe';
        isLoading = false;
      });
    }
  }

  // Open full recipe details
  void openRecipe() {
    final recipe = meal;

    if (recipe == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(
          mealId: recipe.id,
          mealLoader: (_) async => recipe,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Surprise Me'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadRandomRecipe,
            icon: const Icon(Icons.shuffle),
            tooltip: 'Generate Random Recipe',
          ),
        ],
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    // Loading state
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error state
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 70, color: Colors.grey),
            const SizedBox(height: 16),
            Text(errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadRandomRecipe,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final recipe = meal;

    if (recipe == null) {
      return const Center(child: Text('No recipe found'));
    }

    // Display random recipe
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),

          const Text(
            'What should I cook today?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          const Text(
            'Discover something delicious',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),

          const SizedBox(height: 24),

          // Recipe card
          Card(
            elevation: 4,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.network(
                  recipe.thumbnail,
                  height: 260,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 260,
                      child: Center(child: Icon(Icons.restaurant, size: 80)),
                    );
                  },
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Category and country
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          if (recipe.category.isNotEmpty)
                            Chip(
                              avatar: const Icon(
                                Icons.restaurant_menu,
                                color: Colors.deepOrange,
                              ),
                              label: Text(recipe.category),
                            ),

                          if (recipe.area.isNotEmpty)
                            Chip(
                              avatar: const Icon(
                                Icons.public,
                                color: Colors.deepOrange,
                              ),
                              label: Text(recipe.area),
                            ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Open full recipe
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: openRecipe,
                          icon: const Icon(Icons.menu_book),
                          label: const Text('View Full Recipe'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Generate another recipe
          OutlinedButton.icon(
            onPressed: loadRandomRecipe,
            icon: const Icon(Icons.shuffle),
            label: const Text('Surprise Me Again'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.deepOrange,
              side: const BorderSide(color: Colors.deepOrange),
              padding: const EdgeInsets.all(16),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
