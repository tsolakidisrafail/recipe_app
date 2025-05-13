// lib/main.dart
// Αρχικοποιεί το Hive, καταχωρεί TypeAdapters και ανοίγει το box για τις συνταγές.
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

// Μοντέλα και Adapters
import 'models/recipe.dart';
import 'models/recipe_difficulty.dart';

// Services & Providers
import 'services/recipe_service.dart';
import 'providers/theme_notifier.dart'; // Import τον ThemeNotifier

// Screens
import 'screens/home_screen.dart';

// --- ΟΡΙΣΜΟΣ ΘΕΜΑΤΩΝ ---
// Χρησιμοποιούμε το ThemeData για να ορίσουμε τα θέματα της εφαρμογής

final ThemeData lightTheme = ThemeData(
  useMaterial3: true, // Ενεργοποίηση Material 3 σχεδίασης
  brightness: Brightness.light,
  primaryColor: Colors.orange, // Πρωτεύον χρώμα
  colorScheme: ColorScheme.light(
    // Προτιμώμενος τρόπος για Material 3
    primary: Colors.orange,
    secondary: Colors.amber,
    surface: Colors.white,
    background: Colors.grey.shade100,
    error: Colors.red,
    onPrimary: Colors.white, // Χρώμα κειμένου/εικονιδίων πάνω στο primary
    onSecondary: Colors.black,
    onSurface: Colors.black,
    onBackground: Colors.black,
    onError: Colors.white,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.orange,
    foregroundColor: Colors.white, // Χρώμα τίτλου και εικονιδίων στο AppBar
    elevation: 2,
  ),
  cardTheme: CardTheme(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: Colors.orange,
    foregroundColor: Colors.white,
  ),
  // Μπορείς να προσαρμόσεις και άλλα: textTheme, buttonTheme, inputDecorationTheme κ.λπ.
);

final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  primaryColor:
      Colors.orange.shade700, // Λίγο πιο σκούρο πορτοκαλί για dark mode
  colorScheme: ColorScheme.dark(
    primary: Colors.orange.shade700,
    secondary: Colors.amber.shade700,
    surface: Colors.grey.shade800, // Πιο σκούρο surface
    background: Colors.grey.shade900, // Πολύ σκούρο background
    error: Colors.redAccent,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: Colors.white,
    onBackground: Colors.white,
    onError: Colors.black,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.grey.shade800, // Ή Colors.orange.shade900
    foregroundColor: Colors.white,
    elevation: 2,
  ),
  cardTheme: CardTheme(
    elevation: 3,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    color: Colors.grey.shade800, // Χρώμα κάρτας
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: Colors.orange.shade700,
    foregroundColor: Colors.white,
  ),
  // Προσαρμογές για dark mode
);
// --- ΤΕΛΟΣ ΟΡΙΣΜΟΥ ΘΕΜΑΤΩΝ ---

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(RecipeAdapter().typeId)) {
    // Χρησιμοποιούμε το typeId από την instance
    Hive.registerAdapter(RecipeAdapter());
  }
  if (!Hive.isAdapterRegistered(RecipeDifficultyAdapter().typeId)) {
    Hive.registerAdapter(RecipeDifficultyAdapter());
  }

  await Hive.openBox<Recipe>('recipesBox');

  runApp(
    MultiProvider(
      // Χρήση MultiProvider για πολλαπλούς providers
      providers: [
        ChangeNotifierProvider(create: (_) => RecipeService()),
        ChangeNotifierProvider(
          create: (_) => ThemeNotifier(),
        ), // Προσθήκη του ThemeNotifier
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Παίρνουμε την instance του ThemeNotifier από το Provider.
    // Το 'watch' ή η χρήση του Provider.of<ThemeNotifier>(context) εδώ θα κάνει την MyApp
    // να ξαναχτιστεί όταν αλλάξει το themeMode.
    final themeNotifier = Provider.of<ThemeNotifier>(context);

    return MaterialApp(
      title: 'Εφαρμογή Συνταγών',
      theme: lightTheme, // Το світλό θέμα
      darkTheme: darkTheme, // Το σκούρο θέμα
      themeMode:
          themeNotifier
              .currentThemeMode, // Η τρέχουσα κατάσταση από τον notifier
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
