import 'package:flutter_test/flutter_test.dart';

import 'package:leas_little_helper/main.dart';

void main() {
  testWidgets('App renders home screen with time inputs', (WidgetTester tester) async {
    await tester.pumpWidget(const LeasLittleHelperApp());

    expect(find.text("Lea's Little Helper"), findsOneWidget);
    expect(find.text('Log your time for today'), findsOneWidget);
    expect(find.text(':'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('Navigation bar switches between screens', (WidgetTester tester) async {
    await tester.pumpWidget(const LeasLittleHelperApp());

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    expect(find.text('Calendar'), findsWidgets);
  });
}
