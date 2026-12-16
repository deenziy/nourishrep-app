// Widget tests for the daily progress bar (NutrientProgress) and for the
// "Estimate my targets" button on the profile page.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nourishrep_app/viewmodels/profile_viewmodel.dart';
import 'package:nourishrep_app/views/pages/profile_page.dart';
import 'package:nourishrep_app/views/widgets/nutrient_progress.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget wrap(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('NutrientProgress', () {
    testWidgets('shows label, amounts and percentage', (tester) async {
      // Arrange
      const widget = NutrientProgress(label: 'Protein', value: 50, target: 100);

      // Act
      await tester.pumpWidget(wrap(widget));

      // Assert
      expect(find.text('Protein'), findsOneWidget);
      expect(find.text('50 / 100 g (50%)'), findsOneWidget);
    });

    testWidgets('bar is capped at 100% and turns orange when over target', (
      tester,
    ) async {
      // Arrange
      const widget = NutrientProgress(
        label: 'Calories',
        value: 2400,
        target: 2000,
        unit: 'kcal',
      );

      // Act
      await tester.pumpWidget(wrap(widget));
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      // Assert
      expect(find.text('2400 / 2000 kcal (120%)'), findsOneWidget);
      expect(bar.value, equals(1.0));
      expect(bar.color, equals(Colors.orange));
    });

    testWidgets('without a target only the amount is shown', (tester) async {
      // Arrange
      const widget = NutrientProgress(label: 'Fiber', value: 12, target: 0);

      // Act
      await tester.pumpWidget(wrap(widget));
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      // Assert
      expect(find.text('12 g'), findsOneWidget);
      expect(bar.value, equals(0.0));
    });
  });

  group('ProfilePage', () {
    testWidgets('Estimate button fills the calorie target (state change)', (
      tester,
    ) async {
      // Arrange: a tall screen so every field is visible, empty storage.
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(),
          child: const MaterialApp(home: ProfilePage()),
        ),
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'Age'), '25');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Height (cm)'),
        '160',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Weight (kg)'),
        '55',
      );

      // Act
      await tester.tap(find.text('Estimate my targets'));
      await tester.pump();

      // Assert
      // Defaults: gender unspecified, lightly active, maintain.
      // BMR = 550 + 1000 - 125 - 78 = 1347, x 1.375 = 1852
      final calories = tester.widget<TextFormField>(
        find.widgetWithText(TextFormField, 'Calories (kcal)'),
      );
      expect(calories.controller!.text, equals('1852'));
    });

    testWidgets('Estimate button asks for valid data when fields are empty', (
      tester,
    ) async {
      // Arrange
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(),
          child: const MaterialApp(home: ProfilePage()),
        ),
      );

      // Act
      await tester.tap(find.text('Estimate my targets'));
      await tester.pump();

      // Assert
      expect(
        find.text('Enter a valid age, height (cm) and weight (kg) first.'),
        findsOneWidget,
      );
    });
  });
}
