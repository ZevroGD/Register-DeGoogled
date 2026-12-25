import 'package:dr/ui/large_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the title moves into the bar on scrolling', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const FadingTitle('Grades')),
          body: ListView(
            children: const [LargeTitle('Grades'), SizedBox(height: 2000)],
          ),
        ),
      ),
    );
    Finder inBar() => find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Grades'),
        );
    expect(inBar(), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(inBar(), findsOneWidget);
  });
}
