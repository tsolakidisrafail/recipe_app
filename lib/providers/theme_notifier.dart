// lib/providers/theme_notifier.dart
import 'package:flutter/material.dart';
// Αργότερα, για μόνιμη αποθήκευση: import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends ChangeNotifier {
  // Κλειδί για την αποθήκευση της προτίμησης θέματος (προαιρετικό, για μελλοντική χρήση)
  // static const String _themePrefKey = 'themePreference';

  ThemeMode _themeMode = ThemeMode.system; // Προεπιλογή: ακολουθεί το σύστημα

  ThemeNotifier() {
    // _loadThemePreference(); // Για φόρτωση αποθηκευμένης προτίμησης (προαιρετικό)
  }

  ThemeMode get currentThemeMode => _themeMode;

  bool get isDarkMode {
    if (_themeMode == ThemeMode.system) {
      // Ελέγχει τη φωτεινότητα του συστήματος. Χρειάζεται context,
      // οπότε αυτός ο έλεγχος είναι καλύτερο να γίνεται στο UI.
      // Για απλότητα, εδώ μπορούμε να πούμε ότι system = light αν δεν έχουμε context.
      // Ή, να μην έχουμε αυτή τη μεταβλητή και να το ελέγχουμε στο UI.
      // Εναλλακτικά, η MaterialApp το χειρίζεται αυτό αυτόματα.
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
      // _saveThemePreference(mode); // Για αποθήκευση προτίμησης (προαιρετικό)
      print("Theme mode set to: $mode");
    }
  }

  // Απλή εναλλαγή: Light -> Dark -> System -> Light ...
  void toggleTheme() {
    if (_themeMode == ThemeMode.light) {
      setThemeMode(ThemeMode.dark);
    } else if (_themeMode == ThemeMode.dark) {
      setThemeMode(ThemeMode.system);
    } else {
      // System
      setThemeMode(ThemeMode.light);
    }
  }

  // --- Προαιρετικές μέθοδοι για αποθήκευση/φόρτωση προτίμησης ---
  // Future<void> _loadThemePreference() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final themeIndex = prefs.getInt(_themePrefKey) ?? ThemeMode.system.index;
  //   _themeMode = ThemeMode.values[themeIndex];
  //   notifyListeners();
  // }

  // Future<void> _saveThemePreference(ThemeMode mode) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   await prefs.setInt(_themePrefKey, mode.index);
  // }
}
