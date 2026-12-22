import 'package:dr/ui/animated_number.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('counts to the new value', (tester) async {
    Widget number(double value) => MaterialApp(home: AnimatedNumber(value));
    await tester.pumpWidget(number(6));
    expect(find.text('6.00'), findsOneWidget);
    await tester.pumpWidget(number(8));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('6.00'), findsNothing);
    expect(find.text('8.00'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('8.00'), findsOneWidget);
  });
}
