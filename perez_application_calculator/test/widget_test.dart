import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perez_application_calculator/main.dart';

void main() {
  Future<void> tapKeys(WidgetTester tester, List<String> keys) async {
    for (final key in keys) {
      await tester.tap(find.text(key).last);
      await tester.pump();
    }
  }

  testWidgets('shows an addition expression and its result', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, ['1', '+', '1']);
    expect(find.text('1 +'), findsOneWidget);

    await tester.tap(find.text('='));
    await tester.pump();

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-expression')))
          .data,
      '1 + 1 =',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-display')))
          .data,
      '2',
    );

    await tapKeys(tester, ['3']);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-expression')))
          .data,
      '',
    );
  });

  testWidgets('supports subtraction and division by zero feedback', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, ['9', '−', '4', '=']);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-display')))
          .data,
      '5',
    );

    await tapKeys(tester, ['÷', '0', '=']);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-display')))
          .data,
      'Cannot divide by zero',
    );
  });
}
