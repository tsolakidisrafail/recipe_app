// lib/services/recipe_service.dart
import 'package:flutter/foundation.dart'; // Χρειάζεται για το ChangeNotifier
import '../models/recipe.dart';
import '../models/recipe_difficulty.dart';
// Δεν χρειάζεται το uuid εδώ, θα το χρησιμοποιήσουμε στην AddRecipeScreen

class RecipeService extends ChangeNotifier { // Άλλαξε σε extends ChangeNotifier
  // Η λίστα δεν είναι πλέον static final για να μπορεί να τροποποιηθεί
  // και για να λειτουργεί σωστά με το ChangeNotifier ανά instance.
  // Αν θέλεις να είναι singleton, υπάρχουν άλλοι τρόποι με Provider.
  // Προς το παρόν, κάθε instance του Provider θα έχει το δικό του RecipeService.
  final List<Recipe> _recipes = [
    Recipe(
      id: '1',
      title: 'Σπανακόπιτα Παραδοσιακή',
      description:
          'Μια υπέροχη, παραδοσιακή συνταγή για σπανακόπιτα με τραγανό σπιτικό φύλλο και πλούσια γέμιση από φρέσκο σπανάκι, μυρωδικά και φέτα. Ιδανική για κάθε τραπέζι.',
      preparationTime: 75,
      difficulty: RecipeDifficulty.easy, // Άλλαξα για να ταιριάζει με την αρχική τιμή του dropdown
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
      imagePath: 'assets/images/moussaka.png',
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

  List<Recipe> getRecipes() {
    return List<Recipe>.from(_recipes); // Επιστρέφει αντίγραφο
  }

  // --- ΝΕΑ ΜΕΘΟΔΟΣ: Προσθήκη Συνταγής ---
  void addRecipe(Recipe recipe) {
    _recipes.add(recipe);
    notifyListeners(); // Ειδοποιεί τους "ακροατές" για την αλλαγή
    print('Recipe added to service. Total recipes: ${_recipes.length}');
  }

  void deleteRecipe(String recipeId) {
    _recipes.removeWhere((recipe) => recipe.id == recipeId);
    notifyListeners(); // Ειδοποιεί τους "ακροατές" για την αλλαγή
    print('Recipe with id $recipeId deleted. Total recipes: ${_recipes.length}');
  }

  // TODO: Μέθοδοι για deleteRecipe, updateRecipe, updateRating (όλες θα καλούν notifyListeners())
}