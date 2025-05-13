// lib/screens/add_recipe_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../models/recipe.dart';
import '../models/recipe_difficulty.dart';
import '../services/recipe_service.dart';

class AddRecipeScreen extends StatefulWidget {
  final Recipe? existingRecipe;

  const AddRecipeScreen({super.key, this.existingRecipe});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _preparationTimeController = TextEditingController();

  RecipeDifficulty? _selectedDifficulty;
  int _selectedRating = 0;
  File?
  _newlySelectedImageFile; // Κρατάει ΜΟΝΟ την ΝΕΑ εικόνα που επιλέχθηκε σε αυτή τη συνεδρία
  String?
  _initialImageForEditPath; // Κρατάει την αρχική διαδρομή εικόνας κατά την επεξεργασία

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
        _initialImageForEditPath =
            recipe.imagePath; // Αποθηκεύουμε την αρχική διαδρομή
      }
    } else {
      _selectedDifficulty = RecipeDifficulty.easy; // Προεπιλογή για add mode
      _selectedRating = 0; // Προεπιλογή για add mode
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
        // Αντιγραφή του επιλεγμένου αρχείου στον χώρο της εφαρμογής
        // (Αυτή η λογική πρέπει να υπάρχει ήδη από την υλοποίηση του "ανθεκτικού χειρισμού")
        final File copiedImage = await _copyImageToAppDirectory(
          File(pickedFile.path),
        );
        setState(() {
          _newlySelectedImageFile = copiedImage;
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

  // Βοηθητική μέθοδος για αντιγραφή εικόνας (πρέπει να την έχεις ήδη υλοποιήσει
  // ή να προσαρμόσεις τη λογική που είχαμε για το path_provider και path)
  Future<File> _copyImageToAppDirectory(File originalImage) async {
    // Εδώ θα πρέπει να είναι η λογική που είχαμε για αντιγραφή της εικόνας
    // με χρήση path_provider και path.join για να δημιουργήσεις μοναδικό όνομα αρχείου.
    // Για παράδειγμα:
    final directory =
        await getApplicationDocumentsDirectory(); // Χρειάζεται import 'package:path_provider/path_provider.dart';
    final String fileExtension = p.extension(
      originalImage.path,
    ); // Χρειάζεται import 'package:path/path.dart' as p;
    final String newFileName = '${uuid.v4()}$fileExtension';
    final String newPath = p.join(directory.path, newFileName);
    return await originalImage.copy(newPath);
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

  void _saveRecipe() async {
    // Η μέθοδος γίνεται async λόγω της αντιγραφής εικόνας
    if (_formKey.currentState!.validate()) {
      if (_selectedDifficulty == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Παρακαλώ επιλέξτε μια δυσκολία!')),
        );
        return;
      }

      String imagePathForRecipe;

      if (_newlySelectedImageFile != null) {
        // Ο χρήστης επέλεξε μια ΝΕΑ εικόνα. Η _newlySelectedImageFile.path
        // είναι ήδη η διαδρομή προς το ΑΝΤΙΓΡΑΜΜΕΝΟ αρχείο στον χώρο της εφαρμογής.
        imagePathForRecipe = _newlySelectedImageFile!.path;

        // Αν είμαστε σε edit mode και υπήρχε παλιά εικόνα (που δεν ήταν asset), τη διαγράφουμε
        if (_isEditMode &&
            widget.existingRecipe!.imagePath.isNotEmpty &&
            !widget.existingRecipe!.imagePath.startsWith('assets/') &&
            widget.existingRecipe!.imagePath != imagePathForRecipe) {
          // Έλεγχος αν είναι διαφορετική
          try {
            final oldFile = File(widget.existingRecipe!.imagePath);
            if (await oldFile.exists()) {
              await oldFile.delete();
              print(
                'Old image file deleted: ${widget.existingRecipe!.imagePath}',
              );
            }
          } catch (e) {
            print('Error deleting old image file: $e');
          }
        }
      } else if (_isEditMode &&
          _initialImageForEditPath != null &&
          _initialImageForEditPath!.isNotEmpty) {
        // Edit mode, δεν επιλέχθηκε νέα εικόνα, κρατάμε την υπάρχουσα
        imagePathForRecipe = _initialImageForEditPath!;
      } else {
        // Add mode και δεν επιλέχθηκε εικόνα, ή Edit mode χωρίς αρχική εικόνα και χωρίς νέα επιλογή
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
        await recipeService.updateRecipe(
          recipeData,
        ); // await για Hive operation
        successMessage = 'Η συνταγή "${recipeData.title}" ενημερώθηκε!';
      } else {
        await recipeService.addRecipe(recipeData); // await για Hive operation
        successMessage = 'Η συνταγή "${recipeData.title}" αποθηκεύτηκε!';
      }

      if (mounted) {
        // Έλεγχος αν το widget είναι ακόμα στο δέντρο πριν το context
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(successMessage)));
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      }
    }
  }

  Widget _buildImagePreviewWidget() {
    // Προτεραιότητα 1: Νέα επιλεγμένη εικόνα
    if (_newlySelectedImageFile != null) {
      return Image.file(
        _newlySelectedImageFile!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 200,
      );
    }
    // Προτεραιότητα 2: Αρχική εικόνα κατά την επεξεργασία
    if (_isEditMode &&
        _initialImageForEditPath != null &&
        _initialImageForEditPath!.isNotEmpty) {
      if (_initialImageForEditPath!.startsWith('assets/')) {
        return Image.asset(
          _initialImageForEditPath!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 200,
          errorBuilder:
              (context, error, stackTrace) => _buildImageErrorPlaceholder(),
        );
      } else {
        // Είναι διαδρομή αρχείου (ήδη αντιγραμμένη από προηγούμενη προσθήκη/επεξεργασία)
        return Image.file(
          File(_initialImageForEditPath!),
          fit: BoxFit.cover,
          width: double.infinity,
          height: 200,
          errorBuilder:
              (context, error, stackTrace) => _buildImageErrorPlaceholder(),
        );
      }
    }
    // Προτεραιότητα 3: Placeholder αν δεν υπάρχει καμία εικόνα
    return const Center(
      child: Icon(Icons.photo_library_outlined, size: 60, color: Colors.grey),
    );
  }

  Widget _buildImageErrorPlaceholder() {
    return Container(
      width: double.infinity,
      height: 200, // Βεβαιώσου ότι ταιριάζει με το ύψος του Image widget
      color: Colors.grey[200],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image_outlined, color: Colors.grey, size: 50),
            SizedBox(height: 8),
            Text('Σφάλμα φόρτωσης εικόνας'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditMode ? 'Επεξεργασία Συνταγής' : 'Προσθήκη Νέας Συνταγής',
        ),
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
              // ... (TextFormFields για title, description, preparationTime παραμένουν ίδια) ...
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
                items:
                    RecipeDifficulty.values.map((RecipeDifficulty difficulty) {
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
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
                textAlign: TextAlign.left,
              ),
              _buildRatingInputStars(),
              const SizedBox(height: 20),
              const Text(
                'Εικόνα Συνταγής:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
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
                        border: Border.all(
                          color: Theme.of(context).dividerColor,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[200],
                      ),
                      child: ClipRRect(
                        // Εφαρμόζουμε το ClipRRect εδώ, μία φορά
                        borderRadius: BorderRadius.circular(7.0),
                        child:
                            _buildImagePreviewWidget(), // Χρήση της νέας μεθόδου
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
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
