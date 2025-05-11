// lib/screens/add_recipe_screen.dart
import 'dart:io'; // Για τον τύπο File
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Το plugin για επιλογή εικόνας
import 'package:provider/provider.dart'; // Για state management
import 'package:uuid/uuid.dart'; // Για μοναδικά IDs

import '../models/recipe.dart'; // Το Recipe model
import '../models/recipe_difficulty.dart'; // Το enum για τη δυσκολία
import '../services/recipe_service.dart'; // Η RecipeService

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers για τα πεδία κειμένου
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _preparationTimeController = TextEditingController();

  // Μεταβλητές κατάστασης για τα υπόλοιπα πεδία
  RecipeDifficulty? _selectedDifficulty = RecipeDifficulty.easy;
  int _selectedRating = 0;
  File? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();
  var uuid = const Uuid(); // Δημιουργία instance του Uuid

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _preparationTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImageFile = File(pickedFile.path);
        });
      } else {
        print('Δεν επιλέχθηκε εικόνα.');
      }
    } catch (e) {
      print('Σφάλμα κατά την επιλογή εικόνας: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Σφάλμα κατά την επιλογή εικόνας: $e')),
        );
      }
    }
  }

  Widget _buildRatingInputStars() {
    List<Widget> stars = [];
    for (int i = 1; i <= 5; i++) {
      stars.add(
        IconButton(
          icon: Icon(
            i <= _selectedRating ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: 30,
          ),
          onPressed: () {
            setState(() {
              _selectedRating = i;
            });
          },
        ),
      );
    }
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: stars);
  }

  void _saveRecipe() {
    if (_formKey.currentState!.validate()) {
      // Έλεγχος αν έχει επιλεγεί δυσκολία (ο validator θα πρέπει να το έχει κάνει ήδη)
      if (_selectedDifficulty == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Παρακαλώ επιλέξτε μια δυσκολία!')),
        );
        return;
      }

      // Χειρισμός διαδρομής εικόνας
      // Για την εργασία, η εικόνα μπορεί να είναι υποχρεωτική.
      // Μπορείτε να προσθέσετε έναν validator ή έναν έλεγχο εδώ.
      if (_selectedImageFile == null) {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Παρακαλώ επιλέξτε μια εικόνα!')),
         );
         return; // Σταματάμε αν η εικόνα είναι υποχρεωτική και δεν έχει επιλεγεί
      }
      final String imagePathForRecipe = _selectedImageFile!.path;


      final newRecipe = Recipe(
        id: uuid.v4(), // Δημιουργία νέου, μοναδικού ID
        title: _titleController.text,
        description: _descriptionController.text,
        preparationTime: int.tryParse(_preparationTimeController.text) ?? 0,
        difficulty: _selectedDifficulty!,
        imagePath: imagePathForRecipe, // Η διαδρομή της επιλεγμένης εικόνας
        rating: _selectedRating,
      );

      // Χρήση του Provider για πρόσβαση στην RecipeService και προσθήκη της συνταγής
      Provider.of<RecipeService>(context, listen: false).addRecipe(newRecipe);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Η συνταγή "${newRecipe.title}" αποθηκεύτηκε!')),
      );

      if (Navigator.canPop(context)) {
        Navigator.pop(context); // Επιστροφή στην HomeScreen
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Προσθήκη Νέας Συνταγής'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveRecipe,
            tooltip: 'Αποθήκευση',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: <Widget>[
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Τίτλος Συνταγής',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Παρακαλώ εισάγετε έναν τίτλο';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Περιγραφή',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                minLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Παρακαλώ εισάγετε μια περιγραφή';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _preparationTimeController,
                decoration: const InputDecoration(
                  labelText: 'Χρόνος Προετοιμασίας (σε λεπτά)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Παρακαλώ εισάγετε χρόνο προετοιμασίας';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Παρακαλώ εισάγετε έναν έγκυρο αριθμό λεπτών';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<RecipeDifficulty>(
                decoration: const InputDecoration(
                  labelText: 'Δυσκολία',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.thermostat_auto),
                ),
                value: _selectedDifficulty,
                items: RecipeDifficulty.values.map((RecipeDifficulty difficulty) {
                  return DropdownMenuItem<RecipeDifficulty>(
                    value: difficulty,
                    child: Text(difficulty.toString().split('.').last),
                  );
                }).toList(),
                onChanged: (RecipeDifficulty? newValue) {
                  setState(() {
                    _selectedDifficulty = newValue;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Παρακαλώ επιλέξτε μια δυσκολία';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Βαθμολογία:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black54),
                textAlign: TextAlign.left,
              ),
              _buildRatingInputStars(),
              const SizedBox(height: 20),
              const Text(
                'Εικόνα Συνταγής:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black54),
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 8),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).dividerColor),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[200],
                      ),
                      child: _selectedImageFile != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(7.0),
                              child: Image.file(
                                _selectedImageFile!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 200,
                              ),
                            )
                          : const Center(
                              child: Icon(Icons.photo_library_outlined, size: 60, color: Colors.grey),
                            ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.image_search),
                      label: const Text('Επιλογή Εικόνας'),
                      onPressed: _pickImage,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveRecipe,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                ),
                child: const Text('ΑΠΟΘΗΚΕΥΣΗ ΣΥΝΤΑΓΗΣ', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}