// lib/models/recipe_difficulty.dart
import 'package:hive/hive.dart';

part 'recipe_difficulty.g.dart';
// Το RecipeDifficultyAdapter θα δημιουργηθεί αυτόματα από το build_runner

@HiveType(
  typeId: 1,
) // Ο τύπος ID πρέπει να είναι μοναδικός για κάθε TypeAdapter
enum RecipeDifficulty {
  @HiveField(0)
  easy,

  @HiveField(1)
  medium,

  @HiveField(2)
  hard,
}
