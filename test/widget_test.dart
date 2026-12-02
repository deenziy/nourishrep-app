import 'package:flutter_test/flutter_test.dart';
import 'package:nourishrep_app/main.dart';

void main() {
  testWidgets('NOURISHREP app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const NourishRepApp());

    expect(find.text('NOURISHREP'), findsOneWidget);
    expect(find.text('Food Details'), findsOneWidget);
  });
}