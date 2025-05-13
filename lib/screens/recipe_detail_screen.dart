// lib/screens/recipe_detail_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Για πρόσβαση στην RecipeService

import '../models/recipe.dart';
import '../services/recipe_service.dart'; // Για την RecipeService
import './add_recipe_screen.dart'; // Για πλοήγηση στην οθόνη επεξεργασίας

class RecipeDetailScreen extends StatefulWidget {
  final Recipe initialRecipe;

  const RecipeDetailScreen({super.key, required this.initialRecipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Recipe _currentRecipe;

  @override
  void initState() {
    super.initState();
    _currentRecipe = widget.initialRecipe;
  }

  Widget _buildRatingStars(int rating) {
    List<Widget> stars = [];
    for (int i = 0; i < 5; i++) {
      stars.add(
        Icon(
          i < rating ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 24,
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: stars);
  }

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

  Future<void> _navigateToEditScreen() async {
    // Η πλοήγηση στην AddRecipeScreen (που λειτουργεί και ως edit)
    // θα επιστρέψει όταν η AddRecipeScreen κάνει pop.
    // Δεν χρειάζεται να περιμένουμε κάποια συγκεκριμένη τιμή επιστροφής (result)
    // αφού θα ξανα-διαβάσουμε τη συνταγή από τη service.
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddRecipeScreen(existingRecipe: _currentRecipe),
      ),
    );

    // Αυτό το μπλοκ εκτελείται ΑΦΟΥ η AddRecipeScreen (edit mode) έχει κλείσει (pop)
    // και έχουμε επιστρέψει σε αυτή την οθόνη (RecipeDetailScreen).
    // Ξανα-διαβάζουμε τη συνταγή από την RecipeService για να πάρουμε τυχόν αλλαγές.
    // Η RecipeService θα έχει την πιο πρόσφατη έκδοση από το Hive,
    // καθώς η AddRecipeScreen κάλεσε την updateRecipe της service.

    // Χρησιμοποιούμε το context που είναι διαθέσιμο στην κλάση State.
    // Το listen: false είναι κατάλληλο εδώ, καθώς απλά θέλουμε να καλέσουμε μια μέθοδο
    // και όχι να κάνουμε το widget να "ακούει" συνεχώς για αλλαγές εδώ (αν και θα μπορούσε).
    final recipeService = Provider.of<RecipeService>(context, listen: false);
    final refreshedRecipe = recipeService.getRecipeById(_currentRecipe.id);

    if (refreshedRecipe != null) {
      // Αν η συνταγή βρέθηκε (που θα έπρεπε), ενημερώνουμε το state
      // για να ξαναχτιστεί η οθόνη με τα νέα δεδομένα.
      setState(() {
        _currentRecipe = refreshedRecipe;
      });
      print("RecipeDetailScreen refreshed for: ${_currentRecipe.title}");
    } else {
      // Στην απίθανη περίπτωση που η συνταγή δεν βρεθεί πια (π.χ. διαγράφηκε στο παρασκήνιο)
      // τότε επιστρέφουμε στην προηγούμενη οθόνη.
      print(
        "Recipe with ID ${_currentRecipe.id} not found after returning from edit. Popping detail screen.",
      );
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String difficultyString =
        _currentRecipe.difficulty.toString().split('.').last;

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentRecipe.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Επεξεργασία Συνταγής',
            onPressed: _navigateToEditScreen, // Καλεί τη νέα async μέθοδο
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (_currentRecipe.imagePath.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.0),
                  child:
                      _currentRecipe.imagePath.startsWith('assets/')
                          ? Image.asset(
                            _currentRecipe.imagePath,
                            width: double.infinity,
                            height: 250,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildImageErrorPlaceholder();
                            },
                          )
                          : Image.file(
                            File(_currentRecipe.imagePath),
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
                _buildRatingStars(_currentRecipe.rating),
              ],
            ),
            const SizedBox(height: 12.0),
            Text(
              'Δυσκολία: $difficultyString',
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 8.0),
            Text(
              'Χρόνος Προετοιμασίας: ${_currentRecipe.preparationTime} λεπτά',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16.0),
            const Text(
              'Περιγραφή:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            Text(
              _currentRecipe.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 20.0),
          ],
        ),
      ),
    );
  }
}
