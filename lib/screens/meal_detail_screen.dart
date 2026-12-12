import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favourite_storage.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;

  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi mealApi = MealApi();

  Meal? meal;

  bool isLoading = true;
  String errorMessage = '';
  bool isFavourite = false;

  @override
  void initState() {
    super.initState();
    loadMealDetails();
  }

  Future<void> loadMealDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final result = await mealApi.fetchMealDetails(widget.mealId);
      final favouriteStatus = await FavoritesStorage.isFavorite(widget.mealId);

      if (!mounted) return;

      setState(() {
        meal = result;
        isLoading = false;
        isFavourite = favouriteStatus;

        if (result == null) {
          errorMessage = 'Recipe not found.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load recipe. Please try again.';
        isLoading = false;
      });
    }
  }

  Future<void> toggleFavorite() async {
    await FavoritesStorage.toggleFavorite(widget.mealId);

    final status = await FavoritesStorage.isFavorite(widget.mealId);

    if (!mounted) return;

    setState(() {
      isFavourite = status;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavourite ? 'Added to Favorites' : 'Removed from Favorites',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(
              isFavourite ? Icons.favorite : Icons.favorite_border,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(errorMessage),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: loadMealDetails,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : meal == null
          ? const Center(child: Text('Recipe not found.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                        meal!.image,
                        width: double.infinity,
                        height: 230,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) {
                            return child;
                          }

                          return const SizedBox(
                            height: 230,
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: double.infinity,
                            height: 230,
                            color: Colors.grey.shade900,
                            child: const Center(
                              child: Icon(
                                Icons.restaurant,
                                size: 60,
                                color: Colors.white54,
                              ),
                            ),
                          );
                        },
                      ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    meal!.name,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text('Category: ${meal!.category}'),
                  Text('Area: ${meal!.area}'),

                  const SizedBox(height: 20),

                  const Text(
                    'Ingredients',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  ...meal!.ingredients.map(
                    (ingredient) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Colors.red,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(ingredient)),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Cooking Instructions',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    meal!.instructions,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),
    );
  }
}
