import 'package:dr/ui/pinned_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the header sticks until the next one pushes it', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget section(String name) => PinnedSection(
          header: SizedBox(height: 50, child: Text(name)),
          body: const SizedBox(height: 1000),
          open: true,
          onToggle: () {},
        );
    await tester.pumpWidget(
      MaterialApp(
        home: CustomScrollView(
          controller: controller,
          slivers: [section('first'), section('second')],
        ),
      ),
    );
    controller.jumpTo(500);
    await tester.pump();
    expect(tester.getTopLeft(find.text('first')).dy, 0);
    controller.jumpTo(1300);
    await tester.pump();
    expect(tester.getTopLeft(find.text('second')).dy, 0);
  });
}
