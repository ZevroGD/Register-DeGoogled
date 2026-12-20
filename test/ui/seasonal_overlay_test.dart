import 'package:dr/theme_controller.dart';
import 'package:dr/ui/seasonal_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() async {
    await themeController.setSeasonalDecorations(true);
    SeasonalOverlay.enabled = false;
    SeasonalOverlay.clock = DateTime.now;
  });

  test('snow falls from December to Epiphany', () {
    expect(SeasonalOverlay.isWinter(DateTime(2026, 12)), isTrue);
    expect(SeasonalOverlay.isWinter(DateTime(2027, 1, 6)), isTrue);
    expect(SeasonalOverlay.isWinter(DateTime(2027, 1, 7)), isFalse);
    expect(SeasonalOverlay.isWinter(DateTime(2026, 11, 30)), isFalse);
    expect(SeasonalOverlay.isWinter(DateTime(2026, 7, 15)), isFalse);
  });

  testWidgets('the snow takes no touches and leaves the child alone',
      (tester) async {
    SeasonalOverlay.enabled = true;
    SeasonalOverlay.clock = () => DateTime(2026, 12, 20);
    var taps = 0;

    await tester.pumpWidget(MaterialApp(
      home: SeasonalOverlay(
        child: Center(
          child: TextButton(onPressed: () => taps++, child: const Text('tap')),
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CustomPaint), findsWidgets);
    await tester.tap(find.text('tap'));
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('outside the season there is nothing but the child',
      (tester) async {
    SeasonalOverlay.enabled = true;
    SeasonalOverlay.clock = () => DateTime(2026, 7, 15);

    await tester.pumpWidget(const MaterialApp(
      home: SeasonalOverlay(child: Text('hello')),
    ));

    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('the switch in the settings turns the snow off and on',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    SeasonalOverlay.enabled = true;
    SeasonalOverlay.clock = () => DateTime(2026, 12, 20);

    await tester.pumpWidget(const MaterialApp(
      home: SeasonalOverlay(child: Text('hello')),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('seasonal-snow')), findsOneWidget);

    await themeController.setSeasonalDecorations(false);
    await tester.pump();
    expect(find.byKey(const Key('seasonal-snow')), findsNothing);

    await themeController.setSeasonalDecorations(true);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('seasonal-snow')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
