// lib/screens/recipe_detail_screen.dart

import 'package:flutter/material.dart';
import '../models/recipe.dart'; // Βεβαιώσου ότι αυτό το import είναι σωστό

class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  // Βοηθητική μέθοδος για τη δημιουργία των αστεριών βαθμολογίας
  // (Παρόμοια με αυτή στην RecipeCard, θα μπορούσε να γίνει και κοινό widget αργότερα)
  Widget _buildRatingStars(int rating) {
    List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      stars.add(Icon(
        i < rating ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: 24, // Λίγο μεγαλύτερα ίσως εδώ
      ));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }

  @override
  Widget build(BuildContext context) {
    String difficultyString = recipe.difficulty.toString().split('.').last;
    // Για εμφάνιση με κεφαλαίο το πρώτο γράμμα, αν τα enums είναι lowercase
    // String displayDifficulty = difficultyString[0].toUpperCase() + difficultyString.substring(1);

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Εικόνα Συνταγής
            if (recipe.imagePath.isNotEmpty) // Έλεγχος αν υπάρχει imagePath
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.0),
                  child: Image.asset(
                    recipe.imagePath,
                    width: double.infinity, // Πιάνει όλο το πλάτος
                    height: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 250,
                        color: Colors.grey[300],
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image, color: Colors.grey, size: 50),
                              SizedBox(height: 8),
                              Text('Η εικόνα δεν είναι διαθέσιμη'),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            const SizedBox(height: 16.0),

            // Τίτλος (επαναλαμβάνεται για έμφαση, προαιρετικά)
            // Text(
            //   recipe.title,
            //   style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            // ),
            // const SizedBox(height: 8.0),

            // Βαθμολογία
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

            // Δυσκολία
            Text(
              'Δυσκολία: $difficultyString',
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 8.0),

            // Χρόνος Προετοιμασίας
            Text(
              'Χρόνος Προετοιμασίας: ${recipe.preparationTime} λεπτά',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16.0),

            // Περιγραφή
            const Text(
              'Περιγραφή:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            Text(
              recipe.description,
              style: const TextStyle(fontSize: 16, height: 1.5), // height για καλύτερη αναγνωσιμότητα
            ),
            const SizedBox(height: 20.0), // Κενό στο τέλος για scrolling
          ],
        ),
      ),
    );
  }
}