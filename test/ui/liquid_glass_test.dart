import 'dart:ui';

import 'package:dr/ui/liquid_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the shader compiles', (tester) async {
    await tester.runAsync(
      () => FragmentProgram.fromAsset(LiquidGlass.shader),
    );
  });

  testWidgets('without shader filters it still shows its child',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LiquidGlass(child: Text('inside'))),
    );
    expect(find.text('inside'), findsOneWidget);
  });
}
