import 'package:dr/ui/glass_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('switches by tap and by drag', (tester) async {
    var on = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, setState) => GlassSwitch(
              value: on,
              onChanged: (value) => setState(() => on = value),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GlassSwitch));
    await tester.pumpAndSettle();
    expect(on, isTrue);

    await tester.drag(find.byType(GlassSwitch), const Offset(-60, 0));
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
    expect(on, isFalse);
  });
}
