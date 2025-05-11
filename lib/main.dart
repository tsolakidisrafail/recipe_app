// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import το provider
import 'screens/home_screen.dart';
import 'services/recipe_service.dart'; // Import την RecipeService

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Τυλίγουμε την MaterialApp με το ChangeNotifierProvider
    return ChangeNotifierProvider(
      create: (context) => RecipeService(), // Δημιουργεί την RecipeService
      child: MaterialApp(
        title: 'Εφαρμογή Συνταγών',
        theme: ThemeData(
          primarySwatch: Colors.orange,
          useMaterial3: true,
        ),
        home: HomeScreen(),
        debugShowCheckedModeBanner: false, // Προαιρετικό, αφαιρεί το banner "Debug"
      ),
    );
  }
}