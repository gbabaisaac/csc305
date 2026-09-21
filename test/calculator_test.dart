import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workspace/main.dart';

void main() {
  void prepareViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> press(WidgetTester tester, String label) async {
    final button = find.byWidgetPredicate(
      (widget) => widget is CalculatorButton && widget.label == label,
    );
    if (button.evaluate().isEmpty) {
      await tester.drag(find.byType(GridView), const Offset(0, -400));
      await tester.pump();
    }
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  testWidgets('squares a number and supports a follow-up calculation', (
    tester,
  ) async {
    prepareViewport(tester);
    await tester.pumpWidget(const CalculatorApp());

    await press(tester, '5');
    await press(tester, 'x²');
    expect(find.text('25'), findsOneWidget);

    await press(tester, '+');
    await press(tester, '3');
    await press(tester, '=');
    expect(find.text('25+3 = 28'), findsOneWidget);
  });

  testWidgets('squares a negative result and handles invalid input', (
    tester,
  ) async {
    prepareViewport(tester);
    await tester.pumpWidget(const CalculatorApp());

    await press(tester, '0');
    await press(tester, '-');
    await press(tester, '5');
    await press(tester, '=');
    await press(tester, 'x²');
    expect(find.text('25'), findsOneWidget);

    await press(tester, 'C');
    await press(tester, 'x²');
    expect(find.text('Error'), findsOneWidget);
  });

  testWidgets('preserves the original calculator operations', (tester) async {
    prepareViewport(tester);
    await tester.pumpWidget(const CalculatorApp());

    for (final key in ['2', '+', '3', '=']) {
      await press(tester, key);
    }
    expect(find.text('2+3 = 5'), findsOneWidget);

    await press(tester, 'C');
    for (final key in ['2', '+', '3', '*', '4', '=']) {
      await press(tester, key);
    }
    expect(find.text('2+3*4 = 14'), findsOneWidget);

    await press(tester, 'C');
    for (final key in ['1', '0', '/', '2', '=']) {
      await press(tester, key);
    }
    expect(find.text('10/2 = 5'), findsOneWidget);

    await press(tester, 'C');
    for (final key in ['1', '0', '-', '3', '*', '2', '=']) {
      await press(tester, key);
    }
    expect(find.text('10-3*2 = 4'), findsOneWidget);

    await press(tester, 'C');
    for (final key in ['8', '/', '0', '=']) {
      await press(tester, key);
    }
    expect(find.text('Error'), findsOneWidget);
  });
}