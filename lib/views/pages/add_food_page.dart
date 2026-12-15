import 'package:material_ui/material_ui.dart';

import '../../models/food_item.dart';

class AddFoodPage extends StatefulWidget {
  final FoodItem? initialFood;

  const AddFoodPage({super.key, this.initialFood});

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _fiberController = TextEditingController();
  final _sugarController = TextEditingController();
  final _sodiumController = TextEditingController();

  bool get isEditing => widget.initialFood != null;

  @override
  void initState() {
    super.initState();

    final food = widget.initialFood;

    if (food != null) {
      _nameController.text = food.name;
      _caloriesController.text = food.calories.toString();
      _proteinController.text = food.protein.toString();
      _carbsController.text = food.carbohydrates.toString();
      _fatController.text = food.fat.toString();
      _fiberController.text = food.fiber.toString();
      _sugarController.text = food.sugar.toString();
      _sodiumController.text = food.sodium.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _fiberController.dispose();
    _sugarController.dispose();
    _sodiumController.dispose();
    super.dispose();
  }

  String? validateNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    final number = double.tryParse(value);

    if (number == null) {
      return 'Please enter a valid number';
    }

    if (!number.isFinite || number < 0) {
      return 'Please enter a valid non-negative number';
    }

    return null;
  }

  Widget buildInput({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool isNumber = false,
    bool optional = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: isNumber
            ? (value) => optional && (value?.trim().isEmpty ?? true)
                  ? null
                  : validateNumber(value)
            : (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Food name is required';
                }
                return null;
              },
      ),
    );
  }

  Future<void> submitFood() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final food = FoodItemBuilder()
        .setName(_nameController.text.trim())
        .setCalories(double.parse(_caloriesController.text))
        .setProtein(double.parse(_proteinController.text))
        .setCarbohydrates(double.parse(_carbsController.text))
        .setFat(double.parse(_fatController.text))
        .setFiber(double.tryParse(_fiberController.text) ?? 0)
        .setSugar(double.tryParse(_sugarController.text) ?? 0)
        .setSodium(double.tryParse(_sodiumController.text) ?? 0)
        .setBrand(widget.initialFood?.brand)
        .setSource(widget.initialFood?.source ?? 'Custom')
        .setBarcode(widget.initialFood?.barcode)
        .build();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isEditing ? 'Confirm Food Update' : 'Confirm Food Details',
          ),
          content: Text(
            'Food: ${food.name}\n'
            'Calories: ${food.calories} kcal\n'
            'Protein: ${food.protein} g\n'
            'Carbs: ${food.carbohydrates} g\n'
            'Fat: ${food.fat} g\n\n'
            'Are these details correct?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      Navigator.pop(context, food);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Food' : 'Add Food')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? 'Edit Your Food' : 'Add Your Food',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263D30),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                isEditing
                    ? 'Update the nutritional information of your food.'
                    : 'Enter the nutritional information per 100 g.',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),

              const SizedBox(height: 24),

              buildInput(
                label: 'Food Name',
                controller: _nameController,
                hint: 'e.g. Grilled Chicken Breast',
              ),

              buildInput(
                label: 'Calories (kcal)',
                controller: _caloriesController,
                hint: 'e.g. 165',
                isNumber: true,
              ),

              buildInput(
                label: 'Protein (g)',
                controller: _proteinController,
                hint: 'e.g. 31',
                isNumber: true,
              ),

              buildInput(
                label: 'Carbohydrates (g)',
                controller: _carbsController,
                hint: 'e.g. 0',
                isNumber: true,
              ),

              buildInput(
                label: 'Fat (g)',
                controller: _fatController,
                hint: 'e.g. 3.6',
                isNumber: true,
              ),

              for (final (label, controller) in [
                ('Sugar (g, optional)', _sugarController),
                ('Fiber (g, optional)', _fiberController),
                ('Sodium (mg, optional)', _sodiumController),
              ])
                buildInput(
                  label: label,
                  controller: controller,
                  hint: 'per 100 g',
                  isNumber: true,
                  optional: true,
                ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: submitFood,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF527A62),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isEditing ? 'Update Food' : 'Save Food',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
