// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/recipe_service.dart' show RecipeService, SortCriteria;
import '../models/recipe.dart'; // Χρήσιμο για τον τύπο List<Recipe>
import '../widgets/recipe_card.dart'; // Τώρα θα χρησιμοποιηθεί
import './add_recipe_screen.dart';
import '../providers/theme_notifier.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  String _getSortCriteriaText(SortCriteria criteria) {
    switch (criteria) {
      case SortCriteria.none:
        return 'Προεπιλογή (ID)';
      case SortCriteria.byTimeAsc:
        return 'Χρόνος (Αύξουσα)';
      case SortCriteria.byTimeDesc:
        return 'Χρόνος (Φθίνουσα)';
      case SortCriteria.byDifficultyAsc:
        return 'Δυσκολία (Αύξουσα)';
      case SortCriteria.byDifficultyDesc:
        return 'Δυσκολία (Φθίνουσα)';
      case SortCriteria.byRatingAsc:
        return 'Βαθμολογία (Αύξουσα)';
      case SortCriteria.byRatingDesc:
        return 'Βαθμολογία (Φθίνουσα)';
      // Δεν χρειάζεται default αφού καλύπτονται όλες οι τιμές του enum
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipeService = Provider.of<RecipeService>(context);
    final List<Recipe> recipes = recipeService.getRecipes();
    // final themeNotifier = Provider.of<ThemeNotifier>(context, listen: false); // Για την action του κουμπιού

    return Scaffold(
      appBar: AppBar(
        title: const Text('Οι Συνταγές Μου'),
        actions: [
          PopupMenuButton<SortCriteria>(
            icon: const Icon(Icons.sort),
            tooltip: 'Ταξινόμηση Συνταγών',
            onSelected: (SortCriteria selectedValue) {
              Provider.of<RecipeService>(
                context,
                listen: false,
              ).updateSortCriteria(selectedValue);
            },
            itemBuilder:
                (BuildContext context) =>
                    SortCriteria.values.map((SortCriteria criteria) {
                      return PopupMenuItem<SortCriteria>(
                        value: criteria,
                        child: Text(_getSortCriteriaText(criteria)),
                      );
                    }).toList(),
          ),
          IconButton(
            icon: Consumer<ThemeNotifier>(
              builder: (context, themeNotifier, child) {
                final currentMode = themeNotifier.currentThemeMode;
                if (currentMode == ThemeMode.dark) {
                  return const Icon(Icons.light_mode_outlined);
                } else if (currentMode == ThemeMode.light) {
                  return const Icon(Icons.dark_mode_outlined);
                } else {
                  return const Icon(Icons.brightness_auto_outlined);
                }
              },
            ),
            tooltip: 'Εναλλαγή Θέματος',
            onPressed: () {
              Provider.of<ThemeNotifier>(context, listen: false).toggleTheme();
            },
          ),
        ],
      ),
      body:
          recipes.isEmpty
              ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text(
                    'Δεν υπάρχουν συνταγές ακόμη.\nΠατήστε το "+" για να προσθέσετε την πρώτη σας συνταγή!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ),
              )
              : ListView.builder(
                // --- ΕΠΑΝΑΦΟΡΑ ΤΟΥ ΠΛΗΡΟΥΣ ListView.builder ---
                itemCount: recipes.length, // Απαραίτητο
                itemBuilder: (BuildContext context, int index) {
                  // Απαραίτητο
                  final recipe = recipes[index];
                  return Dismissible(
                    key: Key(recipe.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (direction) {
                      Provider.of<RecipeService>(
                        context,
                        listen: false,
                      ).deleteRecipe(recipe.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Η συνταγή "${recipe.title}" διαγράφηκε.',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    background: Container(
                      color: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.centerRight,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'ΔΙΑΓΡΑΦΗ',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.delete_forever,
                            color: Colors.white,
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                    child: RecipeCard(
                      recipe: recipe,
                    ), // Η RecipeCard χρησιμοποιείται εδώ
                  );
                },
              ), // --- ΤΕΛΟΣ ΤΟΥ ΠΛΗΡΟΥΣ ListView.builder ---
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddRecipeScreen()),
          );
        },
        tooltip: 'Προσθήκη Συνταγής',
        child: const Icon(Icons.add),
      ),
    );
  }
}
