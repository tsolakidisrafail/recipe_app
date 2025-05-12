// lib/screens/recipe_detail_screen.dart
import 'dart:io'; // Για τον έλεγχο αν η εικόνα είναι αρχείο (αν και το Image.asset το χειρίζεται)
import 'package:flutter/material.dart';
import '../models/recipe.dart';
import './add_recipe_screen.dart'; // Για πλοήγηση στην οθόνη επεξεργασίας/προσθήκης

class RecipeDetailScreen extends StatelessWidget { // Το αφήνουμε StatelessWidget προς το παρόν
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  Widget _buildRatingStars(int rating) {
    List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      stars.add(Icon(
        i < rating ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: 24,
      ));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }

  @override
  Widget build(BuildContext context) {
    String difficultyString = recipe.difficulty.toString().split('.').last;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Επεξεργασία Συνταγής',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  // Περνάμε την τρέχουσα συνταγή στην AddRecipeScreen για επεξεργασία
                  builder: (context) => AddRecipeScreen(existingRecipe: recipe),
                ),
              ).then((_) {
                // Αυτό το μπλοκ καλείται όταν η AddRecipeScreen (που λειτουργεί ως edit) κάνει pop.
                // Η HomeScreen θα ενημερωθεί αυτόματα λόγω του Provider.
                // Η RecipeDetailScreen, ως StatelessWidget, δεν θα ξαναχτιστεί αυτόματα για να δείξει
                // τις αλλαγές αμέσως, εκτός αν η 'recipe' που κρατάει γίνει observable ή
                // αν πλοηγηθούμε πίσω και ξαναέρθουμε.
                // Αν θέλαμε άμεση ανανέωση εδώ, η RecipeDetailScreen θα έπρεπε να είναι StatefulWidget
                // και να "ακούει" την RecipeService για τη συγκεκριμένη συνταγή ή να ξαναφορτώνει
                // τα δεδομένα της. Για την εργασία, η ενημέρωση της HomeScreen είναι το κύριο.
                // Μπορείς να προσθέσεις ένα print εδώ για να δεις πότε εκτελείται.
                print("Returned to RecipeDetailScreen after edit attempt.");
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (recipe.imagePath.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.0),
                  child: recipe.imagePath.startsWith('assets/') // Έλεγχος αν είναι asset ή αρχείο
                      ? Image.asset(
                          recipe.imagePath,
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImageErrorPlaceholder();
                          },
                        )
                      : Image.file( // Αν είναι διαδρομή από image_picker
                          File(recipe.imagePath),
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImageErrorPlaceholder();
                          },
                        ),
                ),
              ),
            const SizedBox(height: 16.0),
            Row(
              children: <Widget>[
                const Text(
                  'Βαθμολογία: ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                _buildRatingStars(recipe.rating),
              ],
            ),
            const SizedBox(height: 12.0),
            Text(
              'Δυσκολία: $difficultyString',
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 8.0),
            Text(
              'Χρόνος Προετοιμασίας: ${recipe.preparationTime} λεπτά',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16.0),
            const Text(
              'Περιγραφή:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            Text(
              recipe.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 20.0),
          ],
        ),
      ),
    );
  }

  // Βοηθητικό widget για την περίπτωση που η εικόνα δεν φορτώσει
  Widget _buildImageErrorPlaceholder() {
    return Container(
      width: double.infinity,
      height: 250,
      color: Colors.grey[300],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image_outlined, color: Colors.grey, size: 50),
            SizedBox(height: 8),
            Text('Η εικόνα δεν είναι διαθέσιμη'),
          ],
        ),
      ),
    );
  }
}