import 'package:flutter_test/flutter_test.dart';
import 'package:nourishrep_app/app.dart';
import 'package:nourishrep_app/views/pages/home_dashboard_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home page loads', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      AppProviders(child: buildApp(const HomeDashboardPage())),
    );
    await tester.pumpAndSettle();

    expect(find.text('NOURISHREP'), findsOneWidget);
    expect(find.text('Daily Nutrition'), findsOneWidget);
  });
}
