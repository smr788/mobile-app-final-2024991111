import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final String category;

  final Future<List<Meal>> Function(String)? mealLoader;

  const MealListScreen({super.key, required this.category, this.mealLoader});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  List<Meal> meals = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  // Fetch meals from selected category
  Future<void> loadMeals() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await (widget.mealLoader ?? MealApi.getMealsByCategory)(
        widget.category,
      );

      if (!mounted) return;

      setState(() {
        meals = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load recipes';
        isLoading = false;
      });
    }
  }

  // Open complete recipe details
  void openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(mealId: meal.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} Recipes'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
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
            ElevatedButton(onPressed: loadMeals, child: const Text('Retry')),
          ],
        ),
      );
    }

    // Empty state
    if (meals.isEmpty) {
      return const Center(child: Text('No recipes found'));
    }

    // Display recipes
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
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
