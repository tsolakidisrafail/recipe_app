// lib/widgets/recipe_card.dart

import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../screens/recipe_detail_screen.dart'; // Import τη νέα οθόνη
// Δεν χρειάζεται import για το RecipeDifficulty εδώ, καθώς το παίρνουμε από το recipe object

class RecipeCard extends StatelessWidget {
  final Recipe recipe;

  const RecipeCard({super.key, required this.recipe});

  // Βοηθητική μέθοδος για τη δημιουργία των αστεριών βαθμολογίας
  Widget _buildRatingStars(int rating) {
    List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      stars.add(Icon(
        i < rating ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: 20,
      ));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }

  @override
  Widget build(BuildContext context) {
    // Μετατροπή του enum σε string και εμφάνιση μόνο της τιμής (π.χ., "Easy")
    String difficultyString = recipe.difficulty.toString().split('.').last;
    // Αν θέλουμε το πρώτο γράμμα κεφαλαίο (αν είχαμε αλλάξει τα enums σε easy, medium, hard)
    // String displayDifficulty = difficultyString[0].toUpperCase() + difficultyString.substring(1);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell( // Για να γίνεται "πατήσιμο" ολόκληρη η κάρτα
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(recipe: recipe),
          ),
        );
      },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Εικόνα Συνταγής
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
              child: Image.asset(
                recipe.imagePath,
                height: 150,
                fit: BoxFit.cover,
                // Χειρισμός σφάλματος αν η εικόνα δεν βρεθεί (προαιρετικό αλλά καλό)
                errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                  return Container(
                    height: 150,
                    color: Colors.grey[300],
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, color: Colors.red, size: 40),
                          Text('Η εικόνα δεν βρέθηκε', style: TextStyle(color: Colors.redAccent)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Λεπτομέρειες Συνταγής
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        // 'Δυσκολία: $displayDifficulty', // Αν χρησιμοποιούσαμε την παραλλαγή displayDifficulty
                        'Δυσκολία: $difficultyString',
                        style: TextStyle(fontSize: 14.0, color: Colors.grey[700]),
                      ),
                      _buildRatingStars(recipe.rating),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                   Text(
                    'Χρόνος: ${recipe.preparationTime} λεπτά',
                    style: TextStyle(fontSize: 14.0, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}