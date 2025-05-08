// lib/models/recipe.dart

import 'recipe_difficulty.dart';

class Recipe {
  final String id;
  final String title;
  final String description;
  final int preparationTime; // in minutes
  final RecipeDifficulty difficulty;
  final String imagePath;
  final int rating; // 1 to 5 stars

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.preparationTime,
    required this.difficulty,
    required this.imagePath,
    required this.rating,
  });

}