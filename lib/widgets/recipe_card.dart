// lib/widgets/recipe_card.dart

import 'dart:io'; // Για τον τύπο File, χρήσιμο για το Image.file
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Για την πρόσβαση στην RecipeService

import '../models/recipe.dart';
import '../services/recipe_service.dart'; // Για την κλήση της updateRecipeRating
import '../screens/recipe_detail_screen.dart'; // Για την πλοήγηση

class RecipeCard extends StatelessWidget {
  final Recipe recipe;

  const RecipeCard({super.key, required this.recipe});

  // Μέθοδος για τη δημιουργία των πατήσιμων αστεριών βαθμολογίας
  Widget _buildRatingStars(
    BuildContext context,
    int currentRating,
    String recipeId,
  ) {
    List<Widget> stars = [];
    for (int i = 1; i <= 5; i++) {
      // Βαθμολογία από 1 έως 5 αστέρια
      stars.add(
        Material(
          // Προσθέτουμε Material για να λειτουργεί σωστά το InkWell/IconButton visual feedback
          color: Colors.transparent,
          child: IconButton(
            icon: Icon(
              i <= currentRating ? Icons.star : Icons.star_border,
              color: Colors.amber,
              size: 22, // Μπορείς να προσαρμόσεις το μέγεθος
            ),
            padding: const EdgeInsets.all(2.0), // Μικρό padding
            constraints:
                const BoxConstraints(), // Αφαιρεί το default minimum SizedBox του IconButton
            splashRadius: 18.0, // Μέγεθος του splash effect
            tooltip: 'Βαθμολόγησε με $i αστέρια',
            onPressed: () {
              // Δεν επιτρέπουμε 0 αστέρια με αυτόν τον τρόπο, το 1 είναι το min.
              // Αν ο χρήστης πατήσει το ίδιο αστέρι που αντιστοιχεί στην τρέχουσα βαθμολογία,
              // θα μπορούσες να το κάνεις να μηδενίζει ή να μην κάνει τίποτα.
              // Προς το παρόν, απλά θέτει τη νέα βαθμολογία.
              Provider.of<RecipeService>(
                context,
                listen: false,
              ).updateRecipeRating(recipeId, i);
            },
          ),
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }

  // Βοηθητικό widget για την περίπτωση που η εικόνα δεν φορτώσει
  Widget _buildImageErrorPlaceholder({double height = 160}) {
    return Container(
      width: double.infinity,
      height: height,
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, color: Colors.grey[400], size: 40),
            const SizedBox(height: 4),
            Text('Εικόνα Συνταγής', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String difficultyString = recipe.difficulty.toString().split('.').last;
    // Προαιρετική μετατροπή του πρώτου γράμματος σε κεφαλαίο αν τα enum values είναι lowercase
    // if (difficultyString.isNotEmpty) {
    //   difficultyString = difficultyString[0].toUpperCase() + difficultyString.substring(1);
    // }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior:
          Clip.antiAlias, // Σημαντικό για να "κόβονται" σωστά οι γωνίες της εικόνας
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RecipeDetailScreen(initialRecipe: recipe),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Εικόνα Συνταγής
            SizedBox(
              height: 160, // Καθορισμένο ύψος για την εικόνα στην κάρτα
              child:
                  recipe.imagePath.isNotEmpty
                      ? (recipe.imagePath.startsWith('assets/')
                          ? Image.asset(
                            recipe.imagePath,
                            fit:
                                BoxFit
                                    .cover, // Καλύπτει τον χώρο χωρίς να παραμορφώνει (μπορεί να κόψει άκρες)
                            errorBuilder:
                                (context, error, stackTrace) =>
                                    _buildImageErrorPlaceholder(height: 160),
                          )
                          : Image.file(
                            File(
                              recipe.imagePath,
                            ), // Για εικόνες από το σύστημα αρχείων
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) =>
                                    _buildImageErrorPlaceholder(height: 160),
                          ))
                      : _buildImageErrorPlaceholder(
                        height: 160,
                      ), // Placeholder αν δεν υπάρχει εικόνα
            ),
            // Λεπτομέρειες Συνταγής
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      // fontSize: 18, // Προαιρετικά, αν το titleLarge είναι πολύ μεγάλο
                    ),
                    maxLines: 2, // Το πολύ δύο γραμμές για τον τίτλο
                    overflow:
                        TextOverflow
                            .ellipsis, // Προσθέτει "..." αν ο τίτλος δεν χωράει
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          'Δυσκολία: $difficultyString',
                          style: TextStyle(
                            fontSize: 14.0,
                            color: Colors.grey[700],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8), // Μικρό κενό
                      // Κλήση της μεθόδου για τα πατήσιμα αστέρια
                      _buildRatingStars(context, recipe.rating, recipe.id),
                    ],
                  ),
                  const SizedBox(height: 6.0),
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
