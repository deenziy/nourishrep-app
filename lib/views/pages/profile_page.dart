import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/user_profile.dart';
import '../../viewmodels/profile_viewmodel.dart';

class ProfilePage extends StatefulWidget {
  // True right after registering: the data must be filled in first.
  final bool onboarding;

  const ProfilePage({super.key, this.onboarding = false});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _preferences = TextEditingController();

  // calories, protein, carbs, fat, sugar, fiber, sodium
  final _targets = List.generate(7, (_) => TextEditingController());
  static const _targetLabels = [
    'Calories (kcal)',
    'Protein (g)',
    'Carbohydrates (g)',
    'Fat (g)',
    'Sugar (g)',
    'Fiber (g, optional)',
    'Sodium (mg, optional)',
  ];

  Gender _gender = Gender.unspecified;
  ActivityLevel _activity = ActivityLevel.light;
  FitnessGoal _goal = FitnessGoal.maintain;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<ProfileViewModel>();
    final profile = viewModel.profile;
    final target = viewModel.target;

    if (profile != null) {
      _name.text = profile.name;
      _age.text = '${profile.age}';
      _height.text = '${profile.heightCm}';
      _weight.text = '${profile.weightKg}';
      _preferences.text = profile.foodPreferences;
      _gender = profile.gender;
      _activity = profile.activityLevel;
      _goal = profile.goal;
    }
    if (target != null) _fillTargets(target);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _age,
      _height,
      _weight,
      _preferences,
      ..._targets,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fillTargets(NutritionTarget t) {
    final values = [
      t.calories,
      t.protein,
      t.carbohydrates,
      t.fat,
      t.sugar,
      t.fiber,
      t.sodium,
    ];
    for (var i = 0; i < values.length; i++) {
      _targets[i].text = values[i].toStringAsFixed(0);
    }
  }

  UserProfile? _readProfile() {
    final age = int.tryParse(_age.text.trim());
    final height = double.tryParse(_height.text.trim());
    final weight = double.tryParse(_weight.text.trim());

    if (age == null || age < 13 || age > 100) return null;
    if (height == null || height < 100 || height > 250) return null;
    if (weight == null || weight < 25 || weight > 300) return null;

    return UserProfile(
      name: _name.text.trim(),
      age: age,
      gender: _gender,
      heightCm: height,
      weightKg: weight,
      activityLevel: _activity,
      goal: _goal,
      foodPreferences: _preferences.text.trim(),
    );
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _estimate() {
    final profile = _readProfile();

    if (profile == null) {
      _message('Enter a valid age, height (cm) and weight (kg) first.');
    } else if (profile.age < 18) {
      _message('Estimates are for adults. Ask a nutritionist for targets.');
    } else {
      setState(() => _fillTargets(profile.estimateTarget()));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final profile = _readProfile();
    if (profile == null) {
      _message('Check your age, height and weight.');
      return;
    }

    double value(int i) => double.tryParse(_targets[i].text.trim()) ?? 0;

    try {
      await context.read<ProfileViewModel>().save(
        profile,
        NutritionTarget(
          calories: value(0),
          protein: value(1),
          carbohydrates: value(2),
          fat: value(3),
          sugar: value(4),
          fiber: value(5),
          sodium: value(6),
        ),
      );
      // During onboarding the app switches to Home by itself.
      if (!mounted || widget.onboarding) return;
      _message('Profile and targets saved.');
      Navigator.pop(context);
    } catch (_) {
      if (mounted) _message('Failed to save profile.');
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = true,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (text.isEmpty) return required ? 'Required' : null;
          if (!number) return null;
          final parsed = double.tryParse(text);
          return parsed == null || !parsed.isFinite || parsed < 0
              ? 'Enter a valid number'
              : null;
        },
      ),
    );
  }

  Widget _dropdown<T extends Enum>(
    String label,
    T value,
    List<T> values,
    Map<T, String> names,
    ValueChanged<T> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: values
            .map((v) => DropdownMenuItem(value: v, child: Text(names[v]!)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.onboarding ? 'Tell us about you' : 'Profile & Goals',
        ),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field(_name, 'Name', number: false),
              _field(_age, 'Age'),
              _dropdown('Gender', _gender, Gender.values, const {
                Gender.female: 'Female',
                Gender.male: 'Male',
                Gender.unspecified: 'Prefer not to say',
              }, (v) => _gender = v),
              _field(_height, 'Height (cm)'),
              _field(_weight, 'Weight (kg)'),
              _dropdown(
                'Activity level',
                _activity,
                ActivityLevel.values,
                const {
                  ActivityLevel.sedentary: 'Sedentary',
                  ActivityLevel.light: 'Lightly active',
                  ActivityLevel.moderate: 'Moderately active',
                  ActivityLevel.active: 'Very active',
                },
                (v) => _activity = v,
              ),
              _dropdown('Fitness goal', _goal, FitnessGoal.values, const {
                FitnessGoal.weightLoss: 'Weight loss',
                FitnessGoal.maintain: 'Maintain',
                FitnessGoal.recomposition: 'Body recomposition',
                FitnessGoal.muscleGain: 'Muscle building',
              }, (v) => _goal = v),
              _field(
                _preferences,
                'Food preferences / restrictions',
                number: false,
                required: false,
              ),
              OutlinedButton.icon(
                onPressed: _estimate,
                icon: const Icon(Icons.calculate_outlined),
                label: const Text('Estimate my targets'),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'Estimates are informative only and do not replace advice '
                  'from a health professional. You can edit every value.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              for (var i = 0; i < _targets.length; i++)
                _field(_targets[i], _targetLabels[i], required: i < 5),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(widget.onboarding ? 'Start' : 'Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
