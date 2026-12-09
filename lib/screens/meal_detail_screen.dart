import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final Future<Meal> Function(String)? mealLoader;

  const MealDetailScreen({super.key, required this.mealId, this.mealLoader});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  Meal? meal;

  bool isLoading = true;
  bool isFavorite = false;
  bool favoriteReady = false;
  bool isSavingFavorite = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadMeal();
    loadFavoriteStatus();
  }

  // Fetch recipe details
  Future<void> loadMeal() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await (widget.mealLoader ?? MealApi.getMealDetails)(
        widget.mealId,
      );

      if (!mounted) return;

      setState(() {
        meal = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load recipe details';
        isLoading = false;
      });
    }
  }

  // Check saved favorite status
  Future<void> loadFavoriteStatus() async {
    try {
      final saved = await FavoritesStorage.isFavorite(widget.mealId);

      if (!mounted) return;

      setState(() {
        isFavorite = saved;
        favoriteReady = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        favoriteReady = false;
      });
    }
  }

  // Add or remove favorite recipe
  Future<void> toggleFavorite() async {
    final recipe = meal;

    if (recipe == null || isSavingFavorite) return;

    setState(() {
      isSavingFavorite = true;
    });

    try {
      final saved = await FavoritesStorage.toggleFavorite(recipe);

      if (!mounted) return;

      setState(() {
        isFavorite = saved;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              saved ? 'Added to favorites' : 'Removed from favorites',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update favorites')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSavingFavorite = false;
        });
      }
    }
  }

  // Open YouTube tutorial
  Future<void> openYoutube(String url) async {
    final uri = Uri.tryParse(url);

    try {
      if (uri == null ||
          uri.scheme != 'https' ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Unable to open video');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open YouTube video')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,

        // Favorite button
        actions: [
          if (meal != null && !isLoading)
            IconButton(
              onPressed: isSavingFavorite
                  ? null
                  : favoriteReady
                  ? toggleFavorite
                  : loadFavoriteStatus,

              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),

              tooltip: !favoriteReady
                  ? 'Reload favorite status'
                  : isFavorite
                  ? 'Remove from favorites'
                  : 'Add to favorites',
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
            Text(errorMessage!),

            const SizedBox(height: 12),

            ElevatedButton(onPressed: loadMeal, child: const Text('Retry')),
          ],
        ),
      );
    }

    // Empty state
    if (meal == null) {
      return const Center(child: Text('Recipe not found'));
    }

    final recipe = meal!;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recipe image
          Image.network(
            recipe.thumbnail,
            width: double.infinity,
            height: 280,
            fit: BoxFit.cover,

            errorBuilder: (context, error, stackTrace) {
              return const SizedBox(
                height: 280,
                child: Center(child: Icon(Icons.restaurant, size: 80)),
              );
            },
          ),

          Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Recipe name
                Text(
                  recipe.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // Category and country
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(
                        Icons.restaurant_menu,
                        color: Colors.deepOrange,
                      ),
                      label: Text(recipe.category),
                    ),

                    Chip(
                      avatar: const Icon(
                        Icons.public,
                        color: Colors.deepOrange,
                      ),
                      label: Text(recipe.area),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(),

                // Ingredients
                const Text(
                  'Ingredients',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                if (recipe.ingredients.isEmpty)
                  const Text('No ingredients available'),

                ...List.generate(recipe.ingredients.length, (index) {
                  return Card(
                    elevation: 0,
                    color: Colors.orange.shade50,

                    child: ListTile(
                      leading: const Icon(
                        Icons.check_circle_outline,
                        color: Colors.deepOrange,
                      ),

                      title: Text(recipe.ingredients[index]),

                      trailing: Text(
                        index < recipe.measures.length
                            ? recipe.measures[index]
                            : '',

                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 20),
                const Divider(),

                // Cooking instructions
                const Text(
                  'Cooking Instructions',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Text(
                  recipe.instructions.isEmpty
                      ? 'No instructions available'
                      : recipe.instructions,

                  style: const TextStyle(fontSize: 16, height: 1.6),
                ),

                const SizedBox(height: 24),

                // YouTube tutorial
                if (recipe.youtube.trim().isNotEmpty)
                  SizedBox(
                    width: double.infinity,

                    child: ElevatedButton.icon(
                      onPressed: () => openYoutube(recipe.youtube),

                      icon: const Icon(Icons.play_circle_fill),

                      label: const Text('Watch Cooking Tutorial'),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
