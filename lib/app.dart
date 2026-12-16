import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'viewmodels/food_diary_viewmodel.dart';
import 'viewmodels/food_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/recipe_viewmodel.dart';
import 'viewmodels/workout_viewmodel.dart';

MaterialApp buildApp(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'NOURISHREP',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF8FAF7),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF527A62),
        primary: const Color(0xFF527A62),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF8FAF7),
        foregroundColor: Color(0xFF263D30),
        elevation: 0,
      ),
    ),
    home: home,
  );
}

// Viewmodels of one signed-in user.
class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FoodViewModel()..loadFoods()),
        ChangeNotifierProvider(
          create: (_) => FoodDiaryViewModel()..loadEntries(),
        ),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()..load()),
        ChangeNotifierProvider(create: (_) => WorkoutViewModel()..load()),
        ChangeNotifierProvider(create: (_) => RecipeViewModel()..load()),
      ],
      child: child,
    );
  }
}
