// lib/screens/add_recipe_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/recipe.dart';
import '../models/recipe_difficulty.dart';
import '../services/recipe_service.dart';

class AddRecipeScreen extends StatefulWidget {
  final Recipe? existingRecipe; // Προαιρετική παράμετρος για υπάρχουσα συνταγή

  const AddRecipeScreen({super.key, this.existingRecipe});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _preparationTimeController = TextEditingController();

  RecipeDifficulty? _selectedDifficulty; // Δεν αρχικοποιείται εδώ, αλλά στην initState
  int _selectedRating = 0; // Αρχικοποιείται εδώ ή στην initState
  File? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();
  var uuid = const Uuid();

  bool get _isEditMode => widget.existingRecipe != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final recipe = widget.existingRecipe!;
      _titleController.text = recipe.title;
      _descriptionController.text = recipe.description;
      _preparationTimeController.text = recipe.preparationTime.toString();
      _selectedDifficulty = recipe.difficulty;
      _selectedRating = recipe.rating;
      if (recipe.imagePath.isNotEmpty) {
        // Έλεγχος αν το αρχείο υπάρχει πριν προσπαθήσεις να το φορτώσεις
        // Αυτό είναι σημαντικό αν η διαδρομή είναι από το gallery και μπορεί να έχει αλλάξει
        // ή αν είναι μια σχετική διαδρομή που δεν είναι πλέον έγκυρη.
        // Για την τρέχουσα υλοποίηση, υποθέτουμε ότι αν υπάρχει path, είναι έγκυρο.
        // Μια πιο ανθεκτική λύση θα απαιτούσε αντιγραφή των εικόνων στον χώρο της εφαρμογής.
        // final imageFile = File(recipe.imagePath);
        // if (await imageFile.exists()) { // Αυτό θα έκανε την initState async, που δεν γίνεται.
        //   _selectedImageFile = imageFile;
        // } else {
        //   print("Image file not found at path: ${recipe.imagePath} during edit init");
        // }
        // Απλοποιημένη προσέγγιση για τώρα:
         _selectedImageFile = File(recipe.imagePath);
      }
    } else {
      // Προεπιλεγμένη τιμή για add mode
      _selectedDifficulty = RecipeDifficulty.easy;
      _selectedRating = 0;
    }
  }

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
      if (_selectedDifficulty == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Παρακαλώ επιλέξτε μια δυσκολία!')),
        );
        return;
      }

      String imagePathForRecipe;
      if (_selectedImageFile != null) {
        imagePathForRecipe = _selectedImageFile!.path;
      } else if (_isEditMode && widget.existingRecipe!.imagePath.isNotEmpty) {
        imagePathForRecipe = widget.existingRecipe!.imagePath;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Παρακαλώ επιλέξτε μια εικόνα!')),
        );
        return;
      }

      final recipeData = Recipe(
        id: _isEditMode ? widget.existingRecipe!.id : uuid.v4(),
        title: _titleController.text,
        description: _descriptionController.text,
        preparationTime: int.tryParse(_preparationTimeController.text) ?? 0,
        difficulty: _selectedDifficulty!,
        imagePath: imagePathForRecipe,
        rating: _selectedRating,
      );

      final recipeService = Provider.of<RecipeService>(context, listen: false);
      String successMessage;

      if (_isEditMode) {
        recipeService.updateRecipe(recipeData);
        successMessage = 'Η συνταγή "${recipeData.title}" ενημερώθηκε!';
        print('Recipe ${recipeData.id} updated via Provider!');
      } else {
        recipeService.addRecipe(recipeData);
        successMessage = 'Η συνταγή "${recipeData.title}" αποθηκεύτηκε!';
        print('Recipe ${recipeData.id} added via Provider!');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );

      if (Navigator.canPop(context)) {
        Navigator.pop(context); // Επιστροφή στην προηγούμενη οθόνη
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Επεξεργασία Συνταγής' : 'Προσθήκη Νέας Συνταγής'),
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
                child: Text(
                  _isEditMode ? 'ΕΝΗΜΕΡΩΣΗ ΣΥΝΤΑΓΗΣ' : 'ΑΠΟΘΗΚΕΥΣΗ ΣΥΝΤΑΓΗΣ',
                  style: const TextStyle(fontSize: 16)
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}