import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swiryyyy_gym/main.dart';

void main() {
  testWidgets('swiryyyyGYM v2.0 Liquid Glass boots and starts Full Body A', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SwiryyyyGymApp());
    await tester.pumpAndSettle();

    expect(find.text('Full Body A'), findsOneWidget);
    expect(find.text('Почати Full Body A'), findsOneWidget);

    await tester.tap(find.text('Почати Full Body A'));
    await tester.pumpAndSettle();

    expect(find.text('Готово'), findsOneWidget);
  });
}
