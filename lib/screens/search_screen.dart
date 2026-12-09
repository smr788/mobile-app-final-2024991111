import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final Future<List<Meal>> Function(String)? searchLoader;

  const SearchScreen({super.key, this.searchLoader});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();

  Timer? debounce;

  List<Meal> meals = [];
  bool isLoading = false;
  String? errorMessage;
  String query = '';

  int requestId = 0;

  // Wait 500ms before sending an API request
  void onSearchChanged(String value) {
    debounce?.cancel();

    final currentRequest = ++requestId;

    setState(() {
      query = value.trim();
      errorMessage = null;
      meals = [];
      isLoading = query.isNotEmpty;
    });

    if (query.isEmpty) return;

    final searchQuery = query;

    debounce = Timer(
      const Duration(milliseconds: 500),
      () => searchMeals(searchQuery, currentRequest),
    );
  }

  // Search recipes using the API
  Future<void> searchMeals(String searchQuery, int currentRequest) async {
    try {
      final data = await (widget.searchLoader ?? MealApi.searchMeals)(
        searchQuery,
      );

      // Ignore outdated search results
      if (!mounted || currentRequest != requestId) return;

      setState(() {
        meals = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted || currentRequest != requestId) return;

      setState(() {
        errorMessage = 'Failed to search recipes';
        isLoading = false;
      });
    }
  }

  // Clear the search field
  void clearSearch() {
    searchController.clear();
    onSearchChanged('');
  }

  // Retry a failed search
  void retrySearch() {
    debounce?.cancel();

    final currentRequest = ++requestId;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    searchMeals(query, currentRequest);
  }

  // Open selected recipe
  void openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(mealId: meal.id),
      ),
    );
  }

  // Release resources
  @override
  void dispose() {
    debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Recipes'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by recipe name...',
                prefixIcon: const Icon(Icons.search, color: Colors.deepOrange),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        onPressed: clearSearch,
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          Expanded(child: buildResults()),
        ],
      ),
    );
  }

  Widget buildResults() {
    // Initial search screen
    if (query.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Search for your favorite recipes',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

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
            ElevatedButton(onPressed: retrySearch, child: const Text('Retry')),
          ],
        ),
      );
    }

    // Empty search results
    if (meals.isEmpty) {
      return const Center(child: Text('No recipes found'));
    }

    // Display search results
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            '${meals.length} recipes found',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),

        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: meals.length,

            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),

            itemBuilder: (context, index) {
              final meal = meals[index];

              return MealCard(meal: meal, onTap: () => openMeal(meal));
            },
          ),
        ),
      ],
    );
  }
}
