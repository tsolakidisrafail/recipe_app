// lib/services/recipe_service.dart
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/recipe.dart';
import '../models/recipe_difficulty.dart';

enum SortCriteria {
  none,
  byTimeAsc, byTimeDesc,
  byDifficultyAsc, byDifficultyDesc,
  byRatingAsc, byRatingDesc,
}

class RecipeService extends ChangeNotifier {
  SortCriteria _currentSortCriteria = SortCriteria.none;
  late Box<Recipe> _recipesBox;

  RecipeService() {
    _recipesBox = Hive.box<Recipe>('recipesBox');
    _initializeMockDataIfNeeded();
  }

  void _initializeMockDataIfNeeded() {
    if (_recipesBox.isEmpty) {
      print('Hive box is empty. Initializing with mock data...');
      final mockRecipes = [
        Recipe(
          id: '1',
          title: 'Σπανακόπιτα Παραδοσιακή',
          description: 'Μια υπέροχη, παραδοσιακή συνταγή για σπανακόπιτα...',
          preparationTime: 75,
          difficulty: RecipeDifficulty.medium,
          imagePath: 'assets/images/spanakopita.png',
          rating: 5,
        ),
        Recipe(
          id: '2',
          title: 'Μουσακάς Κλασικός',
          description: 'Ο αγαπημένος όλων μουσακάς, με στρώσεις από μελιτζάνες...',
          preparationTime: 120,
          difficulty: RecipeDifficulty.hard,
          imagePath: 'assets/images/moussaka.png',
          rating: 5,
        ),
        Recipe(
          id: '3',
          title: 'Φρουτοσαλάτα Εποχής',
          description: 'Μια δροσερή και αναζωογονητική φρουτοσαλάτα...',
          preparationTime: 20,
          difficulty: RecipeDifficulty.easy,
          imagePath: 'assets/images/fruitsalad.png',
          rating: 4,
        ),
      ];
      for (var recipe in mockRecipes) {
        _recipesBox.put(recipe.id, recipe);
      }
      print('Mock data added to Hive. Total recipes: ${_recipesBox.length}');
    }
  }

  void _sortRecipes(List<Recipe> recipesToSort) {
    switch (_currentSortCriteria) {
      case SortCriteria.byTimeAsc:
        recipesToSort.sort((a, b) => a.preparationTime.compareTo(b.preparationTime));
        break;
      case SortCriteria.byTimeDesc:
        recipesToSort.sort((a, b) => b.preparationTime.compareTo(a.preparationTime));
        break;
      case SortCriteria.byDifficultyAsc:
        recipesToSort.sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
        break;
      case SortCriteria.byDifficultyDesc:
        recipesToSort.sort((a, b) => b.difficulty.index.compareTo(a.difficulty.index));
        break;
      case SortCriteria.byRatingAsc:
        recipesToSort.sort((a, b) => a.rating.compareTo(b.rating));
        break;
      case SortCriteria.byRatingDesc:
        recipesToSort.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortCriteria.none:
        recipesToSort.sort((a, b) => a.id.compareTo(b.id));
        break;
    }
  }

  List<Recipe> getRecipes() {
    List<Recipe> recipesFromBox = _recipesBox.values.toList();
    _sortRecipes(recipesFromBox);
    print("getRecipes called. Returning ${recipesFromBox.length} recipes, sorted by $_currentSortCriteria.");
    return recipesFromBox;
  }

  void updateSortCriteria(SortCriteria criteria) {
    if (_currentSortCriteria != criteria) {
      _currentSortCriteria = criteria;
      notifyListeners();
      print("Sort criteria updated to: $criteria. UI will re-fetch and sort.");
    }
  }

  Future<void> addRecipe(Recipe recipe) async {
    await _recipesBox.put(recipe.id, recipe);
    notifyListeners();
    print('Recipe added to Hive: ${recipe.title}. Total recipes: ${_recipesBox.length}');
  }

  Future<void> deleteRecipe(String recipeId) async {
    await _recipesBox.delete(recipeId);
    notifyListeners();
    print('Recipe with id $recipeId deleted from Hive. Total recipes: ${_recipesBox.length}');
  }

  // --- ΝΕΑ ΜΕΘΟΔΟΣ ΓΙΑ ΕΝΗΜΕΡΩΣΗ ---
  Future<void> updateRecipe(Recipe recipe) async {
    // Ελέγχουμε αν η συνταγή υπάρχει ήδη στο box (αν και το put θα την αντικαταστήσει ούτως ή άλλως)
    if (_recipesBox.containsKey(recipe.id)) {
      await _recipesBox.put(recipe.id, recipe); // Το put ενημερώνει αν το κλειδί υπάρχει
      notifyListeners(); // Ειδοποιεί τους ακροατές για την αλλαγή
      print('Recipe with id ${recipe.id} updated in Hive: ${recipe.title}.');
    } else {
      print('Error: Recipe with id ${recipe.id} not found for update. Consider adding it instead.');
      // Εναλλακτικά, θα μπορούσες να την προσθέσεις αν δεν υπάρχει:
      // await addRecipe(recipe);
    }
  }
  // --- ΤΕΛΟΣ ΝΕΑΣ ΜΕΘΟΔΟΥ ---

  Future<void> updateRecipeRating(String recipeId, int newRating) async {
    if (newRating < 0 || newRating > 5) {
      print('Error: Invalid rating value: $newRating. Must be between 0 and 5.');
      return;
    }

    final recipe = _recipesBox.get(recipeId);
    if (recipe != null) {
      final updatedRecipe = Recipe(
        id: recipe.id,
        title: recipe.title,
        description: recipe.description,
        preparationTime: recipe.preparationTime,
        difficulty: recipe.difficulty,
        imagePath: recipe.imagePath,
        rating: newRating,
      );

      await _recipesBox.put(recipe.id, updatedRecipe);
      notifyListeners();
      print('Rating updated for recipe ${recipe.title} (ID: $recipeId) updated to $newRating.');
    } else {
      print('Error: Recipe with id $recipeId not found for rating update.');
    } 
 }
}