// lib/services/recipe_service.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/recipe.dart';
import '../models/recipe_difficulty.dart';

enum SortCriteria {
  none,
  byTimeAsc,
  byTimeDesc,
  byDifficultyAsc,
  byDifficultyDesc,
  byRatingAsc,
  byRatingDesc,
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
          description:
              'Μια υπέροχη, παραδοσιακή συνταγή για σπανακόπιτα με τραγανό σπιτικό φύλλο και πλούσια γέμιση από φρέσκο σπανάκι, μυρωδικά και φέτα. Ιδανική για κάθε τραπέζι.',
          preparationTime: 75,
          difficulty: RecipeDifficulty.medium,
          imagePath: 'assets/images/spanakopita.png',
          rating: 5,
        ),
        Recipe(
          id: '2',
          title: 'Μουσακάς Κλασικός',
          description:
              'Ο αγαπημένος όλων μουσακάς, με στρώσεις από ζουμερές μελιτζάνες, αφράτες πατάτες, πλούσιο μοσχαρίσιο κιμά και βελούδινη μπεσαμέλ. Ένα πιάτο σύμβολο της ελληνικής κουζίνας.',
          preparationTime: 120,
          difficulty: RecipeDifficulty.hard,
          imagePath: 'assets/images/mousakas.png',
          rating: 5,
        ),
        Recipe(
          id: '3',
          title: 'Φρουτοσαλάτα Εποχής',
          description:
              'Μια δροσερή και αναζωογονητική φρουτοσαλάτα με ποικιλία από φρέσκα φρούτα εποχής. Ελαφριά, υγιεινή και γεμάτη βιταμίνες, ιδανική για πρωινό, σνακ ή επιδόρπιο.',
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
        recipesToSort.sort(
          (a, b) => a.preparationTime.compareTo(b.preparationTime),
        );
        break;
      case SortCriteria.byTimeDesc:
        recipesToSort.sort(
          (a, b) => b.preparationTime.compareTo(a.preparationTime),
        );
        break;
      case SortCriteria.byDifficultyAsc:
        recipesToSort.sort(
          (a, b) => a.difficulty.index.compareTo(b.difficulty.index),
        );
        break;
      case SortCriteria.byDifficultyDesc:
        recipesToSort.sort(
          (a, b) => b.difficulty.index.compareTo(a.difficulty.index),
        );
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
    return recipesFromBox;
  }

  // --- ΝΕΑ ΜΕΘΟΔΟΣ ΓΙΑ ΛΗΨΗ ΣΥΝΤΑΓΗΣ ΜΕ ID ---
  Recipe? getRecipeById(String recipeId) {
    final recipe = _recipesBox.get(recipeId);
    if (recipe != null) {
      print('Recipe with id $recipeId fetched from Hive: ${recipe.title}');
    } else {
      print('Recipe with id $recipeId not found in Hive.');
    }
    return recipe;
  }
  // --- ΤΕΛΟΣ ΝΕΑΣ ΜΕΘΟΔΟΥ ---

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
    print(
      'Recipe added to Hive: ${recipe.title}. Total recipes: ${_recipesBox.length}',
    );
  }

  Future<void> updateRecipe(Recipe recipe) async {
    if (_recipesBox.containsKey(recipe.id)) {
      await _recipesBox.put(recipe.id, recipe);
      notifyListeners();
      print('Recipe with id ${recipe.id} updated in Hive: ${recipe.title}.');
    } else {
      print('Error: Recipe with id ${recipe.id} not found for update.');
    }
  }

  Future<void> updateRecipeRating(String recipeId, int newRating) async {
    if (newRating < 0 || newRating > 5) {
      print(
        'Error: Invalid rating value: $newRating. Must be between 0 and 5.',
      );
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
      print(
        'Rating for recipe ${recipe.title} (ID: $recipeId) updated to $newRating.',
      );
    } else {
      print('Error: Recipe with id $recipeId not found for rating update.');
    }
  }

  Future<void> deleteRecipe(String recipeId) async {
    final recipeToDelete = _recipesBox.get(recipeId);
    if (recipeToDelete != null) {
      await _recipesBox.delete(recipeId);
      print(
        'Recipe record with id $recipeId deleted from Hive. Total recipes: ${_recipesBox.length}',
      );
      if (recipeToDelete.imagePath.isNotEmpty &&
          !recipeToDelete.imagePath.startsWith('assets/')) {
        try {
          final imageFile = File(recipeToDelete.imagePath);
          if (await imageFile.exists()) {
            await imageFile.delete();
            print('Associated image file deleted: ${recipeToDelete.imagePath}');
          }
        } catch (e) {
          print('Error deleting image file ${recipeToDelete.imagePath}: $e');
        }
      }
      notifyListeners();
    } else {
      print('Recipe with id $recipeId not found in Hive for deletion.');
    }
  }
}
