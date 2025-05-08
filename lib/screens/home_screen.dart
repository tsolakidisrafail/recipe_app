// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../services/recipe_service.dart';
import '../models/recipe.dart';
// import '../models/recipe_difficulty.dart';

import '../widgets/recipe_card.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final RecipeService _recipeService = RecipeService();

  @override
  Widget build(BuildContext context) {
    final List<Recipe> recipes = _recipeService.getRecipes();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ran Recipes'),
        actions: [
        ],
      ),
      body: ListView.builder(
        itemCount: recipes.length,
        itemBuilder: (BuildContext context, int index) {
          final recipe = recipes[index];
          return RecipeCard(recipe: recipe);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          print('Προσθήκη νέας συνταγής');
        },
        tooltip: 'Προσθήκη Συνταγής',
        child: const Icon(Icons.add),
      ),
    );
  }
}