import 'package:flutter_test/flutter_test.dart';
import 'package:nourishrep_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('NOURISHREP app loads', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const NourishRepApp());
    await tester.pumpAndSettle();

    expect(find.text('NOURISHREP'), findsOneWidget);
    expect(find.text('Daily Nutrition'), findsOneWidget);
  });
}
