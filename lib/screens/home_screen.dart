// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Για τη διαχείριση κατάστασης

import '../services/recipe_service.dart';
import '../models/recipe.dart'; // Αν και δεν χρησιμοποιείται άμεσα ως τύπος εδώ, καλό είναι να υπάρχει για σαφήνεια
import '../widgets/recipe_card.dart';
import './add_recipe_screen.dart';
// Η RecipeDetailScreen δεν χρειάζεται να γίνει import εδώ, καθώς η πλοήγηση γίνεται από την RecipeCard

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Παίρνουμε την instance της RecipeService από το Provider.
    // Η HomeScreen θα ξαναχτιστεί αυτόματα όταν η RecipeService καλέσει notifyListeners().
    final recipeService = Provider.of<RecipeService>(context);
    final List<Recipe> recipes = recipeService.getRecipes();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Οι Συνταγές Μου'),
        actions: [
          // TODO: Προσθήκη IconButton για επιλογές ταξινόμησης
          // IconButton(
          //   icon: const Icon(Icons.sort),
          //   onPressed: () {
          //     // Εμφάνιση διαλόγου ή μενού για επιλογή κριτηρίου ταξινόμησης
          //     // και κλήση μιας μεθόδου στην RecipeService για ταξινόμηση
          //   },
          //   tooltip: 'Ταξινόμηση',
          // ),
        ],
      ),
      body: recipes.isEmpty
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
              itemCount: recipes.length,
              itemBuilder: (BuildContext context, int index) {
                final recipe = recipes[index];
                return Dismissible(
                  key: Key(recipe.id), // Μοναδικό κλειδί για κάθε Dismissible item
                  direction: DismissDirection.endToStart, // Swipe από δεξιά προς αριστερά
                  onDismissed: (direction) {
                    // Καλείται όταν το item έχει γίνει swipe εντελώς
                    Provider.of<RecipeService>(context, listen: false).deleteRecipe(recipe.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Η συνταγή "${recipe.title}" διαγράφηκε.'),
                        backgroundColor: Colors.green, // Χρώμα για επιβεβαίωση
                        // action: SnackBarAction( // Προαιρετική αναίρεση
                        //   label: 'ΑΝΑΙΡΕΣΗ',
                        //   textColor: Colors.white,
                        //   onPressed: () {
                        //     // TODO: Λογική για αναίρεση διαγραφής
                        //     // (π.χ., επαναπροσθήκη της συνταγής στην RecipeService)
                        //   },
                        // ),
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
                        Icon(Icons.delete_forever, color: Colors.white, size: 28),
                      ],
                    ),
                  ),
                  child: RecipeCard(recipe: recipe), // Το widget που γίνεται swipe
                );
              },
            ),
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