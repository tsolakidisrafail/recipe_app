// lib/services/recipe_service.dart

import '../models/recipe.dart';
import '../models/recipe_difficulty.dart';
// import 'package:uuid/uuid.dart';

// var uuid = Uuid();

class RecipeService {
  static final List<Recipe> _recipes = [
    Recipe(
      id: '1',
      title: 'Σπανακόπιτα Παραδοσιακή',
      description: 'Μια παραδοσιακή συνταγή για σπανακόπιτα με σπιτικό τραγανό φύλλο και γέμιση σπανάκι και φέτα.',
      preparationTime: 75,
      difficulty: RecipeDifficulty.medium,
      imagePath: 'assets/images/spanakopita.png',
      rating: 5,
    ),
    Recipe(
      id: '2',
      title: 'Μουσακάς',
      description: 'Ο αγαπημένος όλων μουσακάς με μελιτζάνες, κιμά και μπεσαμέλ.',
      preparationTime: 120,
      difficulty: RecipeDifficulty.hard,
      imagePath: 'assets/images/moussaka.png',
      rating: 5,
    ),
    Recipe(
      id: '3',
      title: 'Φρουτοσαλάτα Εποχής',
      description: 'Μια δροσερή φρουτοσαλάτα με φρούτα εποχής.',
      preparationTime: 20,
      difficulty: RecipeDifficulty.easy,
      imagePath: 'assets/images/fruitsalad.png',
      rating: 4,
    ),
  ];

  List<Recipe> getRecipes() {
    return List<Recipe>.from(_recipes);
  }
}