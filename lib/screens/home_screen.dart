import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_api.dart';
import 'meal_list_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';
import 'random_recipe_screen.dart';

class HomeScreen extends StatefulWidget {
  final Future<List<Category>> Function()? categoryLoader;

  const HomeScreen({super.key, this.categoryLoader});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Category> categories = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  // Fetch categories
  Future<void> loadCategories() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await (widget.categoryLoader ?? MealApi.getCategories)();

      if (!mounted) return;

      setState(() {
        categories = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load categories';
        isLoading = false;
      });
    }
  }

  // Open selected category
  void openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealListScreen(category: category.name),
      ),
    );
  }

  // Open search screen
  void openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchScreen()),
    );
  }

  // Open favorites screen
  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
  }

  // Open random recipe screen
  void openRandomRecipe() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RandomRecipeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Explorer'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,

        actions: [
          // Search button
          IconButton(
            onPressed: openSearch,
            icon: const Icon(Icons.search),
            tooltip: 'Search Recipes',
          ),

          // Favorites button
          IconButton(
            onPressed: openFavorites,
            icon: const Icon(Icons.favorite),
            tooltip: 'My Favorites',
          ),

          // Random recipe button
          IconButton(
            onPressed: openRandomRecipe,
            icon: const Icon(Icons.shuffle),
            tooltip: 'Surprise Me',
          ),
        ],
      ),

      body: buildBody(),
    );
  }

  Widget buildBody() {
    // Loading indicator
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error state
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(errorMessage!),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: loadCategories,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Empty response
    if (categories.isEmpty) {
      return const Center(child: Text('No categories found'));
    }

    // Display categories
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(
            'Explore Recipes',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Choose your favorite food category',
            style: TextStyle(color: Colors.grey),
          ),
        ),

        const SizedBox(height: 12),

        // Surprise Me button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: openRandomRecipe,
              icon: const Icon(Icons.shuffle),
              label: const Text('Surprise Me'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Category grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: categories.length,

            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.1,
            ),

            itemBuilder: (context, index) {
              final category = categories[index];

              return Card(
                elevation: 3,
                clipBehavior: Clip.antiAlias,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),

                child: InkWell(
                  onTap: () => openCategory(category),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8),

                          child: Image.network(
                            category.thumbnail,
                            fit: BoxFit.contain,

                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.restaurant, size: 60);
                            },
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(10),

                        child: Text(
                          category.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
