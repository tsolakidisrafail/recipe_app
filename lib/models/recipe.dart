// lib/models/recipe.dart
import 'package:hive/hive.dart'; // Import το Hive
import 'recipe_difficulty.dart';

part 'recipe.g.dart'; // Για τον generated adapter

@HiveType(typeId: 0) // Μοναδικό typeId για αυτή την κλάση
class Recipe extends HiveObject {
  // Κάνε extends HiveObject (προαιρετικό αλλά χρήσιμο για σχέσεις)
  @HiveField(0) // Μοναδικό index για κάθε πεδίο
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final int preparationTime;

  @HiveField(4)
  final RecipeDifficulty difficulty;

  @HiveField(5)
  final String imagePath;

  @HiveField(6)
  final int rating;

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
