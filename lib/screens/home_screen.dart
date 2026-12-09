import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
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

  // Load categories from API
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

  // Navigate to another screen
  void openScreen(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Explorer'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search Recipes',
            onPressed: () => openScreen(const SearchScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'My Favorites',
            onPressed: () => openScreen(const FavoritesScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Surprise Me',
            onPressed: () => openScreen(const RandomRecipeScreen()),
          ),
        ],
      ),
      body: SafeArea(child: buildBody()),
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

    // Empty state
    if (categories.isEmpty) {
      return const Center(child: Text('No categories found'));
    }

    // Main home screen
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Explore Recipes',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          const Text(
            'Choose your favorite food category',
            style: TextStyle(color: AppTheme.textSecondary),
          ),

          const SizedBox(height: 16),

          // Random recipe button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => openScreen(const RandomRecipeScreen()),
              child: const Text('Surprise Me'),
            ),
          ),

          const SizedBox(height: 16),

          // Category grid
          Expanded(
            child: GridView.builder(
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
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () =>
                        openScreen(MealListScreen(category: category.name)),
                    child: Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Image.network(
                              category.thumbnail,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.restaurant, size: 50);
                              },
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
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
      ),
    );
  }
}
